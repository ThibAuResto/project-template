---
name: adr
description: Écrit un ADR du projet dans docs/adr/ — numéro suivant, nom de fichier en anglais, modèle docs/adr/template.md, statut Proposed, liens mis à jour, ancien ADR passé en Superseded. À utiliser quand une décision technique est tranchée et doit être écrite, ou quand une décision acceptée change.
---

# /adr [sujet]

Écrit une décision **déjà tranchée**. Pour trancher un choix technique structurant, c'est `/engineering:architecture` d'abord ; pour une question produit ou de stack ouverte, `/grilling`. Les règles viennent de [docs/05-team.md](../../../docs/05-team.md) (« Cycle d'un ADR ») et du modèle [docs/adr/template.md](../../../docs/adr/template.md) ; elles priment sur tout autre format d'ADR (celui de `domain-modeling` compris).

1. **Le fond d'abord.** Il faut, tirés de la conversation, de l'issue ou des docs : le contexte, au moins deux options réellement envisagées avec leurs pour et contre, la décision et sa raison, et les conséquences. **N'invente rien** : s'il manque un élément, pose la question et attends. Si la décision n'est pas encore prise, arrête-toi et propose `/grilling`.
2. **Numéro** : le plus grand `NNNN` de `docs/adr/` plus un, sur 4 chiffres.
3. **Fichier** : `docs/adr/NNNN-<english-slug>.md`, slug court en anglais et en kebab-case.
4. **Contenu** : copie le modèle, puis remplis :
   - `Status: Proposed` (toujours, à la création : c'est l'auteur qui le passe en `Accepted` ou `Rejected` après relecture) ;
   - `Date` : aujourd'hui, `YYYY-MM-DD` ;
   - `Author` : le pseudo GitHub de l'utilisateur (`gh api user --jq .login`, lancé comme le dit `CLAUDE.md`, « Environnement ») ;
   - `Domain` : le domaine de la décision, d’après les rôles de `docs/05-team.md` ;
   - les quatre sections du modèle, en français, courtes. Valeurs techniques et statuts en anglais.
5. **Une décision acceptée change** : on n'écrit pas par-dessus. Nouvel ADR, et l'ancien passe à `Status: Superseded by NNNN` (seule ligne modifiée dans l'ancien). Un ADR rejeté reste dans le dépôt.
6. **Liens** : mets à jour ce qui cite la décision, dans la même PR : le doc de `docs/` concerné, la section « Statut » de `CLAUDE.md` et le `README.md` si l'ADR change la stack ou la structure, et l'issue (`Closes #n` dans la PR).
7. **Relecture** : un ADR est relu comme le dit `docs/05-team.md` (« Cycle d’un ADR »). Rappelle-le en une ligne, avec ce qui suit : après la relecture, l'auteur passe l'ADR en `Accepted` (ou `Rejected`) dans sa PR, avant le merge. La livraison passe par `/task-ship` (branche `docs/<n°>-…` pour une issue `product`).
