# Données personnelles (option du modèle : HAS_PERSONAL_DATA)

Ce fichier vient du modèle de projet et se met à jour avec lui : **ne le modifie pas dans le projet**. Il n'existe que si le projet traite des données personnelles ; `CLAUDE.md` l'importe.

## Règles
- **RGPD par défaut** : minimisation des données, base légale ou consentement explicite et séparé quand il le faut, droit d'accès, de rectification et de suppression, durée de conservation définie pour chaque donnée (sauvegardes et journaux compris).
- **Le registre fait foi** : [docs/07-privacy.md](../docs/07-privacy.md) (traitements, durées, droits, sous-traitants, analyse d'impact). Toute nouvelle donnée stockée, tout nouveau sous-traitant ou toute nouvelle durée passe par ce document, dans la même PR.
- **Jamais de donnée personnelle** dans les journaux, les rapports d'erreur, les fixtures de test, les issues ou les captures : des données fictives à la place.
- **Mineurs, données de santé ou autres données sensibles** : à signaler dès le plan ; ils demandent une analyse d'impact (AIPD) et souvent un consentement particulier.

## Outils
- `gdpr-data-handling` pour les comptes, le consentement, l'export, la suppression et la rétention.
- Une règle RGPD propre au projet s'écrit dans « Règles du projet » de `CLAUDE.md` : le sous-agent `rules-reviewer` la vérifie alors dans les PR qui touchent l'app ou ses textes.
