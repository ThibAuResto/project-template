---
name: bootstrap
description: Démarre un projet depuis le modèle, convertit un dépôt existant ou le met à jour. À lancer avec `/bootstrap`, pour un nouveau projet, une conversion ou une mise à jour.
disable-model-invocation: true
---

# bootstrap

**But** : un projet rendu depuis une version taguée du modèle, sans rien perdre de ce qui lui est propre. **Preuve**, avant de dire « terminé » :
- `.template-version` et `.template-answers.yml` écrits et commités ;
- aucun conflit sans décision, aucun `{{…}}` restant hors de `tools/template/` ;
- `bash .githooks/test.sh`, `bash tools/claude/hooks/test.sh` et `bun test tools/template/` verts, plus `tools/ci/local-checks.sh` puis `task-ship` (lis son `SKILL.md` et suis-le, sans l'outil Skill) en conversion et en mise à jour ;
- nouveau projet : dépôt configuré, ou étapes manuelles de `setup-repo.sh` reprises mot pour mot (toujours en session cloud) ;
- conversion : chaque point de « Ce que le script ne fait pas » fait ou laissé à l'utilisateur, dit explicitement ;
- dossiers temporaires du modèle supprimés.

Tu ne copies rien à la main : `tools/template/render.ts` du modèle fait le rendu selon son `template/manifest.yml` ; toi, tu poses les questions, lances le script, résous les conflits avec l'utilisateur et vérifies. Un fichier `managed` est suivi par les mises à jour : s'il n'a pas été touché par le projet il est remplacé, sinon c'est un conflit, jamais un écrasement. Un fichier `seed` est écrit une fois s'il manque, puis il appartient au projet. Ce qui est hors manifeste (`apps/`, ADR du projet, livrables…) ou dans `exclude:` n'est jamais lu ni écrit. Le projet garde à sa racine, commités, `.template-version` (le tag, ex. `v0.3.0`) et `.template-answers.yml` (dépôt du modèle, paramètres, options, exclusions ; le format est dans `references/answers.md`).

Le dépôt du modèle est le `template:` de `.template-answers.yml`, sinon demandé (`<owner>/<repo>`). En session cloud, attache-le en lecture (`add_repo`), mais ne lance pas le clone qu'il propose et n'appelle pas `register_repo_root` : les instructions du modèle se chargeraient dans la session du projet. Fais un clone complet (l'historique sert au `git log` entre deux tags) dans un dossier temporaire hors du projet, et cible le dernier tag, sauf demande ; pas de tag, arrête-toi. Le script part de l'export du tag (`git archive`, sans fichiers ignorés), passé en `--template`, et se lance avec bun. Une étape qui échoue (droits, réseau) t'arrête : ne reconstitue jamais le modèle de mémoire.

Annonce le mode en une phrase : `.template-answers.yml` présent, c'est une mise à jour ; du contenu sans lui, une conversion ; rien (dossier vide, dépôt neuf), un nouveau projet.

Pour un nouveau projet, une conversion ou un nouveau paramètre, pose toutes les questions en un seul message, en tableau : paramètre, question, ta proposition (tirée du dépôt ou de la conversation, « recommandé » quand tu en as une). Les paramètres et options sont ceux du manifeste de la version cible, avec leurs commentaires. Pour `LICENSE`, `none` est recommandé sur un dépôt privé. Pour un nouveau projet en session cloud, demande aussi, sous le tableau, l'accord pour pousser le premier commit directement sur `main` (la plateforme ne permet sinon que la branche `claude/…`), sans recommandation : il faut un oui explicite, qu'un « ok pour tout » ne vaut pas. Ce n'est pas un paramètre. Demande aussi, pour un nouveau projet, s'il y a un fichier d'idée, sauf s'il est déjà joint, donné par son chemin ou collé (`references/new-project.md`).

Ouvre ensuite le fichier du mode : `references/new-project.md` (dépôt vide, premier commit, push, `setup-repo.sh`, arrêt en session cloud), `references/conversion.md` (rendu à blanc, doublons, conflits, ce que le script ne fait pas) ou `references/update.md` (versions `A` et `B`, changements cassants, rendu à trois).
