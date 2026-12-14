---
paths:
  - ".github/workflows/**"
---
# Écrire un workflow GitHub Actions

- Actions épinglées par SHA (Dependabot les met à jour).
- Chaque workflow part de `permissions: {}` ; chaque job déclare ses droits.
- `persist-credentials: false` sur chaque `actions/checkout`.
- Un langage du projet a son propre `ci-<langage>.yml` (skill `add-language`) ; une vérification obligatoire s'ajoute au ruleset `protect-main` dans GitHub (skill `add-language`, « Vérification obligatoire »), pas à `tools/template/protect-main.json` : ce fichier du modèle ne sert qu'au premier import du ruleset.
- Versions d'outils : bun et uv se lisent dans le `Dockerfile` (`tools/ci/pinned-version.sh`) ; pour les autres, `tools/ci/check-versions.sh` vérifie que le `Dockerfile` et les workflows concordent.
