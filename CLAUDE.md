# {{PROJECT_TITLE}} — instructions pour Claude

{{PROJECT_PITCH}}
- **Le quoi** : [README.md](README.md) et les fichiers Markdown de [docs/](docs/), la référence produit ([docs/01-product.md](docs/01-product.md) : vision, cible, MVP et hors MVP). **Le vocabulaire suit [docs/04-glossary.md](docs/04-glossary.md)**. Ne rediscute pas une décision qui y est prise. **[docs/deliverables/](docs/deliverables/) n'en fait pas partie** : ce sont les supports envoyés (brief, pitch…), qui découlent de la référence ; en cas d'écart, la référence fait foi.
- **Le pourquoi technique** : [docs/adr/](docs/adr/), les ADR (modèle : [docs/adr/template.md](docs/adr/template.md)).
- **L'équipe** : [docs/05-team.md](docs/05-team.md) (rôles, rythme, règles de décision et de relecture).
- **La direction artistique** : [packages/design/](packages/design/). **Pour changer de DA, on ne touche que [packages/design/current.css](packages/design/current.css)** (skill `da`). Documents : kit [packages/design/kits/document/](packages/design/kits/document/) et skill `document` (HTML → PDF). Présentations : kit [packages/design/kits/slides/](packages/design/kits/slides/) et skill `presentation` (Marp → HTML, jamais de pptx ni de PDF).
- **Le quoi faire maintenant** : les issues GitHub du milestone en cours, **{{CURRENT_MILESTONE}}** (`gh api "repos/{owner}/{repo}/issues?milestone=<n°>&state=open&per_page=100" --paginate`, n° via `gh api repos/{owner}/{repo}/milestones`). C'est le seul endroit qui nomme le jalon en cours : au changement de jalon, on ne modifie que cette ligne.

## Méthode
La méthode commune (langue, environnement, garde-fou, règles de travail, skills) vient du modèle de projet et se met à jour avec lui : **ne modifie pas ces fichiers**, ce qui est propre au projet va dans ce fichier-ci.

@.claude/method.md
@.claude/web.md
@.claude/privacy.md

## Statut
Démarrage. Produit à définir d'abord (`docs/01-product.md`, issue `product`, `/grilling`), puis la stack (ADR et `add-language`).

## Commandes
<!-- Ajoutées par add-language quand un langage arrive : install, tout vérifier, par morceau, dev. -->
- avant une PR : `tools/ci/local-checks.sh "<titre>"`, après un `git fetch origin main`.

## Règles du projet (non négociables)
<!-- Les règles que toute PR doit respecter (légales, produit, sécurité). Le sous-agent rules-reviewer
     les vérifie quand cette section n'est pas vide. Exemples : « aucun texte utilisateur en dur (i18n) »,
     « l'analyse est une fonction pure et testée », « jamais de donnée de santé dans les journaux ». -->

## Limites connues
<!-- Les contraintes de la plateforme découvertes en route (proxy, licence, quota, outil indisponible),
     pour ne pas les redécouvrir à chaque session. -->
- CodeQL n'est pas utilisable sur un dépôt privé sans licence GitHub Advanced Security : Semgrep et Trivy le remplacent (`security.yml`).
- Sur un dépôt privé, les *required reviewers* d'un Environment GitHub demandent GitHub Enterprise (et les Environments, Pro ou Team) : `promote.yml` réserve la production aux admins du dépôt par un contrôle dans le workflow.
- En session cloud, le proxy refuse les réglages du dépôt et la création du ruleset `protect-main` : `tools/template/setup-repo.sh` les liste comme étapes à faire dans l'interface web de GitHub.
- En session cloud, pas de dev container : `dockerd` se lance (`nohup dockerd &`), mais le proxy refuse `pkg-containers.githubusercontent.com` (fichiers des images GHCR) et `dl.google.com` (Chrome), et les `RUN` d'un build n'ont pas le proxy (apt échoue). On y lance les vérifications directement ; l'image est construite en CI (`devcontainer.yml`).
