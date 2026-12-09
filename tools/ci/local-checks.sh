#!/usr/bin/env bash
# Vérifications locales, identiques à la CI (.github/workflows/)
#
# Usage : tools/ci/local-checks.sh [--all] ["titre de PR prévu"]
#   1. commitlint sur les commits de la branche (origin/main..HEAD) et sur le titre prévu
#      (même config que la CI : tools/commitlint/) ;
#   2. shellcheck sur tous les scripts suivis (version épinglée dans ci.yml ; sans dev container, binaire officiel téléchargé et vérifié, sinon sautée), la
#      concordance des versions entre le Dockerfile et les workflows (tools/ci/check-versions.sh), puis les
#      tests du calcul de version de Promote (tools/ci/test-next-version.sh), des hooks Claude Code
#      (tools/claude/hooks/test.sh) et des hooks git (.githooks/test.sh) ;
#   3. régénération des supports, comme le job « Supports », et da.css à jour :
#      seulement les documents et présentations dont le dossier change sur la branche ;
#      tous (cas de test compris) si le kit, la DA (packages/design/current.css, directions/)
#      ou ce script changent, ou avec --all.
#      La CI, elle, régénère toujours tout ;
#      sauf un deck docs/deliverables/weekly-*, ici comme en CI : vérifié seulement si son dossier
#      change, même quand le kit ou la DA change ; --all le régénère quand même ;
#   4. code : chaque script de tools/ci/checks.d/*.sh, dans l'ordre (un par langage, ajouté par
#      le skill add-language ; mêmes commandes que son workflow ci-<langage>.yml) ;
#   5. si .github/ change : validation des workflows (action-validator, actionlint, zizmor hors ligne) ;
#   6. Trivy (dépendances, Dockerfile, secrets ; la CI laisse les secrets à gitleaks), sauté sans le dev container.
#   Secrets : gitleaks ne tourne qu'en CI ; ce script cherche seulement un .env suivi.
#   Lockfiles : aucun lockfile npm, yarn ou pnpm suivi ou nouveau (bun seulement).
#   Les supports générés pendant la vérification sont remis dans leur état d'avant :
#   pour livrer un support modifié, génère-le d'abord avec son script et commite-le.
# S'arrête à la première vérification en échec, avec son nom.
set -euo pipefail

all=0
explicit_all=0
title=""
for arg in "$@"; do
  case "$arg" in
    --all) all=1; explicit_all=1 ;;
    -*) printf 'Option inconnue : %s\n' "$arg" >&2; exit 2 ;;
    *) [ -z "$title" ] || { printf 'Un seul titre attendu, entre guillemets : %s\n' "$*" >&2; exit 2; }
       title="$arg" ;;
  esac
done
cd "$(git rev-parse --show-toplevel)"
base="origin/main"

step() { printf '\n== %s\n' "$1"; }
fail() { printf '\nÉCHEC : %s\n' "$1" >&2; exit 1; }

# Dans le dev container, git n'a pas toujours d'identifiants : un fetch fait dans WSL (même
# dossier) suffit alors, on garde l'origin/main déjà là en le disant.
if ! git fetch -q origin main 2>/dev/null; then
  git rev-parse -q --verify origin/main >/dev/null || fail "git fetch origin main (réseau ? accès au dépôt ?)"
  echo "AVERTISSEMENT : git fetch impossible ici ; origin/main local utilisé ($(git log -1 --format=%cr origin/main))."
fi

changed="$(git diff --name-only "$base"...HEAD; git diff --name-only HEAD; git ls-files --others --exclude-standard)"
touches() { grep -qE "$1" <<<"$changed"; }
# Dossier changé sur la branche (commits, modifs, fichiers nouveaux), comparé par pathspec, pas par regex.
dir_changed() {
  ! git diff --quiet "$base"...HEAD -- "$1" || ! git diff --quiet HEAD -- "$1" \
    || [ -n "$(git ls-files --others --exclude-standard -- "$1")" ]
}

# --- 1. Commits conventionnels et titre de PR ------------------------------------
step "Commits conventionnels ($base..HEAD)"
bun install --cwd tools/commitlint --frozen-lockfile >/dev/null 2>&1 || fail "installation de commitlint (tools/commitlint)"
commitlint() { tools/commitlint/node_modules/.bin/commitlint --config tools/commitlint/commitlint.config.mjs "$@"; }
if [ -n "$(git rev-list "$base"..HEAD)" ]; then
  commitlint --from "$base" --to HEAD || fail "Commits conventionnels"
else
  echo "aucun commit sur la branche"
fi
if [ -n "$title" ]; then
  step "Titre de la PR : $title"
  printf '%s\n' "$title" | commitlint || fail "Titre de la PR"
fi

# --- 2. shellcheck (version épinglée dans ci.yml, installée dans le dev container) ----------
# Sans lui (session cloud), le binaire officiel de la même version, vérifié par la somme du Dockerfile, mis en cache.
fetch_shellcheck() {
  local v dir arch sum
  v=$(sed -nE 's/^ +SHELLCHECK_VERSION: ([0-9.]+).*/\1/p' .github/workflows/ci.yml)
  dir="${XDG_CACHE_HOME:-$HOME/.cache}/project-template/shellcheck-$v"
  [ -x "$dir/shellcheck" ] && { echo "$dir/shellcheck"; return; }
  case "$(uname -sm)" in "Linux x86_64") arch=x86_64 ;; "Linux aarch64") arch=aarch64 ;; *) return 1 ;; esac
  sum=$(sed -nE "s/.* arch=$arch sum=([0-9a-f]{64}).*/\1/p" .devcontainer/Dockerfile)
  [ -n "$v" ] && [ -n "$sum" ] || return 1
  mkdir -p "$dir"
  if ! { curl -fsSL -o "$dir/sc.tar.xz" "https://github.com/koalaman/shellcheck/releases/download/v$v/shellcheck-v$v.linux.$arch.tar.xz" \
    && echo "$sum  $dir/sc.tar.xz" | sha256sum -c - >/dev/null \
    && tar -xJf "$dir/sc.tar.xz" -C "$dir" --strip-components=1 "shellcheck-v$v/shellcheck"; }; then
    rm -rf "$dir"; return 1
  fi
  rm -f "$dir/sc.tar.xz"
  echo "$dir/shellcheck"
}
step "shellcheck"
if sc=$(command -v shellcheck || fetch_shellcheck 2>/dev/null); then
  git ls-files -z '*.sh' '.githooks/*' | xargs -0 --no-run-if-empty "$sc" || fail "shellcheck"
else
  echo "AVERTISSEMENT : shellcheck introuvable et non téléchargeable (ouvre le dev container) ; la CI vérifiera."
fi
echo "ok"

step "Versions des outils (Dockerfile et workflows)"
bash tools/ci/check-versions.sh || fail "Versions des outils"
bash tools/ci/test.sh >/dev/null || fail "Versions des outils : tests de check-versions.sh"

step "Calcul de version de Promote"
bash tools/ci/test-next-version.sh >/dev/null || fail "Calcul de version de Promote (tools/ci/test-next-version.sh)"

# --- 2 bis. tests des hooks Claude Code (même étape que le job « Outillage ») --------
step "Hooks Claude Code"
bash tools/claude/hooks/test.sh || fail "Hooks Claude Code"

step "Hooks git"
bash .githooks/test.sh || fail "Hooks git"

# --- 3. Supports (comme le job « Supports », limité à ce qui change) ----------------
# Un changement du kit, de la DA ou de ce script peut toucher tous les supports :
# on régénère alors tout. Sinon, seulement les dossiers de docs/deliverables/ modifiés.
if touches '^(packages/design/(kits/|current\.css|directions/)|tools/ci/local-checks\.sh)'; then all=1; fi
wanted() { [ "$all" = 1 ] || touches "^$1/"; }
built=0
# Les PDF et HTML générés changent d'octets à chaque génération (dates, identifiants) :
# ce qui était propre avant la vérification est remis tel quel après, sauf da.css
# quand il n'était pas à jour (il faut alors le commiter).
dirty_before="$(git ls-files -m)"
keep_da=0
restore_outputs() {
  local now f
  now="$(git ls-files -m)"   # liste d'abord : deux git en même temps se disputent index.lock
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if [ "$keep_da" = 1 ] && [ "$f" = packages/design/kits/document/da.css ]; then continue; fi
    grep -qxF "$f" <<<"$dirty_before" || git checkout -q -- "$f"
  done <<< "$now"
}
trap restore_outputs EXIT

step "Supports : documents"
shopt -s nullglob
for d in packages/design/kits/document/example docs/deliverables/*/; do
  d="${d%/}"
  if [ ! -f "$d/slides.md" ] && [ -f "$d/index.html" ] && wanted "$d"; then
    packages/design/kits/document/build-pdf.sh "$d/index.html" --png || fail "Supports : $d"
    built=$((built + 1))
  fi
done
step "Supports : da.css à jour"
if ! git diff --exit-code --quiet -- packages/design/kits/document/da.css; then
  keep_da=1
  fail "packages/design/kits/document/da.css n'était pas à jour : la version régénérée est laissée dans le dossier, commite-la"
fi
echo "ok"
step "Supports : présentations"
for f in docs/deliverables/*/slides.md; do
  d="$(dirname "$f")"
  case "$d" in
    docs/deliverables/weekly-*) [ "$explicit_all" = 1 ] || dir_changed "$d" || continue ;;
    *) wanted "$d" || continue ;;
  esac
  packages/design/kits/slides/build-slides.sh "$f" --png --pdf || fail "Supports : $f"
  built=$((built + 1))
done
[ "$built" -gt 0 ] || echo "aucun support modifié sur la branche (--all pour tout régénérer)"

# --- 4. Code (un script par langage dans tools/ci/checks.d/, comme ci-<langage>.yml) ---
# Un outil qui manque hors du dev container : le script saute son étape avec un avertissement,
# la CI la fera.
step "Code : versions des outils (épinglées dans les workflows)"
pinned() { sed -nE "s/^ +$1: ([0-9.]+).*/\1/p" .github/workflows/*.yml | head -1; }
check_version() {   # nom, version épinglée, version locale
  if [ "$2" != "$3" ]; then
    echo "AVERTISSEMENT : $1 $3 ici, $2 en CI : le résultat peut différer (le dev container a les bonnes versions)."
  else
    echo "$1 $3 : ok"
  fi
}
check_version bun "$(tools/ci/pinned-version.sh bun)" "$(bun --version)"   # bun et uv : Dockerfile, comme la CI
command -v uv >/dev/null 2>&1 && check_version uv "$(tools/ci/pinned-version.sh uv)" "$(uv --version | cut -d' ' -f2)"
command -v shellcheck >/dev/null 2>&1 && check_version shellcheck "$(pinned SHELLCHECK_VERSION)" "$(shellcheck --version | sed -n 's/^version: //p')"
command -v actionlint >/dev/null 2>&1 && check_version actionlint "$(pinned ACTIONLINT_VERSION)" "$(actionlint --version | head -1)"
command -v trivy >/dev/null 2>&1 && check_version trivy "$(pinned TRIVY_VERSION)" "$(trivy --version | sed -n 's/^Version: //p')"

for check in tools/ci/checks.d/*.sh; do
  step "Code : $(basename "$check" .sh)"
  bash "$check" || fail "Code : $check"
done

# --- 5. Workflows ---------------------------------------------------------------------
if touches '^\.github/'; then
  step "Workflows"
  for f in .github/workflows/*.yml; do
    bunx @action-validator/cli@0.6.0 "$f" || fail "Workflow invalide : $f"
  done
  if command -v actionlint >/dev/null 2>&1; then
    actionlint || fail "actionlint"
  else
    echo "AVERTISSEMENT : actionlint introuvable (ouvre le dev container) ; la CI vérifiera."
  fi
  # hors ligne : les audits qui interrogent GitHub (tags des actions, avis connus) tournent en CI
  uvx "zizmor@$(pinned ZIZMOR_VERSION)" --offline .github/workflows || fail "zizmor"
  echo "ok"
fi

# --- 6. Trivy (job « Vulnérabilités et configuration » de security.yml) ----------------
step "Trivy"
if command -v trivy >/dev/null 2>&1; then
  # Comme la CI : seulement les fichiers suivis ou à suivre (pas .env, node_modules, .venv, data…),
  # copiés à part, modifications non commitées comprises.
  scan="$(mktemp -d)"
  git ls-files -z --cached --others --exclude-standard | while IFS= read -r -d '' f; do
    [ -e "$f" ] && printf '%s\0' "$f"
  done | tar --null -T - -cf - | tar -xf - -C "$scan"
  # --exit-code 2 pour un constat ; 1 = Trivy n'a pas pu tourner (base non téléchargée : réseau ?)
  rc=0
  trivy fs --scanners vuln,misconfig,secret --severity HIGH,CRITICAL --exit-code 2 --quiet "$scan" || rc=$?
  rm -rf "$scan"
  case "$rc" in
    0) ;;
    2) fail "Trivy" ;;
    *) echo "AVERTISSEMENT : Trivy n'a pas pu tourner (réseau ?) ; la CI vérifiera." ;;
  esac
else
  echo "AVERTISSEMENT : trivy introuvable (ouvre le dev container) ; la CI vérifiera."
fi

# --- Secrets (gitleaks tourne en CI) --------------------------------------------------
step "Secrets"
if grep -qv '\.env\.example$' < <(git ls-files | grep -E '(^|/)\.env($|\.)'); then
  fail "un fichier .env est suivi par git"
fi
echo "aucun .env suivi (gitleaks vérifiera l'historique en CI)"

step "Lockfiles"
if git ls-files --cached --others --exclude-standard | grep -E '(^|/)(package-lock\.json|npm-shrinkwrap\.json|yarn\.lock|pnpm-lock\.yaml)$'; then
  fail "lockfile npm, yarn ou pnpm dans le dépôt : ce projet utilise bun (supprime-le, puis bun install)"
fi
echo "aucun lockfile étranger à bun"

printf '\nToutes les vérifications locales passent.\n'
