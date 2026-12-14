---
paths:
  - ".github/workflows/**"
---
# Écrire un workflow GitHub Actions

- Actions épinglées par SHA (Dependabot les met à jour).
- Chaque workflow part de `permissions: {}` ; chaque job déclare ses droits.
- `persist-credentials: false` sur chaque `actions/checkout`.
- Un langage du projet a son propre `ci-<langage>.yml` (skill `add-language`) ; une vérification obligatoire s'ajoute au ruleset `protect-main` dans GitHub (skill `add-language`, « Vérification obligatoire »), pas à `tools/template/protect-main.json` : ce fichier du modèle ne sert qu'au premier import du ruleset.
- Versions d'outils : celles du dev container se lisent dans le `Dockerfile`, jamais recopiées (`tools/ci/pinned-version.sh` ; shellcheck, actionlint et Trivy s'installent avec `tools/ci/install-tool.sh`).
