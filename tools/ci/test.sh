#!/usr/bin/env bash
# Tests de tools/ci/check-versions.sh, sur une copie du Dockerfile et des workflows.
set -euo pipefail
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
check="$root/tools/ci/check-versions.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.devcontainer" "$tmp/.github/workflows"
reset() { cp "$root/.devcontainer/Dockerfile" "$tmp/.devcontainer/"; cp "$root"/.github/workflows/*.yml "$tmp/.github/workflows/"; }
ko=0
# sed -E puis mv, pas sed -i : portable vers le sed BSD de macOS
edit() { sed -E "$2" "$tmp/$1" > "$tmp/edit.tmp" && mv "$tmp/edit.tmp" "$tmp/$1"; }
D=.devcontainer/Dockerfile
expect() {   # code attendu, nom du cas
  local rc=0; bash "$check" "$tmp" >/dev/null 2>&1 || rc=$?
  if [ "$rc" = "$1" ]; then echo "ok   $2"; else echo "FAIL $2 (code $rc, attendu $1)"; ko=1; fi
}

reset; expect 0 "dépôt tel quel"
reset; edit $D 's#^(FROM oven/bun:)[0-9.]+#\19.9.9#'; expect 1 "bun monté dans le Dockerfile seul (PR Dependabot)"
reset; edit .github/workflows/security.yml 's/^( +UV_VERSION:) [0-9.]+/\1 9.9.9/'; expect 1 "uv monté dans un seul workflow"
reset; edit $D 's/^(ARG TRIVY_VERSION=)[0-9.]+/\19.9.9/'; expect 1 "ARG Trivy différent du workflow"
reset; edit $D 's#^(FROM node:)[0-9.]+#\199.0.0#'; expect 0 "node seulement dans le Dockerfile"
reset; edit $D 's#^FROM (oven/bun:)[0-9.]+(.*) AS bun#FROM --platform=linux/amd64 \19.9.9\2 as bun#'; expect 1 "bun en minuscules avec --platform, monté seul"
reset; edit $D 's#^(FROM oven/bun:[0-9.]+)#\1-rc1#'; expect 1 "préversion de bun face à la version du workflow"
reset; edit $D 's#^(FROM oven/bun:[0-9.]+)@sha256:[0-9a-f]+#\1#'; expect 1 "image sans digest"
reset; edit .github/workflows/security.yml 's/^( +UV_VERSION:) ([0-9.]+)/\1 "\2"/'; expect 0 "version entre guillemets dans un workflow"
exit "$ko"
