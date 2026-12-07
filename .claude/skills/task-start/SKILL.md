---
name: task-start
description: Démarre le travail sur une issue GitHub du projet — choisit ou crée l'issue, la rattache au jalon en cours, crée la branche depuis main à jour, propose un plan. Utiliser au début de chaque session de code, avec un numéro d'issue, ou sans pour choisir la prochaine.
disable-model-invocation: true
---

# /task-start [n° | description]

Lance les commandes comme le dit `CLAUDE.md` (« Environnement »). Le jalon en cours est nommé dans `CLAUDE.md` (« Le quoi faire maintenant »).

1. **Choisir l'issue**
   - **Avec un numéro** : c'est elle.
   - **Sans rien** : liste les issues ouvertes du jalon en cours (`gh issue list --milestone "<jalon>" --state open`), sans les `idea`, et garde celles assignées à l'utilisateur (`--assignee @me`) ou sans assigné : celles d'un autre membre ne sont pas les siennes. Propose **la** suivante (dépendances mergées, ordre des numéros, celle qui en débloque le plus) et attends la confirmation.
   - **Avec une description mais sans issue** : rédige l'issue selon les seules étapes de rédaction de `/issue` (1 à 3 de `.claude/skills/issue/SKILL.md`), montre-la, et crée-la après accord, comme à son étape 4. L'étape 2 ci-dessous la rattache au jalon en cours.
2. **Rattacher au jalon** : si l'issue n'est pas dans le jalon en cours, `gh issue edit <n°> --milestone "<jalon>"`. Une issue `idea` ne se traite pas telle quelle : propose d'abord de la transformer (nouveau titre, critères, label).
3. **Partir de `main` à jour** : `git status` propre (sinon arrête-toi et dis ce qui traîne), puis `git switch main && git pull --prune`. En session cloud, reste sur la branche imposée (`claude/…`) : `git fetch origin main && git merge --ff-only origin/main` (si elle a déjà des commits, arrête-toi et dis-le). Supprime les branches locales dont la PR est mergée (`git branch -vv` les marque `[gone]`).
4. **Lire l'issue** (`gh issue view <n°> --comments`) et les docs qu'elle cite (`docs/`, `docs/adr/`). Si elle dépend d'une issue encore ouverte (« Dépend de #n »), dis-le et arrête-toi.
5. **Branche** : en session cloud, garde la branche imposée par la session (`claude/…`), mise à jour à l'étape 3, et note que le premier commit devra porter `Closes #<n°>` (c'est là que le hook et `/task-ship` lisent l'issue) ; passe à l'étape 6. Sinon, `git switch -c <type>/<n°>-<slug>`, avec un type de commitlint (`tools/commitlint/`) : `feat`, `fix`, `chore`, `docs`, `ci`, `test`, `refactor`. Une issue `product` prend `docs`. Si l'issue a une ligne **Type** (issues créées par `/issue`), c'est elle. Le slug est en anglais et en kebab-case.
6. **Issue `product`** (question produit ou de stack à trancher) : pas de plan de code. Lance `/grilling` sur la question de l'issue, avec les règles « Séance de décision » de `CLAUDE.md` (rien de tranché à la place de l'utilisateur, point d'étape sur l'issue après chaque série). Une fois la réponse tranchée, propose le texte à écrire dans le doc concerné de `docs/` (ou un ADR) et attends le feu vert. Une fois le doc écrit, l'utilisateur tape `/task-ship` pour livrer : n'ouvre pas la PR toi-même.
7. **Plan** : fichiers touchés, étapes, tests prévus, comment on vérifiera (navigateur, supports régénérés, CI). Rappelle le périmètre : ce qui est **hors** de l'issue sera parqué avec `/idea`.
8. Attends le feu vert avant de coder. À la fin du travail, c'est `/task-ship` qui vérifie, livre et ouvre ou met à jour la PR.
