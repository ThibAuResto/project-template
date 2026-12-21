# ADR 0002 — Un dev container, des scripts bun, la CI qui lance les mêmes commandes

- Status: Accepted
- Date: 2026-12-07
- Amended: 2026-12-07 (ThibAuResto/project-template#3 : images épinglées et Dependabot, règles Dockerfile, images préconstruites écartées)
- Amended: 2026-12-07 (ThibAuResto/project-template#20 : bun et uv lus dans le `Dockerfile` par les workflows)
- Amended: 2026-12-09 (ThibAuResto/project-template#70 : pas d'outil de montée automatique, montée à la main avant chaque version du modèle)
- Amended: 2026-12-09 (ThibAuResto/project-template#45 : image construite en CI, pas de dev container en session cloud)
- Amended: 2026-12-14 (ThibAuResto/project-template#87 : le `Dockerfile`, seule source des versions et des sommes ; `check-versions.sh` retiré ; montée au besoin)
- Amended: 2026-12-15 (ThibAuResto/project-template#114 : le dev container monte le dépôt seul ; l'outil Read de l'agent ne lit plus `.env`)
- Amended: 2026-12-15 (ThibAuResto/project-template#117 : Dependabot suit aussi les features de `devcontainer.json` ; `install-tool.sh` réessaie ses téléchargements)
- Author: `modèle de projet`
- Domain: `group`

## Contexte
Chaque projet du modèle doit avoir le même environnement de travail sur tous les postes (Windows avec WSL, Mac, Linux, session cloud), et les vérifications locales doivent être celles de la CI. La stack, elle, change d'un projet à l'autre.

## Options envisagées
- **Environnement** : WSL ou le poste, documentés (fragile, propre à chaque système) ; ou un **dev container** (Docker, même image partout) : retenu.
- **Construction de l'image** : des images préconstruites et publiées dans un registre (une base commune livrée par le modèle, ou une image par projet), plus rapides au premier démarrage, mais avec un workflow multi-architecture, un registre (identification sur chaque poste pour une image privée) et des reconstructions régulières pour les failles à maintenir ; ou la **construction sur le poste depuis le `Dockerfile`** : retenu, le cache des couches Docker évite de reconstruire tant que le fichier ne change pas.
- **Orchestrateur** : Turborepo ou Nx (pensés pour le JS, un cache dont un petit projet n'a pas besoin) ; Makefile ou justfile (un outil de plus) ; **scripts du `package.json` racine et `tools/ci/`** : retenu, bun étant déjà là pour l'outillage.

## Décision
- **Dev container** (`.devcontainer/`) : image `devcontainers/base` Debian bookworm, bun, node (pour les CLI en `#!/usr/bin/env node`, comme commitlint ; les paquets restent gérés par bun), uv (pour lancer zizmor et Semgrep), shellcheck, actionlint et Trivy aux versions de la CI, gh, et Google Chrome sur amd64 (Chromium de Debian sur arm64), lancé sans sandbox par un petit script que `$CHROME_BIN` désigne. Le `postCreateCommand` installe commitlint et active les hooks git.
- **Montage** : le dépôt seul (`..`, monté sur `/workspace`), pas son dossier parent. Aucun usage du modèle ne demande plusieurs dépôts, et le parent exposait à l'agent les autres dépôts du poste et leurs `.env`. `.devcontainer/` est géré par le modèle (une modification locale serait écrasée à la mise à jour) : un projet qui veut des voisins le demande au modèle par une issue. *Décision changée (#114)* : le parent était monté sans raison écrite.
- **Images épinglées** : les images de `FROM` sont épinglées par tag et digest, et Dependabot (écosystème `docker`) les met à jour. Il ne réécrit que les lignes `FROM` : bun, node et uv viennent d'étapes nommées (`FROM … AS bun`), pas de `COPY --from=<image>`. L'écosystème `devcontainers` suit les features de `devcontainer.json` (`github-cli`), qui n'ont pas de ligne dans le `Dockerfile` ; la feature étant sur le tag `1`, il ne propose que la montée de majeure. **Versions** : le `Dockerfile` est la seule source. Chaque job lit celle de bun et d'uv avec `tools/ci/pinned-version.sh`, et installe shellcheck, actionlint et Trivy avec `tools/ci/install-tool.sh`, à la version (`ARG`) et à la somme SHA-256 du `Dockerfile` ; `local-checks.sh` aussi. Rien n'est recopié, donc rien à comparer. *Décision changée (#87)* : `tools/ci/check-versions.sh`, qui comparait les versions recopiées dans les workflows, est retiré avec ces copies.
- **Règles d'écriture** d'un Dockerfile (dev container ou image de l'app : aucun secret, reconstructions rapides, image minimale, pas de root, images épinglées) : `.claude/rules/dockerfile.md`, que Claude Code charge quand on touche un Dockerfile.
- **Langages** : chaque langage du projet arrive par le skill `add-language`, qui ajoute sa chaîne d'outils au `Dockerfile`, son workflow `ci-<langage>.yml`, son script `tools/ci/checks.d/` et ses commandes dans `AGENTS.md`.
- **Vérifications** : `tools/ci/local-checks.sh` rejoue la CI (commits, outillage, supports, code, workflows, Trivy).
- WSL reste possible ; le dev container est le chemin recommandé.

## Conséquences
- Docker devient nécessaire pour l'environnement recommandé (Docker Desktop avec l'intégration WSL sous Windows).
- Une PR Dependabot qui monte bun ou uv dans le `Dockerfile` passe la CI telle quelle : la CI prend la nouvelle version. shellcheck, actionlint et Trivy (téléchargés par `ARG`) ne sont pas suivis par Dependabot : on les monte au besoin (faille, bug, fonction attendue), en changeant la version et les sommes du seul `Dockerfile` ; un projet les reçoit par la mise à jour du modèle (`bootstrap`). *Décision changée (#87)* : plus de montée systématique avant chaque version du modèle. Un outil de montée automatique (Renovate, workflow maison) a été écarté (ThibAuResto/project-template#70) : ces outils ne servent qu'au développement, l'image et les actions restent suivies par Dependabot, et un bot devrait recalculer les sommes SHA-256 à chaque version.
- `install-tool.sh` réessaie le téléchargement (3 fois, connexion et débit bornés, pour ne pas bloquer sur un transfert à l'arrêt) : une coupure brève du téléchargement ne fait plus échouer `Outillage` ni `Trivy`. La somme SHA-256 est vérifiée après, inchangée.
- Un job qui installe bun ou uv commence par une étape qui lit la version dans le `Dockerfile` (il lui faut donc le `checkout`).
- Le premier démarrage du dev container construit l'image sur le poste (plusieurs minutes, Chrome compris).
- `devcontainer.yml` construit l'image du `Dockerfile` (amd64) sur chaque PR et push sur `main` qui le touche, et chaque semaine (Chrome et paquets apt ne sont pas épinglés) : un build cassé, par une PR Dependabot par exemple, se voit avant le merge. Il ne teste ni la feature ni le `postCreateCommand` de `devcontainer.json`, qui changent rarement. Filtré par chemins, ce n'est pas une vérification obligatoire de `protect-main`.
- En session cloud, pas de dev container : le proxy refuse `pkg-containers.githubusercontent.com` (fichiers des images GHCR) et `dl.google.com` (Chrome), et les `RUN` d'un build n'ont pas le proxy. Les vérifications y tournent directement (`local-checks.sh` télécharge shellcheck, actionlint et Trivy) ; le faire construire là-bas (proxy et certificat passés au build) a été écarté (ThibAuResto/project-template#45) : du code propre au cloud dans l'image de tous les projets, pour un besoin que la CI couvre.
- **À réexaminer** (images préconstruites) si plusieurs projets actifs reconstruisent la même base, si le premier démarrage devient un vrai frein, ou si la CI doit tourner dans le conteneur.
- Un `git worktree` n'est pas pris en charge dans le dev container : son `.git` contient le chemin du poste vers le dépôt principal, qui n'existe pas dans le conteneur (montage sur `/workspace`).
- Un job de langage devient une vérification obligatoire de `protect-main` une fois sur `main`, pas avant (sinon les PR ouvertes restent bloquées).
