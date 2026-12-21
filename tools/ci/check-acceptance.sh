#!/usr/bin/env bash
# Signale un test d'acceptation (fichier d'un dossier acceptance/) modifié, supprimé ou renommé
# depuis le départ de la branche, changements non commités compris. Un nouveau fichier passe.
# Complète tools/claude/hooks/guard-acceptance.sh, qui ne voit pas une écriture par Bash.
#
# Usage : tools/ci/check-acceptance.sh <base>   (origin/main ; HEAD^ en CI)
# Sortie : 0 rien à signaler, 1 fichiers nommés, 2 base introuvable.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
base="$(git merge-base "${1:?base attendue, par exemple origin/main}" HEAD)" \
  || { echo "Base introuvable ou sans ancêtre commun : $1" >&2; exit 2; }

files="$(git -c core.quotePath=false diff --name-status -M --diff-filter=a "$base" -- ':(glob)**/acceptance/**')"
if [ -z "$files" ]; then echo "aucun test d'acceptation modifié, supprimé ni renommé"; exit 0; fi

[ -z "${GITHUB_ACTIONS:-}" ] || echo "::error::Test d'acceptation modifié, supprimé ou renommé : l'auteur l'accepte ou non à la relecture."
cat <<MSG
Tests d'acceptation modifiés (M), supprimés (D) ou renommés (R) :
$files
Un test d'acceptation dit ce que l'utilisateur a validé : lui seul accepte ce changement, à la relecture.
MSG
exit 1
