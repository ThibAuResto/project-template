#!/usr/bin/env bash
# Tests de tools/ci/check-acceptance.sh sur un dépôt jetable.
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-acceptance.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main
git config user.name test; git config user.email test@example.invalid; git config commit.gpgsign false
git config core.hooksPath /dev/null
t=apps/a/tests/acceptance
mkdir -p "$t" apps/a/src apps/a/nonacceptance acceptance
for f in "$t/login.test.ts" "$t/été.test.ts" acceptance/root.test.ts apps/a/src/a.ts apps/a/nonacceptance/x.ts; do
  printf 'ligne 1\nligne 2\nligne 3\n' > "$f"
done
git add -A; git commit -qm "chore: init"
ko=0
expect() {   # code attendu, fichier à nommer (ou vide), nom du cas, base (main par défaut) ; remet ensuite la branche à neuf
  local out rc=0
  out="$(bash "$check" "${4:-main}" 2>&1)" || rc=$?
  if [ "$rc" = "$1" ] && { [ -z "$2" ] || grep -qF -- "$2" <<<"$out"; }; then echo "ok   $3"
  else echo "FAIL $3 (code $rc, attendu $1 ; fichier attendu « $2 »)"; sed 's/^/     /' <<<"$out"; ko=1; fi
  fresh
}
fresh() { git add -A "$tmp"; git commit -q --allow-empty -m "chore: fin du cas"; git switch -q -C work main; }
save() { git add -A; git commit -qm "test: x"; }
fresh

expect 0 "" "aucun changement"
echo x >> "$t/login.test.ts"; save; expect 1 "$t/login.test.ts" "test modifié"
git rm -q "$t/login.test.ts"; save; expect 1 "$t/login.test.ts" "test supprimé"
git mv "$t/login.test.ts" "$t/signin.test.ts"; save; expect 1 "$t/login.test.ts" "test renommé"
git mv "$t/login.test.ts" apps/a/src/login.test.ts; save; expect 1 "$t/login.test.ts" "test sorti du dossier acceptance/"
echo x >> "$t/été.test.ts"; save; expect 1 "$t/été.test.ts" "nom accentué, écrit tel quel"
echo x >> acceptance/root.test.ts; save; expect 1 acceptance/root.test.ts "dossier acceptance/ à la racine"
echo x >> "$t/login.test.ts"; expect 1 "$t/login.test.ts" "modification non commitée"
rm "$t/login.test.ts"; expect 1 "$t/login.test.ts" "suppression non commitée"
echo x >> "$t/login.test.ts"; save; git show "main:$t/login.test.ts" > "$t/login.test.ts"
expect 1 "$t/login.test.ts" "modification commitée, défaite sans commit"
ln -sf été.test.ts "$t/login.test.ts"; save; expect 1 "$t/login.test.ts" "test remplacé par un lien"
echo n > "$t/new.test.ts"; save; expect 0 "" "nouveau test"
echo n > "$t/new.test.ts"; save; echo x >> "$t/new.test.ts"; save; expect 0 "" "test créé puis modifié dans la branche"
cp "$t/login.test.ts" "$t/copy.test.ts"; save; expect 0 "" "copie d'un test"
echo x >> apps/a/src/a.ts; echo x >> apps/a/nonacceptance/x.ts; save; expect 0 "" "fichiers hors d'un dossier acceptance/"
echo x >> "$t/login.test.ts"; cd apps/a/src; expect 1 "$t/login.test.ts" "lancé depuis un sous-dossier"; cd "$tmp"
# main avance après le départ de la branche : son changement n'est pas celui de la branche
git switch -q main; echo x >> "$t/login.test.ts"; save; git switch -q work; expect 0 "" "test modifié sur main, pas sur la branche"
expect 2 inconnue "base introuvable : erreur, pas un feu vert" inconnue
rc=0; bash "$check" > /dev/null 2>&1 || rc=$?
if [ "$rc" = 2 ]; then echo "ok   sans base : erreur"; else echo "FAIL sans base (code $rc, attendu 2)"; ko=1; fi
exit "$ko"
