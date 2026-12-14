---
name: sort
description: Tri hebdomadaire des issues `idea` du projet (10 minutes) — pour chacune, propose de la transformer en vraie issue, de la garder ou de la fermer, attend les choix, puis les applique. Ne code rien.
disable-model-invocation: true
---

# /sort

**But** : un tri de 10 minutes par semaine des issues `idea` ouvertes. Tu proposes ; {{TRIAGE_OWNER}} décide ([docs/05-team.md](../../../docs/05-team.md)). **Tu ne codes rien**, même une idée « rapide ». **Preuve** : un bilan en 3 lignes (transformées, gardées, fermées) et l'issue du jalon en cours qui débloque le plus, avec `/task-start <n°>`.

## Proposer
Les 10 plus anciennes au plus (dis-le s'il en reste), lues avec leurs commentaires. Un seul tableau : n°, titre, proposition, raison en une phrase.
- **Transformer** : elle sert le jalon en cours ou en débloque une issue. Propose titre, label (`enhancement`, `bug`, `product`, `documentation`), critères d'acceptation et jalon.
- **Garder** : elle vaut quelque chose, mais pas maintenant (hors MVP, après un jalon). Elle reste `idea`.
- **Fermer** : déjà faite, en doublon, contraire à une décision (cite où) ou hors du produit.

Chaque proposition s'appuie sur la référence produit (`README.md`, `docs/`, ADR) et les « Règles du projet » de `CLAUDE.md` ; une idée qui les remet en cause devient une issue `product`.

## Appliquer
Seulement ce que l'utilisateur a validé (d'un mot pour tout, ou ligne par ligne). Une issue transformée prend le titre, le corps (avec ses critères), le label et le jalon validés, et perd le label `idea` (ses autres labels restent). Une issue fermée reçoit sa raison en commentaire, et `state_reason` `not_planned`, ou `completed` avec le lien vers la PR si elle est déjà faite.
