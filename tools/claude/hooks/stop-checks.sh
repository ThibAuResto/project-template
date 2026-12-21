#!/usr/bin/env bash
# Stop hook, cloud sessions only (CLAUDE_CODE_REMOTE=true): while the code checks of
# tools/ci/checks.d/ fail, sends Claude back to work (exit 2, the failure on stderr). In a local
# session the user is there to see a red check.
# Limits: 3 minutes in all (past that, Claude may stop: the slow part stays with the CI), and
# 3 sends back in a row per session (then Claude may stop, as « 3 échecs de suite » of method.md).
# Does nothing without a checks.d script or when the branch changes nothing against origin/main.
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
if [ -z "$(git rev-list origin/main..HEAD 2>/dev/null)" ] && [ -z "$(git status --porcelain 2>/dev/null)" ]; then
  exit 0
fi

counter=$(git rev-parse --git-path "claude-stop-checks-${session:-default}") || exit 0
log=$(mktemp)
trap 'rm -f "$log"' EXIT
deadline=$((SECONDS + budget))
failed=""
for check in "${checks[@]}"; do
  left=$((deadline - SECONDS))
  if [ "$left" -le 0 ]; then rc=124; else
    rc=0; timeout "$left" bash "$check" >"$log" 2>&1 </dev/null || rc=$?
  fi
  if [ "$rc" -eq 124 ]; then
    rm -f "$counter"
    printf '{"systemMessage":"Hook Stop : vérifications de checks.d arrêtées après %s s (%s) ; la CI les fera."}\n' "$budget" "$(basename "$check")"
    exit 0
  fi
  [ "$rc" -eq 0 ] || { failed=$check; break; }
done

if [ -z "$failed" ]; then
  rm -f "$counter"
  exit 0
fi
tries=$(cat "$counter" 2>/dev/null)
[[ $tries =~ ^[0-9]+$ ]] || tries=0
if [ "$tries" -ge "$max" ]; then
  rm -f "$counter"
  printf '{"systemMessage":"Hook Stop : %s échoue encore après %s essais ; arrêt permis."}\n' "$(basename "$failed")" "$max"
  exit 0
fi
echo $((tries + 1)) >"$counter"
{
  printf 'Vérification rouge : %s (essai %s sur %s). Corrige-la avant de t'"'"'arrêter.\n' "$failed" $((tries + 1)) "$max"
  printf 'Si tu t'"'"'arrêtes pour une question à l'"'"'utilisateur (method.md, « Buts »), redis-la : après %s essais, l'"'"'arrêt est permis.\n' "$max"
  printf -- '--- fin de la sortie ---\n'
  tail -n 40 "$log"
} >&2
exit 2
