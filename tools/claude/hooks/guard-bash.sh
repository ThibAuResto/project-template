#!/usr/bin/env bash
# PreToolUse hook (Bash): bun only, never npm nor npx (CLAUDE.md, « Environnement »).
# Runs in Git Bash on Windows and in Linux: plain bash, grep and sed only, no jq.
# Only looks at tool_input.command, drops heredoc bodies and quoted data (commit messages,
# PR bodies, grep patterns), then checks the first word of each simple command, after the
# wrappers that run another command (sudo, env, time, xargs, nohup, exec, command, nice,
# stdbuf, timeout, devcontainer exec, sh -c).
set -u
# The script's own folder, whatever the separator: on Windows the path can hold backslashes.
here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
# shellcheck disable=SC1091 # lib.sh sits next to this script; shellcheck checks it on its own
. "$here/lib.sh" || {
  echo "Hook : lib.sh introuvable à côté de $0, garde npm inactif." >&2
  exit 1 # visible error, but not a block: a broken hook must not stop every command
}

input=$(cat)
command=$(hook_command "$input")
[ -n "$command" ] || exit 0

blocked=""
while IFS= read -r seg; do
  read -ra w <<<"$seg"
  i=0
  duration=0
  while [ "$i" -lt "${#w[@]}" ]; do
    word=${w[i]}
    case $word in
      sudo | env | time | xargs | nohup | exec | nice | stdbuf) i=$((i + 1)) ;;
      command) # `command -v npm` only checks that npm exists
        [[ ${w[i + 1]:-} == -[vV] ]] && break
        i=$((i + 1)) ;;
      timeout) # timeout [options] <duration> <command>
        i=$((i + 1))
        duration=1 ;;
      -u | -g | -C | -I | -n | -L | -P | -k | -s) # wrapper options that take a value
        if [ "$i" -gt 0 ]; then i=$((i + 2)); else break; fi ;;
      -*) # other options of the wrapper (xargs -0, env -i, stdbuf -oL…)
        if [ "$i" -gt 0 ]; then i=$((i + 1)); else break; fi ;;
      [A-Za-z_]*=*) i=$((i + 1)) ;; # VAR=value prefix
      bunx | bun) # `bunx @devcontainers/cli@… exec --workspace-folder . <command>`
        if [[ ${w[i + 1]:-} == @devcontainers/cli* && ${w[i + 2]:-} == exec ]]; then
          i=$((i + 3))
          while [[ ${w[i]:-} == --* ]]; do
            if [[ ${w[i]} == *=* ]]; then i=$((i + 1)); else i=$((i + 2)); fi
          done
        else
          break
        fi ;;
      *)
        if [ "$duration" = 1 ]; then # the duration of timeout
          duration=0
          i=$((i + 1))
        else
          break
        fi ;;
    esac
  done
  first=${w[i]:-}
  case ${first##*/} in
    npm | npx | npm.cmd | npx.cmd) blocked=$first ;;
  esac
done < <(printf '%s\n' "$command" | code_only | segments)

if [ -n "$blocked" ]; then
  cat >&2 <<'MSG'
Bloqué : ce projet utilise bun, jamais npm ni npx (CLAUDE.md, « Environnement »).
Traduis : npm install → bun install, npm run <script> → bun run <script>, npx <outil> → bunx <outil>.
MSG
  exit 2
fi
exit 0
