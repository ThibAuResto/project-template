#!/usr/bin/env bash
# Codex hooks (.codex/hooks.json): gives Codex the guards and the method Claude Code has.
#   codex.sh pre     PreToolUse (Bash, apply_patch): guard-secrets.sh, guard-acceptance.sh and
#                    the deny rules of .claude/settings.json, the only list, for both tools;
#                    a sub-agent without a shell in Claude Code can only read
#   codex.sh start   SessionStart: says the guards run, then the session's facts and the project's options
#   codex.sh method  SessionStart: .claude/method.md, on its own because Codex cuts a hook's output at
#                    about 10,000 bytes (test.sh checks the size)
# Exit 2 with a reason on stderr blocks the call, as in Claude Code. Codex ignores hooks the user has
# not approved: AGENTS.md asks it to stop when « Gardes actives » is missing.
# Same limits as the deny rules (method.md, « Gardes »): this stops mistakes, not a workaround.
# Plain bash, grep, sed and awk only, no jq.
set -u
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 2
root=${here%/tools/claude/hooks}
export CLAUDE_PROJECT_DIR=$root
# shellcheck disable=SC1091 # lib.sh, next to this script
. "$here/lib.sh" || { echo "Bloqué : tools/claude/hooks/lib.sh illisible, les gardes ne tournent pas." >&2; exit 2; }

block() { printf 'Bloqué : %s\n' "$*" >&2; exit 2; }

# deny_rules <tool>: the patterns of the deny rules `<tool>(<pattern>)`, in order.
deny_rules() {
  sed -n '/"deny"[[:space:]]*:/,/^[[:space:]]*\]/p' "$root/.claude/settings.json" 2>/dev/null |
    sed -nE "s/^[[:space:]]*\"$1\((.*)\)\",?[[:space:]]*\$/\1/p"
}

# denied_path <Edit|Read> <path from the root>: gitignore-like, the last matching rule wins (`!` allows).
denied_path() {
  local rule hit=1 no target
  while IFS= read -r rule; do
    no=${rule#!}
    case $no in /*) target=/$2 ;; */*) target=$2 ;; *) target=${2##*/} ;; esac
    # shellcheck disable=SC2053 # the rule is a pattern
    [[ $target == $no ]] || continue
    if [ "$no" = "$rule" ]; then hit=0; else hit=1; fi
  done < <(deny_rules "$1")
  return "$hit"
}

# from_root <path> <folder>: absolute path without . nor .. (the file may not exist).
from_root() {
  local p=$1 part out=()
  [[ $p == /* ]] || p=$2/$p
  while IFS= read -r -d / part; do
    case $part in '' | .) ;; ..) [ ${#out[@]} -eq 0 ] || unset "out[$((${#out[@]} - 1))]" ;; *) out+=("$part") ;; esac
  done <<<"$p/"
  printf '/%s' "${out[@]}"
}

# simple_commands: the simple commands of a shell command line on stdin, one per line. Cuts on ; | &
# newlines and parentheses outside quotes, enters $(…) and `…`, skips comments and heredoc bodies,
# drops leading VAR=x and words such as then, time or timeout 60.
simple_commands() {
  LC_ALL=C awk '
    function flush(  t) {
      t = buf; buf = ""
      gsub(/[ \t\n]+/, " ", t); sub(/^ /, "", t); sub(/ $/, "", t)
      while (sub(/^[A-Za-z_][A-Za-z0-9_]*=[^ ]* /, "", t) ||
             sub(/^(then|do|else|elif|if|while|until|!|[{]|time|nohup|command|exec|env|timeout( -[^ ]+)* [0-9.]+[smhd]?) /, "", t)) ;
      if (t != "") print t
    }
    function push(kind) { sp++; sbuf[sp] = buf; sq[sp] = q; sk[sp] = kind; buf = ""; q = 0 }
    function pop() { flush(); buf = sbuf[sp] "_"; q = sq[sp]; sp-- }
    BEGIN { RS = "\001" }
    {
      s = $0; n = length(s); q = 0; sp = 0; docs = 0
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1); d = substr(s, i + 1, 1)
        if (q == 1) { if (c == "\047") q = 0; buf = buf c; continue }
        if (c == "\\") { buf = buf (d == "\n" ? " " : c d); i++; continue }
        if (c == "`") { if (sp && sk[sp] == "`") pop(); else push("`"); continue }
        if (c == "$" && d == "(") { push("("); i++; continue }
        if (q == 2) { if (c == "\"") q = 0; buf = buf c; continue }
        if (c == "\047") { q = 1; buf = buf c; continue }
        if (c == "\"") { q = 2; buf = buf c; continue }
        if (c == "#" && (i == 1 || substr(s, i - 1, 1) ~ /[ \t\n;|&(]/)) {
          while (i < n && substr(s, i + 1, 1) != "\n") i++
          continue
        }
        if (c == "<" && d == "<" && substr(s, i + 2, 1) == "<") { buf = buf "<<<"; i += 2; continue }
        if (c == "<" && d == "<" && match(substr(s, i, 200), /^<<-?[ \t]*["\047\\]?[A-Za-z0-9_.-]+["\047]?/)) {
          w = substr(s, i, RLENGTH); i += RLENGTH - 1
          sub(/^<<-?[ \t]*/, "", w); gsub(/["\047\\]/, "", w); doc[++docs] = w
          continue
        }
        if (c == "\n" && docs) {
          for (k = 1; k <= docs; k++)
            while (i < n) {
              rest = substr(s, i + 1); e = index(rest, "\n"); line = e ? substr(rest, 1, e - 1) : rest
              i += length(line) + 1; sub(/^\t+/, "", line)
              if (line == doc[k]) break
            }
          docs = 0; flush(); continue
        }
        if (c == "&" && (d == ">" || substr(s, i - 1, 1) ~ /[<>]/)) { buf = buf c; continue }
        if (c == "(") { if (sp) push("s"); else flush(); continue }
        if (c == ")") { if (sp) { pop(); if (sk[sp + 1] == "s") flush() } else flush(); continue }
        if (c ~ /[;|&\n]/) { flush(); continue }
        buf = buf c
      }
      while (sp) pop()
      flush()
    }'
}

check_command() { # check_command <command line> <folder it runs in>
  local rules cmd rule bare word words
  rules=$(deny_rules Bash)
  [ -n "$rules" ] || block "aucune règle deny lue dans .claude/settings.json, les gardes ne peuvent pas tourner."
  while IFS= read -r cmd; do
    while IFS= read -r rule; do
      bare=${rule% \*}   # as in Claude Code, « npm * » also covers « npm » alone
      # shellcheck disable=SC2053 # the rule is a pattern
      if [[ $cmd == $rule || $cmd == "$bare" ]]; then
        block "« $rule » est interdit par une règle deny de .claude/settings.json (method.md, « Gardes » et « Environnement »). Ne la contourne pas : si la tâche en a besoin, arrête-toi et demande."
      fi
    done <<<"$rules"
    # Codex runs no hook for what is typed in a shell already open (write_stdin): none is opened. Same
    # for a script on a shell's stdin (pipe, heredoc), which simple_commands does not read.
    if [[ $cmd =~ ^([^ ]*/)?(ba|z|da|k|fi)?sh(\ [-+][^ ]*)*$ && $cmd != *' --version' ]]; then
      block "« $cmd » ouvre un shell dont les commandes échapperaient aux gardes : lance chaque commande directement."
    fi
    # Read rules: the usual commands that show a file. The sandbox (.codex/config.toml) stops the others.
    case $cmd in "cat "* | "head "* | "tail "* | "less "* | "more "* | "sed "*) ;; *) continue ;; esac
    read -ra words <<<"$cmd"
    for word in "${words[@]:1}"; do
      word=${word//[\"\']/}
      word=$(from_root "$word" "$2")
      if denied_path Read "${word#"$root"/}"; then block "la lecture de ${word##*/} est interdite (règle deny Read de .claude/settings.json)."; fi
    done
  done < <(printf '%s' "$1" | simple_commands)
}

# check_read_only <command line>: for a sub-agent that has no shell in Claude Code.
check_read_only() {
  local cmd
  while IFS= read -r cmd; do
    if [[ ! $cmd =~ ^(cat|head|tail|ls|wc|nl|grep|rg)(\ |$) || $cmd == *'>'* || $cmd == *--pre* ]]; then
      block "« $cmd » : ce sous-agent est en lecture seule (cat, head, tail, ls, wc, nl, grep, rg, sans redirection)."
    fi
  done < <(printf '%s' "$1" | simple_commands)
}

check_patch() { # check_patch <patch> <folder its paths start from>
  local path
  # Only the lines added: a secret already in a file can still be removed.
  sed -n 's/^+//p' <<<"$1" | bash "$here/guard-secrets.sh" || exit 2
  while IFS= read -r path; do
    path=$(from_root "${path%$'\r'}" "$2")
    if denied_path Edit "${path#"$root"/}"; then block "${path#"$root"/} ne se modifie pas (règle deny Edit de .claude/settings.json)."; fi
    path=${path//\\/\\\\}
    printf '{"tool_input":{"file_path":"%s"}}' "${path//\"/\\\"}" | bash "$here/guard-acceptance.sh" || exit 2
  done < <(sed -nE 's/^\*\*\* (Add File|Update File|Delete File|Move to): //p' <<<"$1")
}

case ${1:-} in
  pre)
    json=$(cat)
    cwd=$(hook_string "$json" cwd)
    text=$(hook_string "$json" command)
    [ -n "$text" ] || exit 0
    # The sub-agents of .claude/agents/ whose tools hold no Bash; the name comes from Codex.
    agent=$root/.claude/agents/$(hook_string "$json" agent_type | tr -cd 'A-Za-z0-9_-').md
    read_only=false
    if [ -f "$agent" ] && ! grep -qE '^tools:.*(Bash|Write|Edit)' "$agent"; then read_only=true; fi
    if [ "$(hook_string "$json" tool_name)" = apply_patch ]; then
      [ "$read_only" = false ] || block "ce sous-agent est en lecture seule."
      check_patch "$text" "${cwd:-$root}"
    else
      printf '%s' "$text" | bash "$here/guard-secrets.sh" || exit 2
      check_command "$text" "${cwd:-$root}"
      [ "$read_only" = false ] || check_read_only "$text"
    fi
    ;;
  start)
    echo "Gardes actives : hooks du projet approuvés, mêmes interdits qu'avec Claude Code."
    bash "$here/session-start.sh"
    for f in .agents/method.md .claude/web.md .claude/privacy.md; do
      if [ -f "$root/$f" ]; then printf '\n'; cat "$root/$f"; fi
    done
    ;;
  method) cat "$root/.claude/method.md" ;;
  *) block "codex.sh attend pre, start ou method." ;;
esac
exit 0
