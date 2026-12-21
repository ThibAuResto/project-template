# {{PROJECT_TITLE}}

{{PROJECT_PITCH}}

## Démarrer
- Ouvrir le dossier dans son **dev container** (`.devcontainer/`) : les outils sont prêts, rien à installer.
- Lire [AGENTS.md](AGENTS.md) (instructions des agents, Claude Code et Codex) et [docs/](docs/) (la référence produit).
- Avant une PR : `tools/ci/local-checks.sh "<titre de la PR>"`.

## Claude Code ou Codex
Même méthode, mêmes skills, mêmes gardes : on passe de l’un à l’autre sans rien changer. Un skill s’appelle `/nom` dans Claude Code et `$nom` dans Codex. Codex est **expérimental** : pas encore essayé en conditions réelles avec ce modèle. La première fois, sur chaque machine, ouvrir `codex` dans le projet, approuver le dossier, puis ses hooks (`/hooks`) : sans cela, Codex ignore les gardes sans le dire.

## Structure
| Dossier | Contenu |
|---|---|
| `docs/` | produit, architecture, modèle de données, glossaire, équipe ; `adr/` pour les décisions techniques ; `deliverables/` pour les supports envoyés |
| `packages/design/` | direction artistique (`current.css`, `directions/`), kits de documents et de slides, maquette |
| `tools/` | hooks, CI locale, commitlint, motifs de secrets, script du modèle de projet |
| `.agents/` | skills, communs à Claude Code et Codex |
| `.claude/`, `.codex/` | méthode, sous-agents, gardes et réglages de chaque outil |

## Modèle de projet
Ce dépôt vient d’un modèle de projet (son dépôt est indiqué dans `.template-answers.yml`). Sa version est dans `.template-version`, les réponses données au démarrage dans `.template-answers.yml`. Pour le mettre à jour : skill `/bootstrap` (« /bootstrap mets à jour depuis le modèle »).
