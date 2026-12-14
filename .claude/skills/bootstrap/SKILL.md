---
name: bootstrap
description: Démarre un projet depuis le modèle, convertit un dépôt existant ou le met à jour. À utiliser sur « nouveau projet depuis le modèle », « passe ce dépôt au modèle », « mets à jour depuis le modèle », ou à propos de `.template-version`.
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

## Nouveau projet et conversion
Lis `references/new-project.md` pour un nouveau projet (dépôt vide, premier commit, push, `setup-repo.sh`, arrêt en session cloud) et `references/conversion.md` pour une conversion (rendu à blanc, doublons, conflits, ce que le script ne fait pas).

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
