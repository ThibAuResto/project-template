#!/usr/bin/env bash
# Version suivante et notes de version de Promote (.github/workflows/promote.yml), depuis les
# Conventional Commits depuis le dernier tag v* (git-cliff, règles de cliff.toml).
# Écrit les notes dans <fichier> et affiche la version. Code 3 : rien à promouvoir.
# Usage : GIT_CLIFF_VERSION=x.y.z tools/ci/next-version.sh <fichier>   (depuis la racine du dépôt)
set -euo pipefail
: "${GIT_CLIFF_VERSION:?GIT_CLIFF_VERSION manquante (voir promote.yml)}"
notes="${1:?fichier des notes manquant}"
cliff() { bunx "git-cliff@$GIT_CLIFF_VERSION" "$@"; }
last="$(git describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null || true)"
next="$(cliff --bumped-version)"
# git-cliff renvoie le dernier tag tel quel quand aucun commit ne fait monter la version
if [ "$next" = "$last" ]; then
  echo "Rien à promouvoir : ni feat, ni fix, ni perf, ni revert, ni changement cassant depuis $last." >&2
  exit 3
fi
cliff --unreleased --tag "$next" --strip all --output "$notes"
echo "$next"
