# Données personnelles (option du modèle : HAS_PERSONAL_DATA)

Ce fichier vient du modèle de projet et se met à jour avec lui : **ne le modifie pas dans le projet** (une règle `deny` de `.claude/settings.json` le refuse), parce qu’une retouche locale serait écrasée à la mise à jour ; un changement se demande au modèle par une issue. Chaque règle dit sa raison, pour que `/model-review` juge si elle sert encore. Il n'existe que si le projet traite des données personnelles ; `CLAUDE.md` l'importe.

## Règles
- **RGPD par défaut** : minimisation des données, base légale ou consentement explicite et séparé quand il le faut, droit d'accès, de rectification et de suppression, durée de conservation définie pour chaque donnée (sauvegardes et journaux compris), parce que c’est la loi et que ce qu’on ne stocke pas ne peut ni fuir ni être réclamé.
- **Le registre fait foi** : [docs/07-privacy.md](../docs/07-privacy.md) (traitements, durées, droits, sous-traitants, analyse d'impact). Toute nouvelle donnée stockée, tout nouveau sous-traitant ou toute nouvelle durée passe par ce document, dans la même PR, parce qu’un registre en retard sur le code ne prouve plus rien.
- **Jamais de donnée personnelle** dans les journaux, les rapports d'erreur, les fixtures de test, les issues ou les captures : des données fictives à la place, parce que ces endroits se copient et se partagent bien au-delà de la base protégée.
- **Mineurs, données de santé ou autres données sensibles** : à signaler dès le plan ; ils demandent une analyse d'impact (AIPD) et souvent un consentement particulier, parce que le risque pour la personne est plus grand et que la loi l’encadre plus strictement.

## Outils
- `gdpr-data-handling` pour les comptes, le consentement, l'export, la suppression et la rétention.
- Une règle RGPD propre au projet s'écrit dans « Règles du projet » de `CLAUDE.md` : le sous-agent `rules-reviewer` la vérifie alors à la relecture des PR (`/task-ship`), parce qu’une règle écrite ailleurs ne serait pas relue.
