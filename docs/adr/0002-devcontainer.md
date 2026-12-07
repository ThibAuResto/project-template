# ADR 0002 — Un dev container, des scripts bun, la CI qui lance les mêmes commandes

- Status: Accepted
- Date: 2026-12-07
- Author: `modèle de projet`
- Domain: `group`

## Contexte
Chaque projet du modèle doit avoir le même environnement de travail sur tous les postes (Windows avec WSL, Mac, Linux, session cloud), et les vérifications locales doivent être celles de la CI. La stack, elle, change d'un projet à l'autre.

## Options envisagées
- **Environnement** : WSL ou le poste, documentés (fragile, propre à chaque système) ; ou un **dev container** (Docker, même image partout) : retenu.
- **Orchestrateur** : Turborepo ou Nx (pensés pour le JS, un cache dont un petit projet n'a pas besoin) ; Makefile ou justfile (un outil de plus) ; **scripts du `package.json` racine et `tools/ci/`** : retenu, bun étant déjà là pour l'outillage.

## Décision
- **Dev container** (`.devcontainer/`) : image `devcontainers/base` Debian bookworm, bun, node (pour les CLI en `#!/usr/bin/env node`, comme commitlint ; les paquets restent gérés par bun), uv (pour lancer zizmor et Semgrep), shellcheck, actionlint et Trivy aux versions de la CI, gh, et Google Chrome sur amd64 (Chromium de Debian sur arm64), lancé sans sandbox par un petit script que `$CHROME_BIN` désigne. Le `postCreateCommand` installe commitlint et active les hooks git.
- **Langages** : chaque langage du projet arrive par le skill `add-language`, qui ajoute sa chaîne d'outils au `Dockerfile`, son workflow `ci-<langage>.yml`, son script `tools/ci/checks.d/` et ses commandes dans `CLAUDE.md`.
- **Vérifications** : `tools/ci/local-checks.sh` rejoue la CI (commits, outillage, supports, code, workflows, Trivy).
- WSL reste possible ; le dev container est le chemin recommandé.

## Conséquences
- Docker devient nécessaire pour l'environnement recommandé (Docker Desktop avec l'intégration WSL sous Windows).
- Les versions vivent à deux endroits (`Dockerfile`, `env` des workflows) : on les monte ensemble.
- Un job de langage devient une vérification obligatoire de `protect-main` une fois sur `main`, pas avant (sinon les PR ouvertes restent bloquées).
