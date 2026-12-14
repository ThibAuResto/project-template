---
name: bootstrap
description: Démarre un projet depuis le modèle de projet, convertit un projet existant au modèle, ou met à jour un projet vers une nouvelle version du modèle. À utiliser quand on dit « nouveau projet depuis le modèle », « passe ce dépôt au modèle », « mets à jour depuis le modèle » ou qu'on parle de `.template-version`.
---

# bootstrap

**But** : un projet rendu depuis une version taguée du modèle, sans rien perdre de ce qui lui est propre. **Tu ne copies rien à la main** : `tools/template/render.ts` du modèle fait le rendu selon son `template/manifest.yml` ; toi, tu poses les questions, lances le script, résous les conflits avec l'utilisateur et vérifies.

- `managed` : suivi par les mises à jour. Un fichier que le projet n'a pas touché est remplacé ; un fichier touché est un **conflit**, jamais écrasé.
- `seed` : écrit une fois s'il manque, puis il appartient au projet.
- Hors manifeste (`apps/`, ADR du projet, livrables…) et chemins de `exclude:` : jamais lus ni écrits.

Le projet garde à sa racine, commités, `.template-version` (le tag, ex. `v0.3.0`) et `.template-answers.yml` (dépôt du modèle, paramètres, options, exclusions).

## Le modèle
- Dépôt : `template:` de `.template-answers.yml`, sinon demandé (`<owner>/<repo>`). En session cloud, attache-le en lecture (`add_repo`), mais ne lance pas le clone qu'il propose et n'appelle pas `register_repo_root` : le `CLAUDE.md` du modèle se chargerait dans la session du projet.
- **Clone complet** (l'historique sert au `git log` entre deux tags), dans un dossier temporaire hors du projet. Cible : le dernier tag, sauf demande ; pas de tag, arrête-toi. Le script part de l'export du tag (`git archive`, sans fichiers ignorés), passé en `--template` ; il se lance avec bun.
- Une étape qui échoue (droits, réseau) t'arrête : **ne reconstitue jamais le modèle de mémoire.**

## Le mode, annoncé en une phrase
- `.template-answers.yml` présent : **mise à jour**.
- Du contenu sans lui : **conversion**.
- Rien (dossier vide, dépôt neuf) : **nouveau projet**.

## Les questions (nouveau projet, conversion, nouveau paramètre)
**Toutes en un seul message**, en tableau : paramètre, question, ta proposition (tirée du dépôt ou de la conversation, « recommandé » quand tu en as une). Les paramètres et options sont ceux du manifeste de la version cible, avec leurs commentaires. `LICENSE` : `none` recommandé pour un dépôt privé.

**Nouveau projet en session cloud** : demande aussi, sous le tableau, l'accord pour pousser le premier commit directement sur `main` (la plateforme ne permet sinon que la branche `claude/…`). Sans recommandation : il faut un oui explicite, qu'un « ok pour tout » ne vaut pas. Ce n'est pas un paramètre.

`.template-answers.yml` :
```yaml
template: <owner>/<repo du modèle>
params:
  PROJECT_SLUG: …
  # tous les paramètres, chaînes entre guillemets si elles contiennent « : » ou « # »
options:
  HAS_WEB_FRONT: true
  HAS_PERSONAL_DATA: false
  HAS_TEAM: true
exclude: []   # chemins du modèle que le projet refuse (un dossier finit par /)
```

## Nouveau projet
- **Le dépôt doit être vide.** En local, `git init -b main` s'il n'y a pas encore de dépôt. En session cloud : branche `claude/…` sans aucun commit, sinon arrête-toi avant le rendu ; on y reste, sans `git init` : `main` naîtra sur GitHub au push.
- `render.ts sync --template <export du tag> --project .` ne doit donner que des `add`. Puis `.template-version`, `git config core.hooksPath .githooks`, et `bun install` dans `tools/commitlint`.
- **Vérifie avant le premier commit**, car le push sur `main` ne se rattrape pas : `bash .githooks/test.sh`, `bash tools/claude/hooks/test.sh`, `bun test tools/template/`, et aucun `{{…}}` restant hors de `tools/template/`.
- **Sous Windows avec WSL** : écris dans `.claude/settings.local.json` (non suivi) les permissions de lecture git sous leur forme exacte, `wsl.exe -d <distro> -- zsh -lic 'cd <dossier> && <cmd>'` (dossier sous le home écrit avec `~`), pour `git status`, `git status --short`, `git diff`, `git diff --stat`, `git branch --show-current` et `git log --oneline -10`. **Jamais de `*`** dans la chaîne passée à `zsh -lic` : il autoriserait n'importe quelle commande ajoutée après.
- Premier commit : `chore: start from project template <tag>`.
- **Push**, si le dépôt GitHub existe et qu'il est vide : le seul push direct sur `main` permis, avant sa protection. Dis-le à l'utilisateur, et que Dependabot peut ouvrir des PR dès ce push (les versions du tag sont déjà en retard) : il les laisse ouvertes jusqu'à la fin de l'initialisation (protection de `main`, réglages du dépôt), puis les traite comme les autres. En session cloud, **seulement avec le oui explicite** : `git push origin HEAD:main` **d'abord** (le premier push d'un dépôt vide fixe la branche par défaut), puis `git push -u origin <branche claude/…>` au même commit ; jamais `git push` seul. Sans ce oui : redemande une fois, en disant que le rendu n'existe que dans le conteneur et sera perdu avec lui ; encore non, ne pousse rien, ne lance pas `setup-repo.sh` et arrête-toi en le disant.
- Puis `tools/template/setup-repo.sh <owner>/<repo> "<jalon>"`. En session cloud, préviens avant : le proxy refusera les réglages et le ruleset, seuls les labels et le jalon seront créés. Les étapes manuelles qu'il affiche sont reprises **mot pour mot** dans ton dernier message.
- La suite à proposer : le produit (`docs/01-product.md`, issue `product`, `/grilling`), puis la stack (ADR, `add-language`) et une DA (`da`).
- **En session cloud, arrête-toi là** : cette session n'a chargé ni le `CLAUDE.md`, ni les skills, ni les hooks, ni les réglages du projet ; y continuer se ferait sans ses garde-fous. Ton dernier message reprend les étapes manuelles, rappelle de laisser les PR Dependabot ouvertes jusqu'à ce qu'elles soient faites, et dit d'ouvrir une nouvelle session sur le projet avant la première issue.

## Conversion
**Ne rien débrancher** : le projet garde ses fichiers, sa CI, ses règles ; le modèle s'ajoute à côté. Une issue et une branche, comme toute tâche (`/task-start`).
- Questions pré-remplies depuis le dépôt (README, `CLAUDE.md`, `docs/`, GitHub).
- **À blanc d'abord** (`--dry-run --verbose`) : montre `add`, `keep` (seeds déjà là) et `conflict`, et attends le feu vert.
- **Doublons** : un `add` qui fait double emploi avec un fichier du projet (même rôle sous un autre nom, ADR du modèle déjà couvert ou au numéro déjà pris) va dans `exclude:`, avec l'accord de l'utilisateur ; sinon il reviendrait à chaque mise à jour. Relance à blanc après les exclusions, puis sans `--dry-run` : le script donne le dossier rendu (`rendered <dir>`).
- **Chaque conflit** : diff avec le fichier du dossier rendu, puis garder le projet, prendre le modèle ou fusionner (le cas normal : ajouter ce que le modèle apporte sans retirer ce qui est propre au projet). L'utilisateur décide.
- **Ce que le script ne fait pas**, à faire ou à laisser à l'utilisateur, dit explicitement :
  - `CLAUDE.md` (seed, gardé) n'importe pas la méthode : propose la section « Méthode » du modèle (`@.claude/method.md`, et `@.claude/web.md` / `@.claude/privacy.md` selon les options) et le retrait de ce qu'elle remplace, en gardant ce qui est propre au projet ;
  - les formats de clé propres au projet dans `tools/secrets/patterns.txt` et `.gitleaks.toml` ; des hooks ou une CI gardés en conflit qui ne lisent pas ce fichier le rendent inutile : fusionne ou dis-le ;
  - les langages déjà là gardent leur CI ; leurs vérifications locales vont dans `tools/ci/checks.d/` (skill `add-language`) ;
  - les vérifications obligatoires du ruleset dont le nom a changé, à ajouter ou retirer dans GitHub ;
  - au merge, `.github/dependabot.yml` arrive sur `main` : les PR Dependabot restent ouvertes jusqu'à ce que ces vérifications soient à jour.

## Mise à jour
Une issue et une branche (`/task-start`), « Mettre à jour le modèle de projet vers <tag> ».
- Version actuelle `A` (`.template-version`), cible `B`. `A` = `B` : rien à faire, sauf si une option vient de changer (alors `A` sert de base).
- **Ce qui change** : le `git log A..B` du modèle, résumé, **les changements cassants en premier** (`!` après le type, ou `BREAKING CHANGE:`) avec ce qu'ils demandent au projet.
- Un nouveau paramètre ou une nouvelle option du manifeste de `B` se pose d'abord (même tableau) et s'écrit dans `.template-answers.yml` : le script traite une option absente comme fausse, sans rien dire.
- Rendu à trois avec `--base` (l'export de `A`), à blanc puis pour de vrai : `update`, `add`, `delete`, `conflict`. Puis `.template-version` passe à `B`.
- Conflits comme en conversion ; ceux sur `.claude/settings.json`, `.github/dependabot.yml` ou `.devcontainer/` sont attendus : on fusionne.
- Dans `CLAUDE.md`, que le script ne touche pas : `@.claude/web.md` et `@.claude/privacy.md` sont importés, sous `@.claude/method.md`, si et seulement si le fichier existe. Aucun autre import ne change.

## Preuve, avant de dire « terminé »
- `.template-version` et `.template-answers.yml` écrits et commités ;
- aucun conflit sans décision, aucun `{{…}}` restant hors de `tools/template/` ;
- `bash .githooks/test.sh`, `bash tools/claude/hooks/test.sh` et `bun test tools/template/` verts, plus `tools/ci/local-checks.sh` puis `/task-ship` en conversion et en mise à jour ;
- nouveau projet : dépôt configuré, ou étapes manuelles de `setup-repo.sh` reprises mot pour mot (toujours en session cloud) ;
- conversion : chaque point de « Ce que le script ne fait pas » fait ou laissé à l'utilisateur, dit explicitement ;
- dossiers temporaires du modèle supprimés.
