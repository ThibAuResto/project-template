#!/usr/bin/env bash
# Configures a GitHub repository the way the project template expects (skill `bootstrap`).
#
#   tools/template/setup-repo.sh <owner>/<repo> "<first milestone>" [--template]
#
# Squash merge only (PR title as the commit), branches deleted on merge, labels, first milestone,
# ruleset protect-main (tools/template/protect-main.json). --template also ticks "Template repository".
# Idempotent: what already exists is left as is. Stops at the first refusal and prints the steps
# to do by hand in the GitHub web interface.
set -euo pipefail

repo=${1:?usage: setup-repo.sh <owner>/<repo> "<milestone>" [--template]}
milestone=${2:?usage: setup-repo.sh <owner>/<repo> "<milestone>" [--template]}
is_template=false
[ "${3:-}" = "--template" ] && is_template=true
here=$(cd "$(dirname "$0")" && pwd)

manual() {
  cat >&2 <<MANUAL

GitHub a refusé : $1
À faire à la main sur https://github.com/$repo/settings :
  1. General > Pull Requests : seul « Allow squash merging » coché, « Default commit message » =
     « Pull request title and description » ; cocher « Automatically delete head branches ».
     $( $is_template && echo '« Template repository » coché (en haut de General).' )
  2. Issues > Labels : idea, product, bug, enhancement, documentation.
  3. Issues > Milestones : « $milestone ».
  4. Rules > Rulesets > New branch ruleset : importer tools/template/protect-main.json
     (ou le recréer : branche par défaut, suppression et force-push interdits, PR obligatoire
     en squash, vérifications obligatoires listées dans le fichier).
MANUAL
  exit 1
}

call() { # call <description> gh-api-args… ; 422 (already exists) is fine
  local out
  if ! out=$(gh api "$@" 2>&1); then
    case $out in *"already_exists"*|*"already exists"*) echo "déjà là : $1" ;; *) echo "$out" >&2; manual "$1" ;; esac
  else echo "ok : $1"; fi
}

call "réglages de fusion" -X PATCH "repos/$repo" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY \
  -F delete_branch_on_merge=true -F is_template=$is_template

while IFS='|' read -r name color desc; do
  call "label $name" -X POST "repos/$repo/labels" -f name="$name" -f color="$color" -f description="$desc"
done <<'LABELS'
idea|c5def5|Idée parquée, à trier (/sort)
product|5319e7|Décision produit ou de stack (/grilling)
bug|d73a4a|Quelque chose ne marche pas
enhancement|a2eeef|Amélioration ou nouvelle fonctionnalité
documentation|0075ca|Documentation
LABELS

call "jalon $milestone" -X POST "repos/$repo/milestones" -f title="$milestone"

if gh api "repos/$repo/rulesets" --jq '.[].name' 2>/dev/null | grep -qx protect-main; then
  echo "déjà là : ruleset protect-main"
else
  call "ruleset protect-main" -X POST "repos/$repo/rulesets" --input "$here/protect-main.json"
fi
