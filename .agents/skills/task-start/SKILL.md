---
name: task-start
description: "Démarre une issue : branche à jour, plan et questions, puis travail autonome. À lancer sur « prends l'issue n° », seulement à la demande."
argument-hint: "[n° | description]"
disable-model-invocation: true
---

# /task-start [n° | description]

**But** : partir d'une issue claire et d'une branche à jour, poser au départ toutes les questions sur le « quoi », puis travailler seul jusqu'à la PR prête (`/task-ship`). **Preuve** : le plan et les questions montrés en un message, puis le plan validé commenté sur l'issue.

Avec un numéro, c'est l'issue. Sans rien, propose la suivante du jalon en cours (nommé dans `AGENTS.md` ; ni PR, ni `idea`) parmi celles assignées à l'utilisateur ou sans assigné, et attends sa confirmation. Avec une description, rédige l'issue comme le dit `/issue`, montre-la et crée-la après accord ; une demande qui prendrait plusieurs PR va à `/big-task`, à proposer à l'utilisateur. Rattache l'issue au jalon en cours si elle n'y est pas ; une issue `idea` se transforme d'abord (titre, critères, label), avec l'accord de l'utilisateur. Lis l'issue, ses commentaires et les docs qu'elle cite. Si elle dépend d'une issue encore ouverte (« Dépend de #n »), dis-le et arrête-toi.

Pars d'un dossier de travail propre (sinon, dis ce qui traîne et arrête-toi) et d'une branche à jour de `origin/main`. La branche s'appelle `<type>/<n°>-<slug>` : le type est celui de commitlint (`tools/commitlint/`), donné par la ligne **Type** de l'issue, ou `docs` pour une issue `product` ; le slug est en anglais. Supprime les branches locales dont la PR est mergée (après `git fetch --prune`, `git branch -vv` les marque `[gone]`).

En session cloud, la branche imposée (`claude/…`) reste, et au moins un commit porte `Closes #<n°>` : le hook de session et `/task-ship` y lisent l'issue. Si la branche a déjà des commits, lis `references/cloud-branch.md` avant de la recaler.

Une issue `product` n'a pas de plan de code : lance `/grilling` sur sa question, avec les règles « Issue `product` » de `method.md`. Une fois tranché, propose le texte du doc de `docs/` ou de l'ADR et attends le feu vert ; l'utilisateur lance ensuite `/task-ship`.

Sinon, montre en un seul message le plan (fichiers touchés, étapes, preuve prévue pour chaque critère : test, sortie de commande, capture, support régénéré ; dès qu'il y a une app, le test d'acceptation de chaque critère qui se teste, dans un dossier `acceptance/` ; pour chaque test prévu, l'interface publique par laquelle il passe, le « seam » de `tdd`), toutes les questions sur le « quoi » et le périmètre. Les questions portent sur l'intention, le produit, un texte, un choix visuel (tu proposes piste, palette et typographie, l'utilisateur choisit : voir `da` et `impeccable`), une action irréversible ou visible par d'autres ; chacune a ta recommandation, marquée comme telle. Le « comment » ne se demande pas : tu le décides et tu le justifies dans la PR. Le périmètre dit que ce qui en sort sera parqué avec `/idea`. Puis attends le feu vert.

Après le feu vert, commente d'abord le plan validé sur l'issue (une session cloud qui s'arrête perd le chat), puis travaille seul : code, tests, docs et preuves. Écris d'abord les tests d'acceptation, vois-les échouer pour la raison attendue et commite-les (`test: …`) avant le code : un hook refuse ensuite de les modifier, seul l'utilisateur le peut ; si l'un est faux, arrête-toi et demande. Enchaîne sans repasser par l'utilisateur : lis `.claude/skills/task-ship/SKILL.md` et suis-le, sans l'outil Skill (il porte `disable-model-invocation`). Tu ne t'arrêtes que dans les cas de `method.md` (« Buts ») : dis alors ce que tu as essayé et ce que tu proposes.
