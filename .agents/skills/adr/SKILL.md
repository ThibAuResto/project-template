---
name: adr
description: Écrit un ADR dans `docs/adr/`. À utiliser quand une décision technique est tranchée, ou qu'une décision acceptée change.
argument-hint: "[sujet]"
---

# /adr [sujet]

**But** : écrire une décision déjà tranchée, pour qu'on sache plus tard pourquoi. Pas encore tranchée : `/engineering:architecture` pour un choix technique structurant, `/grilling` pour une question produit ou de stack. **Preuve** : l'ADR au statut `Proposed`, et tout ce qui cite la décision mis à jour dans la même PR.

Tire le fond de la conversation, de l'issue ou des docs, sans rien inventer : le contexte, au moins deux options réellement envisagées avec leurs pour et contre, la décision et sa raison, les conséquences. S'il en manque un, demande.

[docs/adr/template.md](../../../docs/adr/template.md) et « Cycle d'un ADR » de [docs/05-team.md](../../../docs/05-team.md) priment sur tout autre format, celui de `domain-modeling` compris. Le fichier est `docs/adr/NNNN-<english-slug>.md` (numéro suivant sur 4 chiffres, slug court en kebab-case). `Author` est le login GitHub de l'utilisateur et `Domain` vient des rôles de `docs/05-team.md`. Écris les sections en français, courtes ; valeurs techniques et statuts en anglais.

Une décision acceptée qui change donne un nouvel ADR, et l'ancien ne change que de sa ligne `Status`. Dans la même PR, mets à jour le doc de `docs/` concerné, et la section « Statut » de `AGENTS.md` et le `README.md` si la stack ou la structure change.
