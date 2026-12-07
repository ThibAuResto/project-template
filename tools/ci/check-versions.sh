#!/usr/bin/env bash
# Versions des outils : la même dans .devcontainer/Dockerfile et dans tous les workflows
# (docs/adr/0002-devcontainer.md). Une PR Dependabot qui n'en monte qu'une échoue ici.
#   Dockerfile : `ARG NOM_VERSION=x` et `FROM image:x[-…]@sha256:… AS nom` (donne NOM_VERSION) ;
#   workflows  : `NOM_VERSION: x` dans un env.
# Une version présente d'un seul côté (node, gitleaks…) n'est pas comparée.
# Usage : tools/ci/check-versions.sh [racine du dépôt]
set -euo pipefail
cd "${1:-$(git rev-parse --show-toplevel)}"

{
  sed -nE 's/^ARG ([A-Z0-9_]+_VERSION)=([^ ]+).*/Dockerfile \1 \2/p' .devcontainer/Dockerfile
  sed -nE 's/^FROM [^ :]+:([^@ ]+)@sha256:[0-9a-f]+ AS ([a-z0-9_]+).*/Dockerfile \2_VERSION \1/p' .devcontainer/Dockerfile \
    | awk '{ sub(/-.*/, "", $3); print $1, toupper($2), $3 }'
  for f in .github/workflows/*.yml; do
    sed -nE "s/^ +([A-Z0-9_]+_VERSION): *([^ #]+).*/${f##*/} \1 \2/p" "$f"
  done
} | awk '
  { if (!($2 in first)) first[$2] = $3; else if (first[$2] != $3) bad[$2] = 1
    seen[$2] = seen[$2] " " $1 "=" $3 }
  END { for (k in bad) { printf "versions différentes pour %s :%s\n", k, seen[k]; err = 1 }
        if (err) { print "Monte-les ensemble (Dockerfile et workflows)."; exit 1 }
        print "versions concordantes" }
'
