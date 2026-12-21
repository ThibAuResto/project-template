#!/usr/bin/env bash
# Signale un test d'acceptation (fichier d'un dossier acceptance/) modifié, supprimé ou renommé
# depuis le départ de la branche, changements non commités compris. Un nouveau fichier passe.
# Complète tools/claude/hooks/guard-acceptance.sh, qui ne voit pas une écriture par Bash.
# Limite : un test créé puis modifié dans la même branche passe pour un nouveau fichier.
#
# Usage : tools/ci/check-acceptance.sh <base>   (origin/main ; HEAD^ en CI)
# Sortie : 0 rien à signaler, 1 fichiers nommés, 2 contrôle impossible (base absente ou introuvable).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
[ $# -eq 1 ] || { echo "Une base attendue, par exemple origin/main" >&2; exit 2; }
base="$(git merge-base "$1" HEAD)" \
  || { echo "Base introuvable ou sans ancêtre commun : $1 (clone partiel ? git fetch --unshallow)" >&2; exit 2; }

changed() { git -c core.quotePath=false diff --name-status -M --diff-filter=a "$@" -- ':(glob)**/acceptance/**'; }
committed="$(changed "$base" HEAD)"   # à part : un changement commité puis défait sans commit reste dans la PR
worktree="$(changed "$base")"
files="$(printf '%s\n' "$committed" "$worktree" | sed '/^$/d' | sort -u)"
if [ -z "$files" ]; then echo "aucun test d'acceptation modifié, supprimé ni renommé"; exit 0; fi

[ -z "${GITHUB_ACTIONS:-}" ] || echo "::error::Test d'acceptation modifié, supprimé ou renommé : l'auteur l'accepte ou non à la relecture."
cat <<MSG
Tests d'acceptation modifiés (M), supprimés (D), renommés (R) ou changés de type (T) :
$files
Un test d'acceptation dit ce que l'utilisateur a validé : lui seul accepte ce changement, à la relecture.
MSG
exit 1
