#!/usr/bin/env bash
# Tests de tools/ci/check-versions.sh et pinned-version.sh, sur une copie du Dockerfile et des workflows.
set -euo pipefail
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
check="$root/tools/ci/check-versions.sh"
pinned="$root/tools/ci/pinned-version.sh"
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
expect_pin() {   # outil, version attendue de pinned-version.sh, nom du cas
  local got; got="$(bash "$pinned" "$1" "$tmp" 2>/dev/null || true)"
  if [ "$got" = "$2" ]; then echo "ok   $3"; else echo "FAIL $3 (lu « $got », attendu « $2 »)"; ko=1; fi
}

reset; expect 0 "dépôt tel quel"
reset; edit $D 's#^(FROM oven/bun:)[0-9.]+#\19.9.9#'; expect 0 "bun monté dans le Dockerfile seul (PR Dependabot)"
expect_pin bun 9.9.9 "la CI lit le bun monté par Dependabot"
reset; edit $D 's#^(FROM ghcr.io/astral-sh/uv:)[0-9.]+#\19.9.9#'; expect 0 "uv monté dans le Dockerfile seul (PR Dependabot)"
expect_pin uv 9.9.9 "la CI lit l'uv monté par Dependabot"
reset; edit .github/workflows/security.yml 's/^(permissions: .*)$/\1\nenv:\n  UV_VERSION: 9.9.9/'; expect 1 "uv réécrit dans un workflow"
reset; edit .github/workflows/ci.yml 's/^( +bun-version:) .*/\1 1.4.5/'; expect 1 "bun-version littérale dans un workflow"
reset; edit .github/workflows/ci.yml 's/^( +version:) \$\{\{ steps.uv.*/\1 0.1.0/'; expect 1 "version littérale sous setup-uv"
reset; printf '    steps:\n      - uses: pnpm/action-setup@0\n        with:\n          version: 10\n' >> "$tmp/.github/workflows/ci.yml"; expect 0 "version: d'une autre action"
reset; edit $D 's/^(ARG TRIVY_VERSION=)[0-9.]+/\19.9.9/'; expect 1 "ARG Trivy différent du workflow"
reset; edit $D 's#^(FROM node:)[0-9.]+#\199.0.0#'; expect 0 "node seulement dans le Dockerfile"
reset; edit $D 's#^FROM (oven/bun:)[0-9.]+(.*) AS bun#FROM --platform=linux/amd64 \19.9.9\2 as bun#'
expect_pin bun 9.9.9 "bun en minuscules avec --platform"
reset; edit $D 's#^(FROM oven/bun:[0-9.]+)#\1-rc1#'
expect_pin bun "$(bash "$pinned" bun "$root")-rc1" "préversion de bun gardée"
reset; expect_pin node "$(sed -nE 's#^FROM node:([0-9.]+)-.*#\1#p' "$tmp/$D")" "suffixe de distribution retiré"
reset; edit $D 's#^(FROM oven/bun:[0-9.]+)@sha256:[0-9a-f]+#\1#'; expect 1 "image sans digest"
reset; edit .github/workflows/ci.yml 's/^( +ACTIONLINT_VERSION:) ([0-9.]+)/\1 "\2"/'; expect 0 "version entre guillemets dans un workflow"
exit "$ko"
