#!/usr/bin/env bash
# PreToolUse hook (Bash): approves, without a prompt, only the exact modern-web-guidance
# forms its skill uses (search, retrieve, list, legacy-scan), as run through WSL or directly,
# and only for the pinned version below. Run directly, only from the project folder (the hook
# JSON's cwd must be CLAUDE_PROJECT_DIR): a bunfig.toml or package.json elsewhere could change
# what bunx runs. Through WSL, the command itself cds into the project folder.
# A static `Bash(… bunx modern-web-guidance@1.0.2 *)` rule cannot do this safely: inside the
# `zsh -lic '…'` string, its `*` would also allow `… search x && rm -rf ~`. Here the arguments
# may only hold letters, digits, spaces and . _ / - , (no ; & | $ ` quotes or backslash), and
# legacy-scan only scans inside apps/ or packages/ (no absolute path, no ..).
# Anything else falls through to the normal permission prompt.
# Runs in Git Bash on Windows and in Linux: plain bash, grep and sed only, no jq.
set -u
# The script's own folder, whatever the separator: on Windows the path can hold backslashes.
here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
# shellcheck disable=SC1091 # lib.sh sits next to this script; shellcheck checks it on its own
. "$here/lib.sh" || {
  echo "Hook : lib.sh introuvable à côté de $0, autorisation de modern-web-guidance inactive." >&2
  exit 1
}

# Must equal the version in the vendored skill (.claude/skills/modern-web-guidance); how to
# bump it: .claude/skills/SOURCES.md. test.sh checks that they agree.
version=1.0.2

input=$(cat)
command=$(hook_string "$input" command)
[ -n "$command" ] || exit 0
cwd=$(hook_string "$input" cwd)

word='[A-Za-z0-9 ._/,-]+'
mwg="bunx modern-web-guidance@${version//./\\.} (search \"$word\"( --skill-version [A-Za-z0-9_.-]+)?|retrieve \"$word\"|list|legacy-scan (apps|packages)(/[A-Za-z0-9_-][A-Za-z0-9._-]*)*( --json)?)"
# Through WSL, only the project's own distribution (any case, as wsl.exe) and folder: a cd
# into any other folder could pick up its bunfig.toml or package.json. ~/… counts only when
# the WSL login user owns that /home/<user>, asked to WSL only for a matching command.
direct="^$" # never matches a non-empty command
wsl=$direct
tilde=$direct
owner=""
# shellcheck disable=SC2154 # wsl_distro and wsl_dir are set by wsl_project (lib.sh)
if wsl_project "${CLAUDE_PROJECT_DIR:-}"; then
  # shellcheck disable=SC2016 # a sed bracket expression, not a shell expansion
  re() { printf '%s' "$1" | sed 's/[][\\.*^$()+?{}|]/\\&/g'; }
  distro=$(re "$wsl_distro" | sed 's/[A-Za-z]/[\L&\U&]/g')
  wsl="wsl\\.exe -d $distro -- zsh -lic 'cd $(re "$wsl_dir") && $mwg'"
  if [[ $wsl_dir =~ ^/home/([^/]+)(/.*)?$ ]]; then
    owner=${BASH_REMATCH[1]}
    tilde="wsl\\.exe -d $distro -- zsh -lic 'cd $(re "~${BASH_REMATCH[2]}") && $mwg'"
  fi
fi

# Direct form: only from the project folder.
[ -n "${CLAUDE_PROJECT_DIR:-}" ] && [ "$cwd" = "$CLAUDE_PROJECT_DIR" ] && direct=$mwg

one_line() { [ "$(printf '%s\n' "$command" | wc -l)" -eq 1 ] && printf '%s\n' "$command" | grep -Eqx "$1"; }
# The whole command must match: one line, nothing before or after.
if one_line "($wsl|$direct)" \
  || { one_line "$tilde" && [ "$(wsl.exe -d "$wsl_distro" -e whoami 2>/dev/null | tr -d '\r')" = "$owner" ]; }; then
  printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"modern-web-guidance, forme exacte du skill (tools/claude/hooks/allow-web-guidance.sh)"}}'
fi
exit 0
