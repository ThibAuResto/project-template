#!/usr/bin/env bash
# Tests des hooks git (.githooks/) dans un dépôt jetable. Lancés par tools/ci/local-checks.sh et le job
# « Supports » de ci.yml. Il faut commitlint installé : bun install --cwd tools/commitlint.
set -uo pipefail
root="$(git rev-parse --show-toplevel)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
git init -q
git config user.name test && git config user.email test@example.invalid
git config commit.gpgsign false
git config core.hooksPath "$root/.githooks"
mkdir tools && ln -s "$root/tools/commitlint" tools/commitlint && ln -s "$root/tools/secrets" tools/secrets
key="AKIA""IOSFODNN7EXAMPLE"   # coupée pour que les gardes ne la voient pas ici
tail40="aaaaaaaaaabbbbbbbbbbccccccccccdddddddddd"
oai="sk""-$tail40"; oaiproj="sk""-proj-$tail40"; ant="sk""-ant-${tail40:0:30}"
live="sk""_live_$tail40"
slug="task""-aaaaaaaaaa-bbbbbbbbbb-cccccccccc-dddddddddd"

failed=0
check() {   # nom, code attendu (0 accepté, 1 refusé), fichier, contenu, message
  printf '%s\n' "$4" > "$3"
  git add -f "$3"
  git commit -q -m "$5" >/dev/null 2>&1
  local got=$?; [ "$got" = 0 ] || got=1
  if [ "$got" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1 (attendu $2, obtenu $got)"; failed=1; fi
  git reset -q --hard 2>/dev/null; git clean -qfd -e tools
}

check "commit conventionnel accepté"   0 a.txt "un" "chore: add a file"
check "message non conventionnel"      1 b.txt "deux" "added a file"
check "titre Dependabot de plus de 100 caractères" 0 f.txt "six" \
  "chore(deps-dev): bump @typescript-eslint/eslint-plugin from 8.15.0 to 8.16.0 in /apps/web in the npm-minor-patch group"
check "titre de plus de 150 caractères" 1 g.txt "sept" "chore: $(printf 'a%.0s' {1..144})"
check "clé AWS dans le contenu"        1 c.txt "KEY=$key" "chore: add config"
check "mention AKIA sans clé"          0 d.txt "keys start with AKIA…" "docs: explain keys"
check "fichier .env indexé"            1 .env "X=1" "chore: add env"
check ".env.example accepté"           0 .env.example "X=" "chore: add env example"
mkdir dé && check ".env sous un chemin accentué" 1 dé/.env "X=1" "chore: add env"
check "clé sk- dans le contenu"        1 h.txt "KEY=$oai" "chore: add config"
check "clé sk-proj- dans le contenu"   1 i.txt "KEY=$oaiproj" "chore: add config"
check "clé sk-ant- dans le contenu"    1 j.txt "KEY=$ant" "chore: add config"
check "clé sk_live_ dans le contenu"     1 l.txt "KEY=$live" "chore: add config"
check "slug snake_case avec risk_live_" 0 m.txt "x=ri$live" "docs: add slug"
check "slug kebab-case dans le contenu" 0 k.txt "branch $slug" "docs: add slug"
check "slug kebab-case en nom de fichier" 0 "$slug.txt" "un" "docs: add slug file"
git config color.ui always
check "clé AWS avec color.ui=always"   1 e.txt "KEY=$key" "chore: add config"

exit "$failed"
