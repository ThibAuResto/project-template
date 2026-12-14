---
name: issue
description: Crée une issue GitHub du projet prête à prendre (titre, constat, à faire, critères d'acceptation, label, jalon, assigné) à partir d'une description, sans la commencer. À utiliser quand l'utilisateur demande une tâche pour le backlog. Ce qui surgit en cours de session, hors de l'issue en cours, passe par `/idea`.
---

# /issue [type] <description>

**But** : une issue que n'importe qui peut prendre sans revenir vers l'auteur. On crée, on ne commence pas : ni branche, ni code. **Preuve** : le lien, le label, le jalon et l'assigné, en une ligne ; pour la commencer, `/task-start <n°>`.

## Ce que contient l'issue
En français, avec le vocabulaire de [docs/04-glossary.md](../../../docs/04-glossary.md) :
- un titre d'une ligne ;
- une ligne **Type** : le type de commit (`feat`, `fix`, `chore`, `ci`, `docs`, `test`, `refactor`) ; `/task-start` en tire le préfixe de branche ;
- **Constat** : pourquoi, en 1 à 3 lignes, avec sa source (doc, ADR, issue) ;
- **À faire** : ce qui change, sans plan de code ;
- **Critères d'acceptation** : des cases à cocher vérifiables ; une dépendance s'écrit « Dépend de #n » (`/task-start` s'y arrête).

Trop vague pour écrire des critères : une question d'abord. Une tâche qui contredit une décision des docs ou d'un ADR devient une issue `product` (type `docs`) : on ne change pas une décision en passant.

## Conventions
- **Label** : `enhancement` (feat, chore, ci, test, refactor), `bug` (fix), `documentation` (docs), `product` (question produit ou de stack à trancher). Un premier mot de la description qui est un de ces types le fixe ; sinon, déduis-le.
- **Jalon** : celui en cours (`CLAUDE.md`) si la tâche le sert ou débloque une de ses issues ; sinon aucun.
- **Assigné** : seulement si la description nomme un membre ; son identifiant GitHub est dans [docs/05-team.md](../../../docs/05-team.md). GitHub refuse toute la création (422) pour un assigné qui n'est pas collaborateur : recrée sans assigné et dis-le. S'il crée l'issue en vidant `assignees`, ne recrée pas (doublon) : dis-le.
- `/task-start` reprend la rédaction et montre l'issue avant de la créer.
