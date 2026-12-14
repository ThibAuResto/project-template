#!/usr/bin/env bash
# Shared helpers for the Claude Code hooks. Plain bash, grep and sed only (no jq, no python):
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
