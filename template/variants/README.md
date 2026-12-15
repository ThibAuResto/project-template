# {{PROJECT_TITLE}}

{{PROJECT_PITCH}}

## Démarrer
- Ouvrir le dossier dans son **dev container** (`.devcontainer/`) : les outils sont prêts, rien à installer.
- Lire [CLAUDE.md](CLAUDE.md) (instructions de Claude Code) et [docs/](docs/) (la référence produit).
- Avant une PR : `tools/ci/local-checks.sh "<titre de la PR>"`.

## Structure
| Dossier | Contenu |
|---|---|
| `docs/` | produit, architecture, modèle de données, glossaire, équipe ; `adr/` pour les décisions techniques ; `deliverables/` pour les supports envoyés |
| `packages/design/` | direction artistique (`current.css`, `directions/`), kits de documents et de slides, maquette |
| `tools/` | hooks, CI locale, commitlint, motifs de secrets, script du modèle de projet |
| `.claude/` | méthode, skills, sous-agents et réglages de Claude Code |

## Modèle de projet
Ce dépôt vient d’un modèle de projet (son dépôt est indiqué dans `.template-answers.yml`). Sa version est dans `.template-version`, les réponses données au démarrage dans `.template-answers.yml`. Pour le mettre à jour : skill `/bootstrap` (« /bootstrap mets à jour depuis le modèle »).
