# Mise à jour

Une issue et une branche (`/task-start`), « Mettre à jour le modèle de projet vers <tag> ».

La version actuelle `A` est dans `.template-version`, la cible `B`. `A` = `B` : rien à faire, sauf si une option vient de changer (alors `A` sert de base).

Dis ce qui change : le `git log A..B` du modèle, résumé, les changements cassants en premier (`!` après le type, ou `BREAKING CHANGE:`) avec ce qu'ils demandent au projet.

Un nouveau paramètre ou une nouvelle option du manifeste de `B` se pose d'abord (même tableau que pour un nouveau projet) et s'écrit dans `.template-answers.yml` : le script traite une option absente comme fausse, sans rien dire.

Fais le rendu à trois avec `--base` (l'export de `A`), à blanc puis pour de vrai : `update`, `add`, `delete`, `conflict`. Puis `.template-version` passe à `B`. Les conflits se traitent comme en conversion ; ceux sur `.claude/settings.json`, `.github/dependabot.yml` ou `.devcontainer/` sont attendus : on fusionne.

Dans `CLAUDE.md`, que le script ne touche pas, `@.claude/web.md` et `@.claude/privacy.md` sont importés, sous `@.claude/method.md`, si et seulement si le fichier existe. Aucun autre import ne change.
