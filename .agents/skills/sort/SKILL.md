---
name: sort
description: Trie les issues `idea` ouvertes (transformer, garder, fermer) selon les choix de l'utilisateur. À lancer chaque semaine ; ne code rien.
disable-model-invocation: true
---

# /sort

**But** : un tri de 10 minutes par semaine des issues `idea` ouvertes. Tu proposes ; {{TRIAGE_OWNER}} décide ([docs/05-team.md](../../../docs/05-team.md)). Tu ne codes rien, même une idée « rapide ». **Preuve** : un bilan en 3 lignes (transformées, gardées, fermées) et l'issue du jalon en cours qui débloque le plus, avec `/task-start <n°>`.

Lis les 10 plus anciennes au plus (dis-le s'il en reste), avec leurs commentaires, et présente un seul tableau : n°, titre, proposition, raison en une phrase. Propose de **transformer** une idée qui sert le jalon en cours ou en débloque une issue (avec titre, label `enhancement`, `bug`, `product` ou `documentation`, critères d'acceptation et jalon), de la **garder** si elle vaut quelque chose mais pas maintenant (hors MVP, après un jalon), de la **fermer** si elle est déjà faite, en doublon, contraire à une décision (cite où) ou hors du produit. Appuie chaque proposition sur la référence produit (`README.md`, `docs/`, ADR) et les « Règles du projet » de `AGENTS.md` ; une idée qui les remet en cause devient une issue `product`.

N'applique que ce que l'utilisateur a validé (d'un mot pour tout, ou ligne par ligne). Une issue transformée prend le titre, le corps (avec ses critères), le label et le jalon validés, et perd le label `idea` (ses autres labels restent). Une issue fermée reçoit sa raison en commentaire, et `state_reason` `not_planned`, ou `completed` avec le lien vers la PR si elle est déjà faite.
