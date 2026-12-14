---
name: task-start
description: Démarre une issue : lecture, branche à jour, plan et questions sur le « quoi » en un échange, puis travail autonome et `/task-ship` après le feu vert. Seulement si l'utilisateur le demande.
argument-hint: "[n° | description]"
disable-model-invocation: true
---

# /task-start [n° | description]

**But** : partir d'une issue claire et d'une branche à jour, poser au départ toutes les questions sur le « quoi », puis travailler seul jusqu'à la PR prête (`/task-ship`). Le jalon en cours est nommé dans `CLAUDE.md`.

## Choisir l'issue
- **Un numéro** : c'est elle. **Rien** : propose **la** suivante du jalon en cours (ni PR, ni `idea`), parmi celles assignées à l'utilisateur ou sans assigné (celles d'un autre membre ne sont pas les siennes), et attends sa confirmation. **Une description** : rédige-la comme le dit `/issue`, montre-la, crée-la après accord.
- Rattache-la au jalon en cours si elle n'y est pas. Une issue `idea` se transforme d'abord (titre, critères, label), avec l'accord de l'utilisateur.
- Lis-la, ses commentaires et les docs qu'elle cite. Si elle dépend d'une issue encore ouverte (« Dépend de #n »), dis-le et arrête-toi.

## Partir de `main` à jour
Dossier de travail propre (sinon, dis ce qui traîne et arrête-toi), branche à jour de `origin/main`. Branche `<type>/<n°>-<slug>` : type de commitlint (`tools/commitlint/`), ligne **Type** de l'issue s'il y en a une, `docs` pour une issue `product` ; slug en anglais. Supprime les branches locales dont la PR est mergée (après `git fetch --prune`, `git branch -vv` les marque `[gone]`).

**Session cloud** : la branche imposée (`claude/…`) reste. Au moins un commit porte `Closes #<n°>` : c'est là que le hook de session et `/task-ship` lisent l'issue. Si elle a déjà des commits, lis `references/cloud-branch.md` avant de la recaler.

## Issue `product`
Question produit ou de stack à trancher : pas de plan de code. `/grilling` sur la question de l'issue, avec les règles « Issue `product` » de `method.md`. Une fois tranché, propose le texte du doc de `docs/` ou de l'ADR et attends le feu vert ; l'utilisateur lance ensuite `/task-ship`.

## Plan et questions
Montre en un seul message :
- **le plan** : fichiers touchés, étapes, preuves prévues pour chaque critère (tests, sortie de commande, capture, support régénéré) ;
- **toutes les questions sur le « quoi »** : intention, produit, texte, choix visuel (piste, palette, typographie : tu proposes, l'utilisateur choisit, voir `da` et `impeccable`), action irréversible ou visible par d'autres. Chacune avec ta recommandation, marquée comme telle. Le « comment » ne se demande pas : tu le décides et tu le justifies dans la PR ;
- **le périmètre** : ce qui en sort sera parqué avec `/idea`.

Puis attends le feu vert.

## Après le feu vert
Commente d'abord le plan validé sur l'issue : une session cloud qui s'arrête perd le chat. Sauf pour une issue `product` (section ci-dessus), travaille ensuite seul : code, tests, docs et preuves. Enchaîne sur `/task-ship`, sans repasser par l'utilisateur. Tu t'arrêtes seulement dans les cas que dit `method.md` (« Buts ») : tu dis alors ce que tu as essayé et ce que tu proposes.
