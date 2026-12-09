#!/usr/bin/env bash
# Adds a required check to the live protect-main ruleset on GitHub (skill `add-language`, step 9).
#
#   tools/template/require-check.sh <owner>/<repo> "<job name>"
#
# The ruleset is read from GitHub, not from tools/template/protect-main.json, which only seeds the
# first import. Run it once the job has run on main, not before (ADR 0002): open PRs would block.
# Idempotent. Whatever stops it (rights, cloud proxy, no jq) is printed as a step to do by hand (exit 1).
set -euo pipefail

repo=${1:?usage: require-check.sh <owner>/<repo> "<job name>"}
check=${2:?usage: require-check.sh <owner>/<repo> "<job name>"}
add="dans le ruleset protect-main, Require status checks to pass > Add checks : « $check »."

manual() { # manual <why> [<step>]
  printf '%s\nÀ faire à la main sur https://github.com/%s/settings/rules : %s\n' "$1" "$repo" "${2:-$add}" >&2
  exit 1
}
command -v jq > /dev/null || manual "jq introuvable."
err=$(mktemp)
trap 'rm -f "$err"' EXIT
refused() { manual "refusé : $1 ($(head -c 200 "$err"))"; }

# Repository rulesets only: an organization's protect-main cannot be updated from here.
id=$(gh api "repos/$repo/rulesets?includes_parents=false&per_page=100" \
  --jq '[.[] | select(.source_type == "Repository" and .name == "protect-main") | .id] | first // empty' 2> "$err") \
  || refused "lecture des rulesets"
[ -n "$id" ] || manual "ruleset protect-main absent." \
  "New branch ruleset > Import, avec le tools/template/protect-main.json de ce dépôt, puis $add"
ruleset=$(gh api "repos/$repo/rulesets/$id" 2> "$err") || refused "lecture de protect-main"

st=0
jq -e --arg c "$check" 'any(.rules[]; .type == "required_status_checks" and any(.parameters.required_status_checks[]; .context == $c))' \
  <<< "$ruleset" > /dev/null || st=$?
case $st in
  0) echo "déjà là : $check"; exit 0 ;;
  1) ;;
  *) manual "réponse de GitHub illisible." ;;
esac
jq -e 'any(.rules[]; .type == "required_status_checks")' <<< "$ruleset" > /dev/null || manual "protect-main n'a pas de règle required_status_checks."

# Only the fields the PUT accepts, and only those GET returned: a missing bypass_actors is not erased.
body=$(jq --arg c "$check" 'with_entries(select(.key | IN("name", "target", "enforcement", "bypass_actors", "conditions", "rules")))
  | .rules |= map(if .type == "required_status_checks" then .parameters.required_status_checks += [{context: $c}] else . end)' <<< "$ruleset")
gh api -X PUT "repos/$repo/rulesets/$id" --input - <<< "$body" > /dev/null 2> "$err" || refused "mise à jour de protect-main"
echo "ok : $check ajouté à protect-main"
