#!/usr/bin/env bash
# Versions des outils : la même dans .devcontainer/Dockerfile et dans tous les workflows
# (docs/adr/0002-devcontainer.md). Un outil monté d'un seul côté échoue ici (sauf bun et uv, lus dans le Dockerfile).
#   Dockerfile : `ARG NOM_VERSION=x` et `FROM [--platform=…] image:x[-bookworm…]@sha256:… AS nom`
#                (donne NOM_VERSION ; le suffixe de distribution est retiré, pas une préversion -rc1) ;
#   workflows  : `NOM_VERSION: x` dans un env, version complète (pas seulement la majeure).
# Échoue aussi sur une image de FROM sans digest (règle 5 de .claude/rules/dockerfile.md).
# Une version présente d'un seul côté (node, gitleaks…) n'est pas comparée.
# bun et uv : seulement dans le Dockerfile (tools/ci/pinned-version.sh) ; une version écrite dans un
# workflow (BUN_VERSION, UV_VERSION, bun-version ou version de setup-uv littérale) est refusée.
# Usage : tools/ci/check-versions.sh [racine du dépôt]
set -euo pipefail
cd "${1:-$(git rev-parse --show-toplevel)}"
# `version:` n'est refusée que sous setup-uv : d'autres actions (pnpm…) ont aussi cette entrée.
if awk '
  /^ +- / { uv = ($0 ~ /uses: *astral-sh\/setup-uv/) }
  /^ +(BUN|UV)_VERSION:|^ +bun-version: *["\047]?[0-9]/ || (uv && /^ +version: *["\047]?[0-9]/) {
    print FILENAME ":" FNR ": " $0; found = 1 }
  END { exit !found }' .github/workflows/*.yml; then
  echo "bun et uv : version écrite dans un workflow ; lis-la dans le Dockerfile (tools/ci/pinned-version.sh)."
  exit 1
fi

{
  awk '
    /^ARG [A-Z0-9_]+_VERSION=/ { split($2, kv, "="); print "Dockerfile", kv[1], kv[2]; next }
    toupper($1) == "FROM" {
      i = 2; if ($i ~ /^--platform=/) i++
      image = $i; alias = (toupper($(i + 1)) == "AS") ? $(i + 2) : ""
      if (image in stages || image == "scratch") { if (alias != "") stages[alias] = 1; next }
      if (image !~ /@sha256:[0-9a-f]+$/) { print "UNPINNED", image, "-"; next }
      if (alias == "") next
      stages[alias] = 1
      name = image; sub(/@.*/, "", name); n = split(name, part, "/")
      if (split(part[n], nt, ":") < 2) { print "UNPINNED", image, "-"; next }
      tag = nt[2]; sub(/-(bookworm|bullseye|trixie|slim|alpine)[^ ]*$/, "", tag)
      print "Dockerfile", toupper(alias) "_VERSION", tag
    }' .devcontainer/Dockerfile
  for f in .github/workflows/*.yml; do
    sed -nE "s/^ +([A-Z0-9_]+_VERSION): *[\"']?([^ #\"']+).*/${f##*/} \1 \2/p" "$f"
  done
} | awk '
  $1 == "UNPINNED" { printf "image sans tag ni digest dans .devcontainer/Dockerfile : %s (épingle-la : image:x@sha256:…)\n", $2; err = 1; next }
  { if (!($2 in first)) first[$2] = $3; else if (first[$2] != $3) bad[$2] = 1
    seen[$2] = seen[$2] " " $1 "=" $3 }
  END { for (k in bad) { printf "versions différentes pour %s :%s\n", k, seen[k]; err = 1 }
        if (err) { print "Monte-les ensemble (Dockerfile et workflows), images épinglées par digest."; exit 1 }
        print "versions concordantes" }
'
