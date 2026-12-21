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

# denied_path <rules of Edit or Read> <path from the root>: gitignore-like, the last matching rule wins
# (`!` allows).
denied_path() {
  local rule hit=1 no target
  while IFS= read -r rule; do
    no=${rule#!}
    case $no in /*) target=/$2 ;; */*) target=$2 ;; *) target=${2##*/} ;; esac
    # shellcheck disable=SC2053 # the rule is a pattern
    [[ $target == $no ]] || continue
    if [ "$no" = "$rule" ]; then hit=0; else hit=1; fi
  done <<<"$1"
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
# newlines and parentheses outside quotes, enters $(…) and `…`, skips comments, $((…)) and heredoc
# bodies, drops leading VAR=x and words such as then, env or timeout 60. A redirection leaves its command
# and becomes a line of its own: « cat <file> » for an input, « > <file> » for an output (not for
# /dev/null, nor 2>&1). A quote, $( or heredoc never closed gives the line « !unclosed ».
simple_commands() {
  LC_ALL=C awk '
    function emit(t) {
      gsub(/[ \t\n]+/, " ", t); sub(/^ /, "", t); sub(/ $/, "", t)
      while (sub(/^[A-Za-z_][A-Za-z0-9_]*[+]?=([^ "\047]|"([^"\\]|\\.)*"|\047[^\047]*\047)* /, "", t) ||
             sub(/^(then|do|else|elif|if|while|until|!|[{]|time|nohup|command|exec) /, "", t) ||
             sub(/^([^ ]*\/)?env( (-u|-C) [^ ]+| -[^ ]+)* /, "", t) ||
             sub(/^([^ ]*\/)?timeout( (-k|-s) [^ ]+| -[^ ]+)* [0-9.]+[smhd]? /, "", t)) ;
      if (t != "") print t
    }
    function end_redirect(  t, op) {
      if (rd == "") return
      t = buf; op = rd; buf = rbuf " "; rd = ""
      if (op == "<") emit("cat " t)
      else if (op == ">" && t !~ /^(\/dev\/(null|stdout|stderr)|[0-9]*-?)$/) emit("> " t)
    }
    function flush(  t) { end_redirect(); t = buf; buf = ""; emit(t) }
    function push(kind) { sp++; sbuf[sp] = buf; sq[sp] = q; sk[sp] = kind; srd[sp] = rd; srb[sp] = rbuf; buf = ""; q = 0; rd = "" }
    function pop() { flush(); buf = sbuf[sp] "_"; q = sq[sp]; rd = srd[sp]; rbuf = srb[sp]; sp-- }
    # The end of the arithmetic opened by the « (( » at position p, 0 when it is not one.
    function arithmetic(p,  depth, k, ch) {
      for (k = p; k <= n; k++) {
        ch = substr(s, k, 1)
        if (ch == "(") depth++
        else if (ch == ")" && --depth == 1) return substr(s, k + 1, 1) == ")" ? k + 1 : 0
      }
      return 0
    }
    BEGIN { RS = "\001" }
    {
      s = $0; n = length(s); q = 0; sp = 0; docs = 0; rd = ""; open = 0
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1); d = substr(s, i + 1, 1)
        if (q == 1) { if (c == "\047") q = 0; buf = buf c; continue }
        if (c == "\\") { buf = buf (d == "\n" ? " " : c d); i++; continue }
        if (q == 3) { if (c == "\047") q = 0; buf = buf c; continue }
        if (c == "`") { if (sp && sk[sp] == "`") pop(); else push("`"); continue }
        if (c == "$" && d == "(") {
          if (substr(s, i + 2, 1) == "(" && (e = arithmetic(i + 1))) { buf = buf "_"; i = e; continue }
          push("("); i++; continue
        }
        if (q == 2) { if (c == "\"") q = 0; buf = buf c; continue }
        if (c == "$" && d == "\047") { q = 3; buf = buf d; i++; continue }
        if (c == "\047") { q = 1; buf = buf c; continue }
        if (c == "\"") { q = 2; buf = buf c; continue }
        if (c == "#" && (i == 1 || substr(s, i - 1, 1) ~ /[ \t\n;|&(]/)) {
          while (i < n && substr(s, i + 1, 1) != "\n") i++
          continue
        }
        if (c == "<" && d == "<" && substr(s, i + 2, 1) != "<" &&
            match(substr(s, i, 200), /^<<-?[ \t]*["\047\\]?[A-Za-z0-9_.-]+["\047]?/)) {
          w = substr(s, i, RLENGTH); i += RLENGTH - 1
          sub(/^<<-?[ \t]*/, "", w); gsub(/["\047\\]/, "", w); doc[++docs] = w
          continue
        }
        if (c == "\n" && docs) {
          for (k = 1; k <= docs; k++) {
            found = 0
            while (i < n && !found) {
              rest = substr(s, i + 1); e = index(rest, "\n"); line = e ? substr(rest, 1, e - 1) : rest
              i += length(line) + 1; sub(/^\t+/, "", line); found = line == doc[k]
            }
            if (!found) open = 1
          }
          docs = 0; flush(); continue
        }
        if (c == "&" && d == ">") continue
        if (c ~ /[<>]/ && d != "(") {
          end_redirect()
          sub(/(^|[ \t])[0-9]+$/, " ", buf)
          match(substr(s, i, 4), /^[<>]+[&|]?/); w = substr(s, i, RLENGTH); i += RLENGTH - 1
          rbuf = buf; buf = ""; rd = w == "<<<" ? "text" : substr(w, 1, 1)
          continue
        }
        if (rd != "" && c ~ /[ \t]/) { if (buf != "") end_redirect(); continue }
        if (c == "(") {
          if (d == "(" && buf ~ /^[ \t]*$/ && (e = arithmetic(i))) { i = e; continue }
          if (sp) push("s"); else flush()
          continue
        }
        if (c == ")") { if (sp) { pop(); if (sk[sp + 1] == "s") flush() } else flush(); continue }
        if (c ~ /[;|&\n]/) { flush(); continue }
        buf = buf c
      }
      if (q || sp || docs || open) print "!unclosed"
      while (sp) pop()
      flush()
    }'
}

# Commands that show a file: checked against the Read rules, and allowed to a read-only sub-agent.
readers='cat|head|tail|nl|wc'

check_reads() { # check_reads <simple command> <folder it runs in>
  local rules word words file
  # grep and rg are left out: they often name .env as a pattern. The sandbox (.codex/config.toml) stops them.
  [[ $1 =~ ^($readers|less|more|sed)\  ]] || return 0
  rules=$(deny_rules Read)
  read -ra words <<<"$1"
  for word in "${words[@]:1}"; do
    word=$(from_root "${word//[\"\']/}" "$2")
    while IFS= read -r file; do   # a pattern (.env*) stands for the files it finds
      if denied_path "$rules" "${file#"$root"/}"; then block "la lecture de ${file##*/} est interdite (règle deny Read de .claude/settings.json)."; fi
    done < <(printf '%s\n' "$word"; [[ $word != *[*?[]* ]] || compgen -G "$word")
  done
}

# opens_shell <simple command>: a shell with neither -c nor a script. Codex runs no hook for what is typed
# in a shell already open (write_stdin), and simple_commands does not read a script given on stdin.
opens_shell() {
  local word words next=false
  [[ $1 =~ ^([^ ]*/)?(ba|z|da|k|fi)?sh(\ |$) ]] || return 1
  read -ra words <<<"$1"
  for word in "${words[@]:1}"; do
    if [ "$next" = true ]; then next=false; continue; fi
    case $word in
      --version | --help) return 1 ;;
      --rcfile | --init-file) next=true ;;
      - | --) ;;
      --*) ;;
      -*s*) return 0 ;;
      -*c*) return 1 ;;
      -*[oO] | +*[oO]) next=true ;;
      -* | +*) ;;
      *) return 1 ;;
    esac
  done
}

check_command() { # check_command <command line> <folder it runs in>
  local rules cmd rule bare name
  rules=$(deny_rules Bash)
  [ -n "$rules" ] || block "aucune règle deny lue dans .claude/settings.json, les gardes ne peuvent pas tourner."
  while IFS= read -r cmd; do
    [ "$cmd" != "!unclosed" ] || block "un guillemet, un \$( ou un heredoc n'est pas fermé : la commande ne peut pas être vérifiée."
    name=${cmd%% *}
    name=${name##*/}${cmd#"${cmd%% *}"}   # /usr/bin/git stash is git stash
    while IFS= read -r rule; do
      bare=${rule% \*}   # as in Claude Code, « npm * » also covers « npm » alone
      # shellcheck disable=SC2053 # the rule is a pattern
      if [[ $cmd == $rule || $cmd == "$bare" || $name == $rule || $name == "$bare" ]]; then
        block "« $rule » est interdit par une règle deny de .claude/settings.json (method.md, « Gardes » et « Environnement »). Ne la contourne pas : si la tâche en a besoin, arrête-toi et demande."
      fi
    done <<<"$rules"
    if opens_shell "$cmd"; then block "« $cmd » ouvre un shell dont les commandes échapperaient aux gardes : lance chaque commande directement."; fi
    # A patch through the shell: checked like the tool when it is alone, else its folder is unknown.
    if [[ $name =~ ^apply_?patch(\ |$) ]]; then
      if [[ $1 =~ ^apply_?patch\ *\<\< && $(simple_commands <<<"$1") == "$cmd" ]]; then check_patch "$1" "$2"
      else block "apply_patch dans une commande plus longue : lance-le seul, pour que le changement soit vérifié."; fi
    fi
    check_reads "$cmd" "$2"
  done < <(printf '%s' "$1" | simple_commands)
}

# read_only_agent <name>: a sub-agent of .claude/agents/ whose `tools:` line names nothing that runs or writes.
read_only_agent() {
  local file=$root/.claude/agents/$1.md
  [ -f "$file" ] && grep -qE '^tools: *[^ ]' "$file" && ! grep -qE '^tools:.*(Bash|Write|Edit)' "$file"
}

check_read_only() { # check_read_only <command line>: for such a sub-agent
  local cmd
  while IFS= read -r cmd; do
    # rg --pre and --hostname-bin run a program.
    if [[ ! $cmd =~ ^($readers|ls|grep|rg)(\ |$) || ${cmd//[\"\'\\]/} =~ \ --(pre|hostname-bin)([= ]|$) ]]; then
      block "« $cmd » : ce sous-agent est en lecture seule (${readers//|/, }, ls, grep, rg, sans redirection)."
    fi
  done < <(printf '%s' "$1" | simple_commands)
}

check_patch() { # check_patch <patch> <folder its paths start from>
  local path rules
  rules=$(deny_rules Edit)
  # Only the lines added: a secret already in a file can still be removed.
  sed -n 's/^+//p' <<<"$1" | bash "$here/guard-secrets.sh" || exit 2
  while IFS= read -r path; do
    path=$(from_root "${path%$'\r'}" "$2")
    if denied_path "$rules" "${path#"$root"/}"; then block "${path#"$root"/} ne se modifie pas (règle deny Edit de .claude/settings.json)."; fi
    [[ $path == */acceptance/* ]] || continue   # the hook's own pre-filter: one process less per file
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
    agent=$(hook_string "$json" agent_type | tr -cd 'A-Za-z0-9_-')
    if [ "$(hook_string "$json" tool_name)" = apply_patch ]; then
      if read_only_agent "$agent"; then block "ce sous-agent est en lecture seule."; fi
      check_patch "$text" "${cwd:-$root}"
    else
      printf '%s' "$text" | bash "$here/guard-secrets.sh" || exit 2
      check_command "$text" "${cwd:-$root}"
      if read_only_agent "$agent"; then check_read_only "$text"; fi
    fi
    ;;
  start)
    echo "Gardes actives : hooks du projet approuvés, mêmes interdits qu'avec Claude Code."
    # Codex approves hooks one by one: this one running does not prove that the other does.
    echo "Vérifie-les avant toute autre commande : lance « git stash list », qui doit être refusé (« Bloqué »). S'il passe, arrête-toi et demande à l'utilisateur d'approuver tous les hooks (/hooks)."
    bash "$here/session-start.sh"
    # The @ imports of AGENTS.md, which Codex does not follow; method.md has its own event.
    while IFS= read -r f; do
      if [ -f "$root/$f" ] && [ "$f" != .claude/method.md ]; then printf '\n'; cat "$root/$f"; fi
    done < <(echo .agents/method.md; sed -n 's/^@\([^ ~/][^ ]*\)$/\1/p' "$root/AGENTS.md")
    ;;
  method) cat "$root/.claude/method.md" ;;
  *) block "codex.sh attend pre, start ou method." ;;
esac
exit 0
