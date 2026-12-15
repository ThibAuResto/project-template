# ADR 0003 — Promotion par tag : git-cliff et un workflow Promote

- Status: Accepted
- Date: 2026-12-08
- Amended: 2026-12-09 (#70 : git-cliff monté avec les autres versions épinglées avant chaque version du modèle)
- Amended: 2026-12-14 (#87 : git-cliff monté au besoin seulement)
- Amended: 2026-12-15 (#108 : environnements `intg`, `qlt` et `prod` ; recette de bout en bout)
- Author: `modèle de projet`
- Domain: `group`

ADR du dépôt du modèle, hors manifeste : il ne part pas dans les projets (Q16 leur réserve les numéros à partir de 0003). Les projets reçoivent les commentaires de `promote.yml`.

## Contexte
Le modèle est en trunk-based (Q11) : `main` seule, les environnements sont des cibles de déploiement, pas des branches. Il n'y avait ni version, ni note de version, ni façon outillée de promouvoir vers `qlt` puis `prod` (#7). Le déploiement lui-même dépend de l'hébergeur de chaque projet : le modèle ne fournit que le squelette.

Trois contraintes de GitHub :
- un tag créé avec `GITHUB_TOKEN` ne déclenche aucun workflow ;
- une PR ouverte avec `GITHUB_TOKEN` ne lance pas la CI, donc pas les vérifications obligatoires de `protect-main` ;
- sur un dépôt privé (le cas des projets du modèle, Q32), les *required reviewers* d'un Environment demandent GitHub Enterprise ; les Environments eux-mêmes demandent Pro ou Team.

## Options envisagées
- **Outil de version** :
  - **git-cliff** : un binaire, `--bumped-version` calcule la version depuis les Conventional Commits, la même commande écrit les notes ; il se lance au moment de la promotion. Retenu.
  - **release-please** : une « release PR » ouverte à chaque merge, la version taguée quand on la merge, pas à la promotion ; cette PR, ouverte avec `GITHUB_TOKEN`, ne lance pas la CI et resterait bloquée par `protect-main` sans jeton personnel ni App.
  - **semantic-release** : pensé pour publier à chaque push, plus de paquets et de configuration pour le même résultat.
  - Script maison : écarté, l'issue demande un outil existant.
- **Validation de la production** : *required reviewers* d'un Environment (inopérants sur un dépôt privé sans Enterprise) ; aucune porte (quiconque lance un workflow promeut) ; **contrôle par le workflow que la personne qui le lance est admin du dépôt** : retenu, il marche avec toutes les offres, mais reste un garde-fou (voir Conséquences).
- **Version 0.x** : un changement cassant reste en 0.x (convention semver) ; ou **passe toujours en majeure** : retenu, la règle de l'issue s'applique telle quelle.

## Décision
- **`cliff.toml`** (suivi par le modèle, comme son test `tools/ci/test-next-version.sh`) : `feat` → mineure, `fix`, `perf`, `revert` → correctif, `!` ou `BREAKING CHANGE:` → majeure, même depuis 0.x ; première version `v0.1.0` ; tags `v*`. Les autres types n'ouvrent pas de version à eux seuls. Notes en français, groupées (nouveautés, corrections, performances, retours arrière, autres changements cassants).
- **`deploy.yml`** (fichier du projet, déploiement factice à remplacer) : à chaque merge dans `main`, déploie l’environnement `intg` ; appelé par `Promote` avec l'environnement et le tag. Un déploiement à la fois par environnement.
- **`promote.yml`** (suivi par le modèle), lancé à la main depuis la branche par défaut, une promotion à la fois :
  - `qlt` (quality) : `tools/ci/next-version.sh` calcule la version et les notes (git-cliff lancé par `bunx`, version épinglée dans le workflow) ; s'il n'y a rien à promouvoir, le run échoue avec ce message. Sinon `gh release create --prerelease` crée le tag et une préversion par l'API (le checkout garde `persist-credentials: false`), `deploy.yml` déploie ce tag dans le même run, puis la préversion devient la dernière release. Après un déploiement raté, on relance le job échoué (« Re-run failed jobs »).
  - `prod` (stable) : réservé aux admins du dépôt ; déploie la dernière release, ou la version demandée (retour arrière = la version précédente). Sans version demandée, c'est la dernière release, donc une version déployée en qlt.
- Tests : `tools/ci/test-next-version.sh` rejoue les règles de version et de notes sur un dépôt jetable (CI, job `Outillage`, et `local-checks.sh`).

## Conséquences
- Une version n'existe qu'une fois passée en qlt : `intg` déploie des commits, `qlt` et `prod` des tags.
- git-cliff est épinglé par `GIT_CLIFF_VERSION` dans `promote.yml`, que Dependabot ne suit pas (comme zizmor) : monté au besoin seulement (README, « Faire évoluer le modèle »). *Décision changée (#87)* : plus de montée systématique avant chaque version du modèle.
- Le contrôle admin et l'obligation de partir de la branche par défaut sont dans le fichier du workflow : un garde-fou, pas une frontière de sécurité. Quiconque peut écrire dans le dépôt peut lancer `Promote` depuis une branche où ces étapes sont retirées. Une vraie porte demande les *required reviewers* (dépôt public ou Enterprise).
- **Recette de bout en bout (2026-12-15, #108)**, sur un dépôt d’essai privé rendu depuis le modèle v0.6.0, avec les anciens noms `recette` et `production` : création du tag et de la préversion, déploiement de ce tag par `deploy.yml`, passage en dernière release, lecture de la permission admin par `GITHUB_TOKEN` (`recette` puis `production`, version vide : `v0.1.0`), second tag `v0.2.0` après un commit `feat:`, retour arrière `production` avec `v0.1.0` : tout vert. Après le renommage : `qlt` sans changement depuis `v0.2.0` s’arrête sur « Rien à promouvoir » (voulu), `qlt` après un commit `fix:` crée `v0.2.1`, `prod` avec `v0.1.0` déploie `v0.1.0`, tout vert. Non vérifié : le refus d’un non-admin (il faudrait un second compte) et un déploiement réel (celui du modèle est factice). Un retour arrière ne change pas la « dernière release » : un `prod` sans version redéploie `v0.2.0`.
- **Noms des environnements** (2026-12-15) : `intg` (ex-`dev`), `qlt` (quality, ex-`recette`) et `prod` (stable, ex-`production`). Ce sont des identifiants, choisis par l’utilisateur, courts et sans accent pour les noms de secrets ; `main` ne désigne que la branche. `deploy.yml` est un fichier du projet : un projet déjà rendu garde ses anciens noms et doit les changer lui-même, avec ses Environments GitHub (protections, secrets) ; sinon `Promote` appelle `deploy.yml` avec des noms qu’il ne connaît pas, et GitHub crée un Environment `prod` ou `qlt` sans protection.
- Le dépôt du modèle a lui aussi `promote.yml` ; ses versions restent taguées à la main tant qu'on n'a pas décidé de l'y utiliser.
- À réexaminer si les projets passent en public ou sur Enterprise (les *required reviewers* redeviennent possibles), ou si un projet a besoin de versions par paquet (monorepo publié).
