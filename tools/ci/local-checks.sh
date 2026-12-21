#!/usr/bin/env bash
# Vérifications locales, identiques à la CI (.github/workflows/)
#
# Usage : tools/ci/local-checks.sh ["titre de PR prévu"]
#   1. commitlint sur les commits de la branche (origin/main..HEAD) et sur le titre prévu
#      (même config que la CI : tools/commitlint/) ;
#   2. shellcheck sur tous les scripts suivis (version du Dockerfile, comme la CI), puis les
#      tests du calcul de version de Promote (tools/ci/test-next-version.sh), du contrôle des tests
#      d'acceptation (tools/ci/test-check-acceptance.sh), des hooks Claude Code
#      (tools/claude/hooks/test.sh) et des hooks git (.githooks/test.sh) ;
#   3. si docs/deliverables/, packages/design/ ou ce script changent : régénération de tous les
#      supports, comme le job « Supports » (un deck weekly-* seulement si son dossier change), et da.css à jour ;
#   4. code : chaque script de tools/ci/checks.d/*.sh, dans l'ordre (un par langage, ajouté par
#      le skill add-language ; mêmes commandes que son workflow ci-<langage>.yml) ;
#   5. si .github/ change : validation des workflows (action-validator, actionlint, zizmor hors ligne) ;
#   6. Trivy (dépendances, Dockerfile, secrets ; la CI laisse les secrets à gitleaks).
#   Outils shellcheck, actionlint et Trivy : en session cloud, binaire officiel de la version épinglée,
#   téléchargé et vérifié (base de Trivy : ~2 Go au premier lancement) ; ailleurs hors dev container, étape sautée.
#   Secrets : gitleaks ne tourne qu'en CI ; ce script cherche seulement un .env suivi.
#   Lockfiles : aucun lockfile npm, yarn ou pnpm suivi ou nouveau (bun seulement).
#   Présentations : aucun .pptx ni slides.pdf suivi ou nouveau (un deck se livre en HTML ; le PDF d'un document reste permis).
#   Tests d'acceptation : aucun modifié, supprimé ni renommé depuis origin/main.
#   Supports : ces dossiers doivent être commités avant ; les sorties régénérées sont ensuite remises
#   comme au dernier commit (pour livrer un support, génère-le avec son script et commite-le).
# S'arrête à la première vérification en échec, avec son nom.
set -euo pipefail
shopt -s nullglob   # un glob sans fichier (checks.d/, docs/deliverables/) ne donne rien

case "${1:-}" in -*) printf 'Option inconnue : %s (seul argument : le titre de la PR)\n' "$1" >&2; exit 2 ;; esac
[ $# -le 1 ] || { printf 'Un seul titre attendu, entre guillemets : %s\n' "$*" >&2; exit 2; }
title="${1:-}"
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

names() { git -c core.quotePath=false "$@"; }   # un chemin accentué tel quel, sans guillemets : les motifs le reconnaissent
changed="$(names diff --name-only "$base"...HEAD; names diff --name-only HEAD; names ls-files --others --exclude-standard)"
touches() { grep -qE "$1" <<<"$changed"; }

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

# --- 2. shellcheck (version du Dockerfile, installée dans le dev container) ----------
# En session cloud (sans dev container), shellcheck, actionlint et Trivy : binaire officiel à la version
# et à la somme du Dockerfile, comme la CI (tools/ci/install-tool.sh).
# Conseil quand un outil manque ou diffère : en session cloud, pas de dev container (le proxy en bloque
# le build, docs/adr/0002-devcontainer.md) ; l'outil y est téléchargé, c'est donc ce téléchargement qui a échoué.
if [ "${CLAUDE_CODE_REMOTE:-}" = true ]; then
  devc="session cloud, sans dev container"; nodl="téléchargement impossible : réseau ou proxy ?"
else
  devc="ouvre ou reconstruis le dev container"; nodl="$devc"
fi
fetch_tool() {   # session cloud seulement : rien installé dans WSL (method.md)
  [ "${CLAUDE_CODE_REMOTE:-}" = true ] && tools/ci/install-tool.sh "$1"
}
step "shellcheck"
if sc=$(command -v shellcheck || fetch_tool shellcheck); then
  git ls-files -z '*.sh' '.githooks/*' | xargs -0 --no-run-if-empty "$sc" || fail "shellcheck"
else
  echo "AVERTISSEMENT : shellcheck introuvable ($nodl) ; la CI vérifiera."
fi
echo "ok"

step "Calcul de version de Promote"
bash tools/ci/test-next-version.sh >/dev/null || fail "Calcul de version de Promote (tools/ci/test-next-version.sh)"

step "Contrôle des tests d'acceptation"
bash tools/ci/test-check-acceptance.sh || fail "Contrôle des tests d'acceptation (tools/ci/test-check-acceptance.sh)"

# --- 2 bis. tests des hooks Claude Code (même étape que le job « Outillage ») --------
step "Hooks Claude Code"
bash tools/claude/hooks/test.sh || fail "Hooks Claude Code"

step "Hooks git"
bash .githooks/test.sh || fail "Hooks git"

# --- 3. Supports (job « Supports ») : tous ou aucun -------------------------------------
if touches '^(docs/deliverables|packages/design)/|^tools/ci/local-checks\.sh$'; then
  supports="docs/deliverables packages/design/kits/document/example"
  # shellcheck disable=SC2086 # deux chemins sans espace
  [ -z "$(git status --porcelain -- $supports)" ] \
    || fail "Supports : commite d'abord $supports (leurs sorties sont régénérées puis remises comme au dernier commit)"
  # Les PDF et HTML générés changent d'octets à chaque génération ; da.css, hors de ces chemins,
  # reste modifié s'il n'était pas à jour (il faut alors le commiter).
  # shellcheck disable=SC2064,SC2086
  trap "git diff --name-only -z -- $supports | xargs -0r git checkout -q --" EXIT
  step "Supports : documents"
  for d in packages/design/kits/document/example docs/deliverables/*/; do
    d="${d%/}"
    if [ ! -f "$d/slides.md" ] && [ -f "$d/index.html" ]; then
      packages/design/kits/document/build-pdf.sh "$d/index.html" --png || fail "Supports : $d"
    fi
  done
  step "Supports : da.css à jour"
  git diff --exit-code --quiet -- packages/design/kits/document/da.css \
    || fail "packages/design/kits/document/da.css n'était pas à jour : la version régénérée est laissée dans le dossier, commite-la"
  echo "ok"
  step "Supports : présentations"
  for f in docs/deliverables/*/slides.md; do
    d="$(dirname "$f")"
    # un deck weekly-* est une photo de la semaine : vérifié seulement si son dossier change (comme la CI)
    case "$d" in docs/deliverables/weekly-*) grep -qF "$d/" <<<"$changed" || continue ;; esac
    packages/design/kits/slides/build-slides.sh "$f" --png --pdf || fail "Supports : $f"
  done
else
  step "Supports"
  echo "docs/deliverables/ et packages/design/ inchangés : sautés (la CI les régénère)"
fi

# --- 4. Code (un script par langage dans tools/ci/checks.d/, comme ci-<langage>.yml) ---
# Un outil qui manque hors du dev container : le script saute son étape avec un avertissement,
# la CI la fera.
step "Code : versions des outils (épinglées dans le Dockerfile)"
check_version() {   # nom, version épinglée, version locale
  if [ "$2" != "$3" ]; then
    echo "AVERTISSEMENT : $1 $3 ici, $2 en CI : le résultat peut différer ($devc)."
  else
    echo "$1 $3 : ok"
  fi
}
pv() { tools/ci/pinned-version.sh "$1"; }
check_version bun "$(pv bun)" "$(bun --version)"
command -v uv >/dev/null 2>&1 && check_version uv "$(pv uv)" "$(uv --version | cut -d' ' -f2)"
command -v shellcheck >/dev/null 2>&1 && check_version shellcheck "$(pv shellcheck)" "$(shellcheck --version | sed -n 's/^version: //p')"
command -v actionlint >/dev/null 2>&1 && check_version actionlint "$(pv actionlint)" "$(actionlint --version | head -1)"
command -v trivy >/dev/null 2>&1 && check_version trivy "$(pv trivy)" "$(trivy --version | sed -n 's/^Version: //p')"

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
  if al=$(command -v actionlint || fetch_tool actionlint); then
    "$al" || fail "actionlint"
  else
    echo "AVERTISSEMENT : actionlint introuvable ($nodl) ; la CI vérifiera."
  fi
  # hors ligne : les audits qui interrogent GitHub (tags des actions, avis connus) tournent en CI
  uvx "zizmor@$(sed -nE 's/^ +ZIZMOR_VERSION: ([0-9.]+).*/\1/p' .github/workflows/ci.yml)" --offline .github/workflows || fail "zizmor"
  echo "ok"
fi

# --- 6. Trivy (job « Vulnérabilités et configuration » de security.yml) ----------------
step "Trivy"
if tv=$(command -v trivy || fetch_tool trivy); then
  # Comme la CI : seulement les fichiers suivis ou à suivre (pas .env, node_modules, .venv, data…),
  # copiés à part, modifications non commitées comprises.
  scan="$(mktemp -d)"
  git ls-files -z --cached --others --exclude-standard | while IFS= read -r -d '' f; do
    [ -e "$f" ] && printf '%s\0' "$f"
  done | tar --null -T - -cf - | tar -xf - -C "$scan"
  # --exit-code 2 pour un constat ; 1 = Trivy n'a pas pu tourner (base non téléchargée : réseau ?)
  rc=0
  "$tv" fs --scanners vuln,misconfig,secret --severity HIGH,CRITICAL --exit-code 2 --quiet "$scan" || rc=$?
  rm -rf "$scan"
  case "$rc" in
    0) ;;
    2) fail "Trivy" ;;
    *) echo "AVERTISSEMENT : Trivy n'a pas pu tourner (réseau ?) ; la CI vérifiera." ;;
  esac
else
  echo "AVERTISSEMENT : trivy introuvable ($nodl) ; la CI vérifiera."
fi

# --- Secrets (gitleaks tourne en CI) --------------------------------------------------
step "Secrets"
if grep -qv '\.env\.example$' < <(names ls-files | grep -E '(^|/)\.env($|\.)'); then
  fail "un fichier .env est suivi par git"
fi
echo "aucun .env suivi (gitleaks vérifiera l'historique en CI)"

step "Lockfiles"
if names ls-files --cached --others --exclude-standard | grep -E '(^|/)(package-lock\.json|npm-shrinkwrap\.json|yarn\.lock|pnpm-lock\.yaml)$'; then
  fail "lockfile npm, yarn ou pnpm dans le dépôt : ce projet utilise bun (supprime-le, puis bun install)"
fi
echo "aucun lockfile étranger à bun"

step "Présentations"
# chemins filtrés par git, pas par grep : git ls-files met un nom accentué entre guillemets et le code
decks="$(git ls-files --cached --others --exclude-standard -- ':(icase)*.pptx' ':(icase,glob)**/slides.pdf')"
[ -z "$decks" ] || fail "pptx ou PDF de présentation dans le dépôt : une présentation se livre en HTML (retire-le, skill presentation)"$'\n'"$decks"
echo "aucun pptx ni PDF de présentation"

# --- Tests d'acceptation (job « Tests d'acceptation ») -----------------------------------
# À garder en dernier : l'utilisateur peut accepter ce rouge, il ne doit pas cacher les autres vérifications.
step "Tests d'acceptation"
rc=0; bash tools/ci/check-acceptance.sh "$base" || rc=$?
case "$rc" in
  0) ;;
  1) fail "Tests d'acceptation (toutes les autres vérifications passent)" ;;
  *) fail "contrôle des tests d'acceptation impossible : rien n'a été comparé" ;;
esac

printf '\nToutes les vérifications locales passent.\n'
