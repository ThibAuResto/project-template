#!/usr/bin/env bash
# Tests de tools/ci/next-version.sh (Promote) sur un dépôt jetable, avec le cliff.toml du dépôt et la
# version de git-cliff de promote.yml. Il faut bun (et le registre npm la première fois).
set -euo pipefail
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
if [ ! -f "$root/.github/workflows/promote.yml" ]; then echo "promote.yml absent : test sauté."; exit 0; fi
GIT_CLIFF_VERSION="$(sed -nE 's/^ +GIT_CLIFF_VERSION: *"?([0-9.]+).*/\1/p' "$root/.github/workflows/promote.yml")"
export GIT_CLIFF_VERSION
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main
git config user.name test; git config user.email test@example.invalid; git config commit.gpgsign false
cp "$root/cliff.toml" .
ko=0
commit() { git commit -q --allow-empty -m "$1"; }
expect() {   # version attendue (ou « rien »), nom du cas
  local got rc=0
  got="$(bash "$root/tools/ci/next-version.sh" "$tmp/notes.md" 2>/dev/null)" || rc=$?
  [ "$rc" = 3 ] && got=rien
  if [ "$got" = "$1" ]; then echo "ok   $2"; else echo "FAIL $2 (obtenu « $got », code $rc, attendu « $1 »)"; ko=1; fi
}
notes_has() {   # texte attendu dans les notes, nom du cas
  if grep -qF -- "$1" "$tmp/notes.md"; then echo "ok   $2"; else echo "FAIL $2"; sed 's/^/     /' "$tmp/notes.md"; ko=1; fi
}

commit "chore: init"; expect v0.1.0 "aucun tag : première version v0.1.0"
git tag v0.1.0
commit "docs: readme"; commit "chore(deps): bump"; expect rien "docs et chore seuls : rien à promouvoir"
commit "fix: bouton"; expect v0.1.1 "fix → correctif"
notes_has "- bouton" "notes : le fix y est"
if grep -q readme "$tmp/notes.md"; then echo "FAIL notes : docs n'y est pas"; ko=1; else echo "ok   notes : docs n'y est pas"; fi
commit "feat(api): export"; expect v0.2.0 "feat → mineure"
notes_has "api : export" "notes : portée affichée"
commit "perf: cache"; expect v0.2.0 "perf avec un feat : mineure reste"
git tag v0.2.0
commit "perf: cache"; expect v0.2.1 "perf → correctif"
commit "chore!: drop node 18"; expect v1.0.0 "chore! → majeure, même en 0.x"
notes_has "**Changement cassant** : drop node 18" "notes : changement cassant signalé"
git tag v1.0.0
commit "refactor: x"$'\n\n'"BREAKING CHANGE: api"; expect v2.0.0 "BREAKING CHANGE: → majeure"
git tag other-1; expect v2.0.0 "un tag hors v* est ignoré"
exit "$ko"
