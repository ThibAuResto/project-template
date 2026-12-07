#!/usr/bin/env bash
# Version d'un outil épinglée dans .devcontainer/Dockerfile, par son étape nommée (`FROM image:x@sha256:… AS nom`).
# Seule source pour bun et uv : les workflows la lisent ici, Dependabot n'a qu'un fichier à monter
# (docs/adr/0002-devcontainer.md). Même extraction que check-versions.sh (suffixe de distribution retiré).
# Usage : tools/ci/pinned-version.sh <nom> [racine du dépôt]   (bun → 1.4.5)
set -euo pipefail
name="$1"
dockerfile="${2:-$(dirname "$0")/../..}/.devcontainer/Dockerfile"
tag="$(sed -nE "s#^[Ff][Rr][Oo][Mm] +(--platform=[^ ]+ +)?[^ @]*:([^@ ]+)@[^ ]+ +[Aa][Ss] +$name *\$#\2#p" "$dockerfile" | head -1)"
tag="$(printf '%s' "$tag" | sed -E 's/-(bookworm|bullseye|trixie|slim|alpine).*$//')"
[ -n "$tag" ] || { echo "aucune étape « FROM …:<version>@sha256:… AS $name » dans $dockerfile" >&2; exit 1; }
printf '%s\n' "$tag"
