#!/usr/bin/env bash
# Tests de tools/ci/check-versions.sh, sur une copie du Dockerfile et des workflows.
set -euo pipefail
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
check="$root/tools/ci/check-versions.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.devcontainer" "$tmp/.github/workflows"
reset() { cp "$root/.devcontainer/Dockerfile" "$tmp/.devcontainer/"; cp "$root"/.github/workflows/*.yml "$tmp/.github/workflows/"; }
ko=0
expect() {   # code attendu, nom du cas
  local rc=0; bash "$check" "$tmp" >/dev/null 2>&1 || rc=$?
  if [ "$rc" = "$1" ]; then echo "ok   $2"; else echo "FAIL $2 (code $rc, attendu $1)"; ko=1; fi
}

reset; expect 0 "dépôt tel quel"
reset; sed -i -E 's#^(FROM oven/bun:)[0-9.]+#\19.9.9#' "$tmp/.devcontainer/Dockerfile"; expect 1 "bun monté dans le Dockerfile seul (PR Dependabot)"
reset; sed -i -E 's/^( +UV_VERSION:) [0-9.]+/\1 9.9.9/' "$tmp/.github/workflows/security.yml"; expect 1 "uv monté dans un seul workflow"
reset; sed -i -E 's/^(ARG TRIVY_VERSION=)[0-9.]+/\19.9.9/' "$tmp/.devcontainer/Dockerfile"; expect 1 "ARG Trivy différent du workflow"
reset; sed -i -E 's#^(FROM node:)[0-9.]+#\199.0.0#' "$tmp/.devcontainer/Dockerfile"; expect 0 "node seulement dans le Dockerfile"
exit "$ko"
