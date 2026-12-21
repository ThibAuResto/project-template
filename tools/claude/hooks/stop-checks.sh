#!/usr/bin/env bash
# Stop hook, cloud sessions only (CLAUDE_CODE_REMOTE=true): while the code checks of
# tools/ci/checks.d/ fail, sends Claude back to work (exit 2, the failure on stderr). In a local
# session the user is there to see a red check.
# Limits: 3 minutes in all (past that, Claude may stop: the slow part stays with the CI), and
# 3 sends back in a row per session (then Claude may stop, as « 3 échecs de suite » of method.md).
# Does nothing without a checks.d script, when the branch changes nothing against origin/main,
# or on a tree already settled: green, over the time limit, or red after 3 tries (checking it
# again would only give the same answer).
set -u
[ "${CLAUDE_CODE_REMOTE:-}" = true ] || exit 0
budget=${STOP_CHECKS_BUDGET:-180}   # seconds; the hook timeout in .claude/settings.json is above it
max=3

here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
# shellcheck disable=SC1091 # lib.sh, next to this script
. "$here/lib.sh" || exit 0
json=$(cat)
session=$(hook_string "$json" session_id | tr -cd 'A-Za-z0-9_-')

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
shopt -s nullglob
checks=(tools/ci/checks.d/*.sh)
[ ${#checks[@]} -gt 0 ] || exit 0
git rev-parse -q --verify origin/main >/dev/null 2>&1 || exit 0
status=$(git status --porcelain 2>/dev/null)
[ -n "$(git rev-list -n 1 origin/main..HEAD 2>/dev/null)" ] || [ -n "$status" ] || exit 0

state=$(git rev-parse --git-path "claude-stop-checks-${session:-default}") || exit 0
# The tree: HEAD, the changes to tracked files and the content of untracked ones.
tree=$({ git rev-parse HEAD; printf '%s\n' "$status"; git diff HEAD
  git ls-files -o --exclude-standard | git hash-object --stdin-paths; } 2>/dev/null | git hash-object --stdin)
[ "$(sed -n 2p "$state" 2>/dev/null)" != "$tree" ] || exit 0   # this tree is settled
tries=$(sed -n 1p "$state" 2>/dev/null)
[[ $tries =~ ^[0-9]+$ ]] || tries=0

log=$(mktemp)
trap 'rm -f "$log"' EXIT
deadline=$((SECONDS + budget))
for check in "${checks[@]}"; do
  left=$((deadline - SECONDS))
  rc=0
  timeout "$((left > 0 ? left : 1))" bash "$check" >"$log" 2>&1 </dev/null || rc=$?
  [ "$rc" -eq 0 ] && continue
  if [ "$rc" -eq 124 ]; then
    printf '{"systemMessage":"Hook Stop : vérifications de checks.d arrêtées après %s s (%s) ; la CI les fera."}\n' "$budget" "${check##*/}"
  elif [ "$tries" -ge "$max" ]; then
    printf '{"systemMessage":"Hook Stop : %s échoue encore après %s essais ; arrêt permis."}\n' "${check##*/}" "$max"
  else
    echo $((tries + 1)) >"$state"
    cat >&2 <<MSG
Vérification rouge : $check (essai $((tries + 1)) sur $max). Corrige-la avant de t'arrêter.
Si tu t'arrêtes pour une question à l'utilisateur (method.md, « Buts »), redis-la : après $max essais, l'arrêt est permis.
--- fin de la sortie ---
MSG
    tail -n 40 "$log" >&2
    exit 2
  fi
  break
done
printf '0\n%s\n' "$tree" >"$state"
exit 0
