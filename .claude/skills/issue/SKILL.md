---
name: issue
description: Crée une issue GitHub prête à prendre, sans la commencer. À utiliser pour ajouter une tâche au backlog ; une idée en cours de route, c'est `/idea`.
argument-hint: "[type] <description>"
---

# /issue [type] <description>

**But** : une issue que n'importe qui peut prendre sans revenir vers l'auteur. On crée, on ne commence pas : ni branche, ni code. **Preuve** : le lien, le label, le jalon et l'assigné, en une ligne ; pour la commencer, `/task-start <n°>`.

Écris l'issue en français, avec le vocabulaire de [docs/04-glossary.md](../../../docs/04-glossary.md) : un titre d'une ligne, une ligne **Type** (le type de commit, dont `/task-start` tire le préfixe de branche), puis `## Constat` (pourquoi, en 1 à 3 lignes, avec sa source : doc, ADR, issue), `## À faire` (ce qui change, sans plan de code) et `## Critères d'acceptation` (des cases à cocher vérifiables ; une dépendance s'écrit « Dépend de #n », `/task-start` s'y arrête).

Trop vague pour écrire des critères : pose une question d'abord. Une tâche qui contredit une décision des docs ou d'un ADR devient une issue `product` (type `docs`) : on ne change pas une décision en passant.

Le label est `enhancement` (feat, chore, ci, test, refactor), `bug` (fix), `documentation` (docs) ou `product` (question produit ou de stack à trancher). Si le premier mot de la description est un de ces labels ou types, il les fixe et se retire de la description ; sinon, déduis-les. Le jalon est celui en cours (`CLAUDE.md`) si la tâche le sert ou débloque une de ses issues, sinon aucun. L'assigné n'existe que si la description nomme un membre, dont l'identifiant GitHub est dans [docs/05-team.md](../../../docs/05-team.md). GitHub refuse toute la création (422) pour un assigné qui n'est pas collaborateur : recrée sans assigné et dis-le. S'il crée l'issue en vidant `assignees`, ne recrée pas (doublon) : dis-le.
