#!/usr/bin/env bash
# Version d'un outil épinglée dans .devcontainer/Dockerfile, seule source (docs/adr/0002-devcontainer.md) :
# étape nommée (`FROM image:x@sha256:… AS nom`, suffixe de distribution retiré) ou `ARG NOM_VERSION=x`.
# Les workflows, local-checks.sh et install-tool.sh la lisent ici : une version ne s'écrit qu'une fois.
# Usage : tools/ci/pinned-version.sh <nom> [racine du dépôt]   (bun → 1.4.5, shellcheck → 0.12.0)
set -euo pipefail
name="$1"
dockerfile="${2:-$(dirname "$0")/../..}/.devcontainer/Dockerfile"
tag="$(sed -nE "s#^[Ff][Rr][Oo][Mm] +(--platform=[^ ]+ +)?[^ @]*:([^@ ]+)@[^ ]+ +[Aa][Ss] +$name *\$#\2#p" "$dockerfile" | head -1)"
tag="$(printf '%s' "$tag" | sed -E 's/-(bookworm|bullseye|trixie|slim|alpine).*$//')"
var="$(tr '[:lower:]' '[:upper:]' <<<"$name")_VERSION"   # tr : bash 3.2 (macOS) n'a pas ${name^^}
[ -n "$tag" ] || tag="$(sed -nE "s/^ARG $var=([^ ]+).*/\1/p" "$dockerfile" | head -1)"
[ -n "$tag" ] || { echo "ni « FROM …:<version>@sha256:… AS $name » ni « ARG $var= » dans $dockerfile" >&2; exit 1; }
printf '%s\n' "$tag"
