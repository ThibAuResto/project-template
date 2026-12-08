#!/usr/bin/env bash
# Shared helpers for the PreToolUse guards. Plain bash, grep and sed only (no jq, no python):
# the guards run in Git Bash on Windows as well as in Linux.

# hook_string <hook json> <key>: prints the first JSON string value of that key (command, cwd…),
# JSON-unescaped (\n, \t, \", \\). Prints nothing when the JSON has no such key.
hook_string() {
  local raw
  raw=$(printf '%s' "$1" | grep -oE "\"$2\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" | head -n 1) || return 0
  raw=${raw#*:}
  raw=${raw#"${raw%%[![:space:]]*}"}
  raw=${raw#\"}
  raw=${raw%\"}
  # \\ first through a placeholder, so that "\\n" stays a backslash followed by n.
  printf '%s' "$raw" | sed -e 's/\\\\/\x01/g' -e 's/\\n/\n/g' -e 's/\\t/ /g' -e 's/\\"/"/g' -e 's/\x01/\\/g'
}

# hook_command <hook json>: prints tool_input.command (nothing for Write, Edit…).
hook_command() { hook_string "$1" command; }

# code_only: keeps what the shell runs, drops the data. Quotes and heredocs are read in one
# pass, so that a quote inside a heredoc body (« l'app ») or a `<<EOF` inside a message
# cannot shift what counts as code.
# - A quoted string that is the script of a shell (`sh -c`, `bash -c`, `zsh -lic`…) is code:
#   its quotes become ` ; ` and its content is kept.
# - Any other quoted string is data: kept as is when it is a single plain word (a file name
#   such as ".env"), replaced by Q otherwise (commit message, PR body, grep pattern).
# - A heredoc body (after `<<WORD`, up to the line WORD) is dropped; `<<<` is a here-string.
# Jumps from one special character to the next rather than walking every character:
# Git Bash is slow, and a command can be long.
code_only() {
  local s c chunk out="" quote="" qbuf="" wrap="" hd="" line nl=$'\n'
  local shell_c='(^|[[:space:]/;&|(])(sh|bash|zsh|dash|ksh)([[:space:]]+-[A-Za-z]+)*[[:space:]]+-[A-Za-z]*c[A-Za-z]*[[:space:]]+$'
  local heredoc='^<<-?[[:space:]]*['"'"'"]?([A-Za-z_][A-Za-z0-9_]*)['"'"'"]?'
  s=$(cat)
  while [ -n "$s" ]; do
    if [ -n "$quote" ]; then # inside a data string: up to its closing quote
      if [ "$quote" = "'" ]; then chunk=${s%%"'"*}; else chunk=${s%%[\"\\]*}; fi
      qbuf+=$chunk
      s=${s:${#chunk}}
      [ -n "$s" ] || break
      if [ "${s:0:1}" = "\\" ]; then
        qbuf+=${s:1:1}
        s=${s:2}
        continue
      fi
      s=${s:1}
      quote=""
      if [[ $qbuf =~ ^[A-Za-z0-9._/@:+=,-]+$ ]]; then out+=$qbuf; else out+="Q"; fi
      continue
    fi
    chunk=${s%%[\"\'\\<"$nl"]*}
    out+=$chunk
    s=${s:${#chunk}}
    [ -n "$s" ] || break
    c=${s:0:1}
    if [ "$c" = "\\" ]; then
      out+=${s:0:2}
      s=${s:2}
    elif [ "$c" = "<" ]; then
      if [ "${s:0:3}" = "<<<" ]; then
        out+="<<<"
        s=${s:3}
      elif [[ $s =~ $heredoc ]]; then
        hd=${BASH_REMATCH[1]}
        out+="<<$hd"
        s=${s:${#BASH_REMATCH[0]}}
      else
        out+="<"
        s=${s:1}
      fi
    elif [ "$c" = "$nl" ]; then
      out+=$nl
      s=${s:1}
      if [ -n "$hd" ]; then # skip the heredoc body, terminator line included
        while [ -n "$s" ]; do
          line=${s%%"$nl"*}
          if [ "$line" = "$s" ]; then s=""; else s=${s:${#line}+1}; fi
          [ "${line#"${line%%[![:space:]]*}"}" = "$hd" ] && break
        done
        hd=""
      fi
    elif [ -n "$wrap" ] && [ "$c" = "$wrap" ]; then
      out+=" ; "
      wrap=""
      s=${s:1}
    elif [ -z "$wrap" ] && [[ $out =~ $shell_c ]]; then
      out+=" ; "
      wrap=$c
      s=${s:1}
    else
      quote=$c
      qbuf=""
      s=${s:1}
    fi
  done
  printf '%s\n' "$out"
}

# hook_path <hook json>: prints tool_input.file_path (or notebook_path), as written in the JSON.
hook_path() {
  printf '%s' "$1" | grep -Eo '"(file_path|notebook_path)"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n 1 |
    sed -E 's/.*:[[:space:]]*"(.*)"$/\1/'
}

# bash_writes_to <code> <file name ERE>: true when the code (output of code_only) writes a
# file with that name, in any folder. <file name ERE> matches the name only, without folder.
# Writes: a redirection (> >> >| 1>), tee, truncate, sed -i, mv (as source or target), and
# cp, install or ln when the file is the last argument (the target); dd of=<file>.
# Reading the file (cp .env .env.bak, grep x .env) is not a write.
bash_writes_to() {
  local path end='([[:space:];&|)]|$)' args='([[:space:]]+[^;&|]*)?' start='(^|[[:space:];&|(])'
  path="([^[:space:];&|<>]*/)?($2)"
  printf '%s\n' "$1" | grep -Eq "(>|>>|>\\|)[[:space:]]*${path}${end}" ||
    printf '%s\n' "$1" | grep -Eq "${start}(tee|truncate|mv)${args}[[:space:]]${path}${end}" ||
    printf '%s\n' "$1" | grep -Eq "${start}sed[[:space:]]+(-[A-Za-z]*i|--in-place)[^;&|]*[[:space:]]${path}${end}" ||
    printf '%s\n' "$1" | grep -Eq "${start}(cp|install|ln)${args}[[:space:]]${path}[[:space:]]*([;&|)]|\$)" ||
    printf '%s\n' "$1" | grep -Eq "${start}dd[[:space:]][^;&|]*of=${path}${end}"
}

# segments: one simple command per line (splits on newlines, && || ; | & ( ) { } ` and $( ).
segments() {
  sed -E 's/\$\(/\n/g; s/(&&|\|\||[;|&(){}`])/\n/g'
}

# wsl_project <project path>: on Windows the project path is \\wsl.localhost\<distro>\<dir>
# (or \\wsl$\…, either separator). Sets wsl_distro and wsl_dir, or returns 1 when the path
# is not in WSL or holds a quote, $ or ` (the dir is pasted into a zsh -lic '…' string).
wsl_project() {
  local p=${1//\\//}
  [[ $p =~ ^//wsl(\.localhost|\$)/([^/]+)(/[^\'\"\$\`]+)$ ]] || return 1
  # shellcheck disable=SC2034 # read by the callers
  wsl_distro=${BASH_REMATCH[2]}
  # shellcheck disable=SC2034 # read by the callers
  wsl_dir=${BASH_REMATCH[3]}
}

# secret_regex <patterns file>: the patterns of tools/secrets/patterns.txt joined into one
# extended regex (comments and blank lines dropped). Prints nothing if the file is missing.
secret_regex() {
  [ -f "$1" ] || return 0
  grep -Ev '^[[:space:]]*(#|$)' "$1" | tr -d '\r' | paste -sd '|' -
}
