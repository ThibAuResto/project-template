#!/usr/bin/env bash
# Adds a required check to the live protect-main ruleset on GitHub (skill `add-language`, step 9).
#
#   tools/template/require-check.sh <owner>/<repo> "<job name>"
#
# The ruleset is read from GitHub, not from tools/template/protect-main.json, which only seeds the
# first import. Run it once the job is green on the PR, or the PR blocks itself.
# Idempotent. What GitHub refuses (rights, cloud proxy) is printed as a step to do by hand (exit 1).
set -euo pipefail

repo=${1:?usage: require-check.sh <owner>/<repo> "<job name>"}
check=${2:?usage: require-check.sh <owner>/<repo> "<job name>"}

manual() {
  printf 'À faire à la main sur https://github.com/%s/settings/rules : ruleset protect-main >\n  Require status checks to pass > Add checks : « %s ».\n' "$repo" "$check" >&2
  exit 1
}

id=$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "protect-main") | .id' 2>&1) || { echo "refusé : lecture des rulesets ($(printf %s "$id" | head -c 200))" >&2; manual; }
[ -n "$id" ] || { echo "ruleset protect-main absent : le créer d'abord (tools/template/setup-repo.sh)" >&2; exit 1; }
ruleset=$(gh api "repos/$repo/rulesets/$id" 2>&1) || { echo "refusé : lecture de protect-main ($(printf %s "$ruleset" | head -c 200))" >&2; manual; }

if jq -e --arg c "$check" 'any(.rules[]; .type == "required_status_checks" and any(.parameters.required_status_checks[]; .context == $c))' <<< "$ruleset" > /dev/null; then
  echo "déjà là : $check"; exit 0
fi
jq -e 'any(.rules[]; .type == "required_status_checks")' <<< "$ruleset" > /dev/null || { echo "protect-main n'a pas de règle required_status_checks" >&2; exit 1; }

# Only the fields the PUT accepts; GET also returns id, source, _links…
body=$(jq --arg c "$check" '{name, target, enforcement, bypass_actors: (.bypass_actors // []), conditions,
  rules: [.rules[] | if .type == "required_status_checks" then .parameters.required_status_checks += [{context: $c}] else . end]}' <<< "$ruleset")
out=$(gh api -X PUT "repos/$repo/rulesets/$id" --input - <<< "$body" 2>&1) || { echo "refusé : mise à jour de protect-main ($(printf %s "$out" | head -c 200))" >&2; manual; }
echo "ok : $check ajouté à protect-main"
