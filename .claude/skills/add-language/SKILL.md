---
name: add-language
description: Ajoute un langage ou une app avec son outillage (CI, vérification locale, Dependabot, dev container). À utiliser quand l'ADR de la stack est mergé.
---

# add-language

**But** : un squelette par langage, sans fonctionnalité encore (une app qui démarre, un test qui passe) et tout l'outillage du modèle autour. **Preuve** : `tools/ci/local-checks.sh` vert et les nouveaux jobs verts sur la PR ; l'app démarre (ou la lib s'importe) et son test passe, dans le dev container reconstruit ; après le build, `git status` ne montre aucune sortie de build ; l'utilisateur sait que la vérification obligatoire s'ajoute après le merge.

Pars d'un ADR accepté et mergé, qui nomme le langage, l'outil de build, le linter et le gestionnaire de paquets (« Cycle d'un ADR » de `docs/05-team.md` ; mergé encore `Proposed` : une petite PR qui ne change que son statut). Pas d'ADR : `/grilling` puis `/adr` d'abord.

Un langage a :
- son squelette dans `apps/<nom>/` ou `packages/<nom>/` : manifeste, point d'entrée, un test, linter et typage stricts. Les tests d'acceptation vivent dans un dossier `acceptance/` (par exemple `apps/<nom>/tests/acceptance/`), que la commande de tests lance : un hook en refuse la modification à Claude une fois commités (`/task-start`). En JS, le gestionnaire reste bun (`bun.lock` seul lockfile). Les sorties de build vont de préférence dans un `.gitignore` local de l'app, que les mises à jour du modèle ne touchent pas ;
- sa CI, `.github/workflows/ci-<langage>.yml`, avec un job `<Nom> (<langage>)` (lint, typage, tests, build), selon `.claude/rules/workflows.md`, et des versions d'outils lues dans le dépôt ;
- son audit de dépendances, s'il existe un outil standard (`bun audit`, `uv audit`, `govulncheck`…) : un job `Dépendances <langage> (<outil>)` dans ce même `ci-<langage>.yml`, pas dans `security.yml` (le modèle le met à jour ; DECISIONS Q27). Il tourne aussi chaque semaine sans PR (`schedule` hebdomadaire et `workflow_dispatch`), et les autres jobs portent `if: github.event_name != 'schedule'` ;
- sa vérification locale, `tools/ci/checks.d/<langage>.sh` (exécutable, `set -euo pipefail`), qui lance les mêmes commandes que le job `<Nom> (<langage>)`, sans l'audit qui reste en CI ; `local-checks.sh` la lance seule, et en session cloud le hook Stop aussi, 3 minutes au plus en tout : ce qui est plus lent reste à la CI ;
- son entrée hebdomadaire dans `.github/dependabot.yml`, avec le `cooldown` de 7 jours des autres ;
- son outil dans `.devcontainer/Dockerfile` selon `.claude/rules/dockerfile.md`, et un service dans `compose.yaml` s'il en faut un (base de données) ;
- ses outils pour l'agent : une CLI utile de la stack (générateur, migrations, inspection) est documentée dans « Commandes » de `CLAUDE.md` ou un skill ; un serveur MCP n'entre dans `.mcp.json` que si aucune CLI ne suffit, avec sa raison dans l'ADR (« Buts » de `method.md`). Pour une base de données, pas de MCP mais le client CLI du moteur (`psql`, `sqlite3`…) dans le dev container, sur `$DATABASE_URL` (`.env`), base de dev seulement, jamais la production ;
- dans `CLAUDE.md`, « Commandes » (install, tout vérifier, par morceau, lancer en dev, que `/verify` suit depuis un clone neuf) et « Statut » (la stack).

Le job `<Nom> (<langage>)` entre au ruleset `protect-main` de GitHub, jamais dans `tools/template/protect-main.json`, avec `tools/template/require-check.sh <owner>/<repo> "<Nom> (<langage>)"`, seulement après le merge, une fois le job passé sur `main` (ADR 0002) : avant, il bloquerait les autres PR ouvertes. Si le script s'arrête (droits, proxy en session cloud), reprends mot pour mot l'étape manuelle qu'il affiche. Le job d'audit n'y entre pas : une faille publiée bloquerait toutes les PR.

Ces fichiers appartiennent ensuite au projet ; les mises à jour du modèle montreront un conflit sur ceux qu'il suit aussi (`Dockerfile`, `dependabot.yml`, `.gitignore` racine s'il a changé) : c'est attendu, on garde les deux.
