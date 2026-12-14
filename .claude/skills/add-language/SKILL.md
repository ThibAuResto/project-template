---
name: add-language
description: Ajoute un langage ou une app au projet (TypeScript, Go, Python… dans apps/ ou packages/) avec tout ce que le modèle attend autour — job de CI, vérification locale, Dependabot, dev container, commandes de CLAUDE.md, vérification obligatoire. À utiliser quand l'ADR de la stack est accepté et sa PR mergée, et qu'on crée le squelette d'une app, ou qu'un nouveau langage arrive.
---

# add-language

**But** : un squelette par langage, sans fonctionnalité encore (une app qui démarre, un test qui passe) et tout l'outillage du modèle autour. Le modèle ne livre aucun langage : chacun arrive ainsi, une fois la stack décidée.

## Avant
- Un ADR accepté nomme le langage, l'outil de build, le linter et le gestionnaire de paquets, et sa PR est mergée : le squelette vient dans une autre issue. ADR encore `Proposed` : l'auteur le passe en `Accepted` avant le merge (déjà mergé ainsi : une petite PR qui ne change que son statut). Pas d'ADR : `/grilling` puis `/adr` d'abord.
- La doc des outils (versions, options) vient de `find-docs` ou de la doc officielle, jamais de mémoire.

## Ce qu'un langage doit avoir
- **Le squelette** dans `apps/<nom>/` ou `packages/<nom>/` : manifeste, point d'entrée, un test, linter et typage stricts. En JS, le gestionnaire reste **bun** (`bun.lock` seul lockfile). Les sorties de build vont de préférence dans un `.gitignore` local de l'app, que les mises à jour du modèle ne touchent pas.
- **Sa CI** : `.github/workflows/ci-<langage>.yml`, un job `<Nom> (<langage>)` (lint, typage, tests, build), selon `.claude/rules/workflows.md`, avec des versions d'outils lues dans le dépôt.
- **Son audit de dépendances**, s'il existe un outil standard (`bun audit`, `uv audit`, `govulncheck`…) : un job `Dépendances <langage> (<outil>)` dans ce même `ci-<langage>.yml`, pas dans `security.yml` (le modèle le met à jour ; DECISIONS Q27). Il tourne aussi chaque semaine sans PR (`schedule` hebdomadaire et `workflow_dispatch`) ; les autres jobs portent `if: github.event_name != 'schedule'`.
- **Sa vérification locale** : `tools/ci/checks.d/<langage>.sh` (exécutable, `set -euo pipefail`, shellcheck propre), qui lance les mêmes commandes que le job `<Nom> (<langage>)`, sans l'audit, qui reste en CI ; `local-checks.sh` le lance seul.
- **Dependabot** : une entrée dans `.github/dependabot.yml`, hebdomadaire, avec le `cooldown` de 7 jours des autres.
- **Le dev container** : l'outil dans `.devcontainer/Dockerfile` selon `.claude/rules/dockerfile.md`, et un service dans `compose.yaml` s'il en faut un (base de données).
- **Les outils de l'agent** : une CLI utile de la stack (générateur, migrations, inspection) est documentée dans « Commandes » de `CLAUDE.md` ou un skill ; un serveur MCP n'entre dans `.mcp.json` que si aucune CLI ne suffit, avec sa raison dans l'ADR (« Buts » de `method.md`). **Base de données** : pas de MCP, mais le client CLI du moteur (`psql`, `sqlite3`…) dans le dev container, sur `$DATABASE_URL` (`.env`), base de dev seulement, jamais la production.
- **`CLAUDE.md`** : « Commandes » (install, tout vérifier, par morceau, lancer en dev) et « Statut » (la stack).

## Vérification obligatoire
Le job `<Nom> (<langage>)` entre au ruleset `protect-main` de GitHub, jamais dans `tools/template/protect-main.json`, avec `tools/template/require-check.sh <owner>/<repo> "<Nom> (<langage>)"`. **Seulement après le merge**, une fois le job passé sur `main` (ADR 0002) : avant, il bloquerait les autres PR ouvertes. Dis-le à l'utilisateur avant le merge. Si le script s'arrête (droits, proxy en session cloud), reprends mot pour mot l'étape manuelle qu'il affiche. Le job d'audit n'y entre pas : une faille publiée bloquerait toutes les PR.

## Preuve
- `tools/ci/local-checks.sh` vert, et les nouveaux jobs verts sur la PR ;
- l'app démarre (ou la lib s'importe) et son test passe, dans le dev container reconstruit ;
- après le build, `git status` ne montre aucune sortie de build ;
- l'utilisateur sait que la vérification obligatoire s'ajoute après le merge.

Ces fichiers appartiennent ensuite au projet ; les mises à jour du modèle montreront un conflit sur ceux qu'il suit aussi (`Dockerfile`, `dependabot.yml`, `.gitignore` racine s'il a changé) : c'est attendu, on garde les deux.
