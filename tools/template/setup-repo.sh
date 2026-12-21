#!/usr/bin/env bash
# Configures a GitHub repository the way the project template expects (skill `bootstrap`).
#
#   tools/template/setup-repo.sh <owner>/<repo> "<first milestone>" [--template]
#
# Squash merge only (PR title as the commit), branches deleted on merge, labels, first milestone,
# Dependabot alerts and security updates, ruleset protect-main (tools/template/protect-main.json).
# protect-main requires a code owner's review: without .github/CODEOWNERS (option HAS_TEAM), no file has one.
# --template also ticks "Template repository" and requires the template's own check, « Modèle (rendu et vérifications) ».
# Idempotent: what already exists is left as is, except the template's labels, reset to its name,
# color and description. GitHub's other default labels (duplicate, wontfix…) are kept.
# What GitHub refuses is listed at the end, as steps to do by hand in the GitHub web interface
# (exit code 1).
set -euo pipefail

repo=${1:?usage: setup-repo.sh <owner>/<repo> "<milestone>" [--template]}
milestone=${2:?usage: setup-repo.sh <owner>/<repo> "<milestone>" [--template]}
is_template=false
[ "${3:-}" = "--template" ] && is_template=true
here=$(cd "$(dirname "$0")" && pwd)

failed=()
manual() { # the steps GitHub refused, to do in the web interface
  local step
  for step in "${failed[@]}"; do
    case $step in
      settings) printf '  - General > Pull Requests : seul « Allow squash merging » coché, « Default commit message » =\n    « Pull request title and description », « Automatically delete head branches » coché.%s\n' "$($is_template && echo ' En haut de General : « Template repository » coché.')" ;;
      alerts) printf '  - Settings > Advanced Security : « Dependabot alerts » puis « Dependabot security updates » activés.\n' ;;
      fixes) printf '  - Settings > Advanced Security : « Dependabot security updates » activé.\n' ;;
      label*) printf '  - Issues > Labels : %s.\n' "${step#label }" ;;
      milestone) printf '  - Issues > Milestones : « %s ».\n' "$milestone" ;;
      ruleset) printf '  - Après le premier passage de la CI sur main (GitHub ne propose une vérification obligatoire\n    qu'\''après avoir vu son job) : Rules > Rulesets > New branch ruleset > Import, avec le\n    tools/template/protect-main.json de ce dépôt.\n    %s\n' "$($is_template && echo 'Puis y ajouter la vérification « Modèle (rendu et vérifications) ».' || echo 'Sans y ajouter « Modèle (rendu et vérifications) », qui n'\''existe que dans le dépôt du modèle.')" ;;
    esac
  done
}

call() { # call <description> <step> gh-api-args… ; 422 (already exists) is fine
  local out what=$1 step=$2
  shift 2
  if ! out=$(gh api "$@" 2>&1); then
    case $out in *"already_exists"*|*"already exists"*) echo "déjà là : $what" ;; *) echo "refusé : $what ($(printf %s "$out" | head -c 200))" >&2; failed+=("$step") ;; esac
  else echo "ok : $what"; fi
}

call "réglages de fusion" settings -X PATCH "repos/$repo" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY \
  -F delete_branch_on_merge=true -F is_template=$is_template

# Dependabot alerts first: security updates need them, so a refusal of the alerts skips the updates
# (one manual step covers both). Both answer 204 and are idempotent.
call "alertes Dependabot" alerts -X PUT "repos/$repo/vulnerability-alerts"
if [[ " ${failed[*]-} " != *" alerts "* ]]; then
  call "mises à jour de sécurité Dependabot" fixes -X PUT "repos/$repo/automated-security-fixes"
fi

while IFS='|' read -r name color desc; do
  if out=$(gh api "repos/$repo/labels/$name" 2>&1); then # GitHub's defaults (bug…) already exist
    call "label $name (mis à jour)" "label $name" -X PATCH "repos/$repo/labels/$name" \
      -f new_name="$name" -f color="$color" -f description="$desc"
  elif [[ $out == *"HTTP 404"* ]]; then
    call "label $name" "label $name" -X POST "repos/$repo/labels" -f name="$name" -f color="$color" -f description="$desc"
  else
    echo "refusé : label $name ($(printf %s "$out" | head -c 200))" >&2; failed+=("label $name")
  fi
done <<'LABELS'
idea|c5def5|Idée parquée, à trier (/sort)
product|5319e7|Décision produit ou de stack (/grilling)
bug|d73a4a|Quelque chose ne marche pas
enhancement|a2eeef|Amélioration ou nouvelle fonctionnalité
documentation|0075ca|Documentation
LABELS

call "jalon $milestone" milestone -X POST "repos/$repo/milestones" -f title="$milestone"

if grep -qx protect-main <<< "$(gh api "repos/$repo/rulesets" --jq '.[].name' 2>/dev/null)"; then
  echo "déjà là : ruleset protect-main"
else
  ruleset=$(cat "$here/protect-main.json")
  $is_template && ruleset=${ruleset/'{ "context": "Secrets (gitleaks)" }'/'{ "context": "Secrets (gitleaks)" }, { "context": "Modèle (rendu et vérifications)" }'}
  if $is_template && [[ $ruleset != *Modèle* ]]; then echo "protect-main.json a changé : « Modèle » non ajouté" >&2; exit 1; fi
  call "ruleset protect-main" ruleset -X POST "repos/$repo/rulesets" --input <(printf '%s\n' "$ruleset")
fi

if [ ${#failed[@]} -gt 0 ]; then
  printf '\nÀ faire à la main sur https://github.com/%s/settings :\n' "$repo" >&2
  manual >&2
  exit 1
fi
echo "dépôt configuré"
