---
name: task-start
description: Démarre une issue du projet et la mène jusqu'à la PR prête — issue choisie et lue, branche à jour, plan et toutes les questions sur le « quoi » en un seul échange, puis, après le feu vert, travail autonome enchaîné sur `/task-ship`. Ne le lancer que si l'utilisateur le tape ou le demande.
---

# /task-start [n° | description]

**But** : partir d'une issue claire et d'une branche à jour, poser au départ toutes les questions sur le « quoi », puis travailler seul jusqu'à la PR prête (`/task-ship`). Le jalon en cours est nommé dans `CLAUDE.md`.

## Choisir l'issue
- **Un numéro** : c'est elle. **Rien** : propose **la** suivante du jalon en cours (ni PR, ni `idea`), parmi celles assignées à l'utilisateur ou sans assigné (celles d'un autre membre ne sont pas les siennes), et attends sa confirmation. **Une description** : rédige l'issue comme `/issue` (étapes 1 à 3), montre-la, crée-la après accord.
- Rattache-la au jalon en cours si elle n'y est pas. Une issue `idea` se transforme d'abord (titre, critères, label), avec l'accord de l'utilisateur.
- Lis-la, ses commentaires et les docs qu'elle cite. Si elle dépend d'une issue encore ouverte (« Dépend de #n »), dis-le et arrête-toi.

## Partir de `main` à jour
Dossier de travail propre (sinon, dis ce qui traîne et arrête-toi), branche à jour de `origin/main`. Branche `<type>/<n°>-<slug>` : type de commitlint (`tools/commitlint/`), ligne **Type** de l'issue s'il y en a une, `docs` pour une issue `product` ; slug en anglais. Supprime les branches locales dont la PR est mergée.

**Session cloud** : la branche imposée (`claude/…`) reste. Le premier commit porte `Closes #<n°>` : c'est là que le hook de session et `/task-ship` lisent l'issue. Si elle a déjà des commits, rien ne doit se perdre :
- recale-la sans demander seulement si sa dernière PR est mergée (`merged_at` non nul), qu'aucune n'est ouverte et que `git diff HEAD <commit de squash>` est vide ; sinon, arrête-toi et dis-le ;
- d'abord une sauvegarde (`git branch -f backup/<branche>`), puis `git reset --hard origin/main`, **jamais un merge** : ses anciens `Closes #n` tromperaient le hook et `/task-ship` ;
- si le reset est refusé, demande l'accord de l'utilisateur ; si la branche distante garde les anciens commits, le premier push se fait avec `--force-with-lease`.

## Issue `product`
Question produit ou de stack à trancher : pas de plan de code. `/grilling` sur la question de l'issue ; rien n'est tranché à la place de l'utilisateur (recommandation marquée comme telle) et un point d'étape est commenté sur l'issue après chaque série. Une fois tranché, propose le texte du doc de `docs/` ou de l'ADR et attends le feu vert ; l'utilisateur lance ensuite `/task-ship`.

## Plan et questions
Montre en un seul message :
- **le plan** : fichiers touchés, étapes, preuves prévues pour chaque critère (tests, sortie de commande, capture, support régénéré) ;
- **toutes les questions sur le « quoi »** : intention, produit, texte, choix visuel (piste, palette, typographie : tu proposes, l'utilisateur choisit, voir `da` et `impeccable`), action irréversible ou visible par d'autres. Chacune avec ta recommandation, marquée comme telle. Le « comment » ne se demande pas : tu le décides et tu le justifies dans la PR ;
- **le périmètre** : ce qui en sort sera parqué avec `/idea`.

Puis attends le feu vert.

## Après le feu vert
Travaille seul : code, tests, docs et preuves, avec les modèles et les outils que tu juges utiles. Enchaîne sur `/task-ship`, sans repasser par l'utilisateur. Tu t'arrêtes seulement sur un fait nouveau qui touche au « quoi », ou après 3 échecs de suite sur la même vérification : tu dis alors ce que tu as essayé et ce que tu proposes.
