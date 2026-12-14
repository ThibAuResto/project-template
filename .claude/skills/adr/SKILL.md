---
name: adr
description: Écrit un ADR du projet dans docs/adr/ — numéro suivant, nom de fichier en anglais, modèle docs/adr/template.md, statut Proposed, liens mis à jour, ancien ADR passé en Superseded. À utiliser quand une décision technique est tranchée et doit être écrite, ou quand une décision acceptée change.
---

# /adr [sujet]

**But** : écrire une décision **déjà tranchée**, pour qu'on sache plus tard pourquoi. Pas encore tranchée : `/engineering:architecture` pour un choix technique structurant, `/grilling` pour une question produit ou de stack. **Preuve** : l'ADR au statut `Proposed`, et tout ce qui cite la décision mis à jour dans la même PR.

## Le fond
Tiré de la conversation, de l'issue ou des docs, **jamais inventé** : le contexte, au moins deux options réellement envisagées avec leurs pour et contre, la décision et sa raison, les conséquences. S'il en manque un, demande.

## Conventions
[docs/adr/template.md](../../../docs/adr/template.md) et « Cycle d'un ADR » de [docs/05-team.md](../../../docs/05-team.md) priment sur tout autre format (celui de `domain-modeling` compris).
- Fichier `docs/adr/NNNN-<english-slug>.md` : numéro suivant sur 4 chiffres, slug court en kebab-case.
- `Status: Proposed` à la création : après relecture, l'auteur le passe en `Accepted` (ou `Rejected`) dans sa PR, avant le merge. `Date` au format `YYYY-MM-DD`, `Author` : le login GitHub de l'utilisateur, `Domain` : d'après les rôles de `docs/05-team.md`. Sections en français et courtes ; valeurs techniques et statuts en anglais.
- Une décision acceptée qui change : un nouvel ADR ; l'ancien ne change que d'une ligne, `Status: Superseded by NNNN`. Un ADR rejeté reste dans le dépôt.
- Liens dans la même PR : le doc de `docs/` concerné, et la section « Statut » de `CLAUDE.md` et le `README.md` si la stack ou la structure change.
