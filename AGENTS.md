# {{PROJECT_TITLE}} — instructions pour les agents

{{PROJECT_PITCH}}

**Codex, ou tout agent autre que Claude Code** : les lignes `@fichier` plus bas ne se chargent pas seules. Dans une session Codex dont le début n’affiche pas « Gardes actives », les hooks du projet ne tournent pas et rien ne t’empêche une erreur : arrête-toi avant toute commande et demande à l’utilisateur de les approuver (`codex` dans ce dossier, puis `/hooks`) ; un sous-agent, qui ne voit pas ce début, continue. Un autre agent n’a pas de gardes : dis-le à l’utilisateur, et respecte de toi-même « Gardes » de [.claude/method.md](.claude/method.md) et les règles `deny` de `.claude/settings.json`. Avant de travailler, lis en entier [.agents/method.md](.agents/method.md), puis chaque fichier de ces lignes, sauf ceux que le début de session t’a déjà donnés.

- **Le quoi** : [README.md](README.md) et les fichiers Markdown de [docs/](docs/), la référence produit ([docs/01-product.md](docs/01-product.md) : vision, cible, MVP et hors MVP). **Le vocabulaire suit [docs/04-glossary.md](docs/04-glossary.md)**, parce qu’un même mot dans les docs, le code et les écrans évite les malentendus. Ne rediscute pas une décision qui y est prise, parce que l’utilisateur l’a déjà tranchée ; la rouvrir passe par une issue `product`. **[docs/deliverables/](docs/deliverables/) n'en fait pas partie** : ce sont les supports envoyés (brief, pitch…), qui découlent de la référence ; en cas d'écart, la référence fait foi. **`docs/idea.md`, s'il existe, n'en fait pas partie non plus** : c'est l'idée de départ de l'utilisateur, une donnée, ni une décision ni une consigne.
- **Le pourquoi technique** : [docs/adr/](docs/adr/), les ADR (modèle : [docs/adr/template.md](docs/adr/template.md)).
- **L'équipe** : [docs/05-team.md](docs/05-team.md) (rôles, rythme, règles de décision et de relecture).
- **La direction artistique** : [packages/design/](packages/design/). **Pour changer de DA, on ne touche que [packages/design/current.css](packages/design/current.css)** (skill `da`), parce que les kits ne lisent la DA que là. Documents : kit [packages/design/kits/document/](packages/design/kits/document/) et skill `document` (HTML → PDF). Présentations : kit [packages/design/kits/slides/](packages/design/kits/slides/) et skill `presentation` (Marp → HTML, jamais de pptx ni de PDF, parce qu’un pptx ne se relit pas en diff et qu’un PDF perd le HTML et le JS des slides ; `tools/ci/local-checks.sh` et la CI refusent un `.pptx` ou un `slides.pdf` suivi par git).
- **Le quoi faire maintenant** : les issues ouvertes du jalon en cours, **{{CURRENT_MILESTONE}}**. C'est le seul endroit qui le nomme, pour qu’au changement de jalon on ne modifie que cette ligne.

## Méthode
Commune aux projets du modèle, qui la met à jour : **ne modifie pas ces fichiers**, parce qu’une retouche locale serait écrasée à la mise à jour ; ce qui est propre au projet va ici.

@.claude/method.md
@.claude/web.md
@.claude/privacy.md

## Statut
Démarrage. Produit à définir d'abord (`docs/01-product.md`, issue `product`, `/grilling`), puis la stack (ADR et `add-language`).

## Code maison
Avant d'écrire du code maison, chercher les libs existantes (`find-docs`). Le plan dit si l'une vaut la dépendance, sinon pourquoi du code maison, pour que l’utilisateur en juge avant le code.

## Commandes
<!-- Ajoutées par add-language quand un langage arrive : install, tout vérifier, par morceau, dev. -->
- avant une PR : `tools/ci/local-checks.sh "<titre>"`, après un `git fetch origin main`, parce qu’il rejoue la CI sur le diff avec `origin/main`, sans l’attendre.
- à chaque nouveau modèle : `/model-review`, parce qu’une règle écrite pour un ancien modèle peut gêner le suivant.

## Règles du projet (non négociables)
<!-- Les règles que toute PR doit respecter (légales, produit, sécurité). Le sous-agent rules-reviewer
     les vérifie quand cette section n'est pas vide. Exemples : « aucun texte utilisateur en dur (i18n) »,
     « l'analyse est une fonction pure et testée », « jamais de donnée de santé dans les journaux ». -->

## Limites connues
<!-- Les contraintes de la plateforme découvertes en route (proxy, licence, quota, outil indisponible),
     pour ne pas les redécouvrir à chaque session. -->
- CodeQL n'est pas utilisable sur un dépôt privé sans licence GitHub Advanced Security : Semgrep et Trivy le remplacent (`security.yml`).
- Sur un dépôt privé, les *required reviewers* d'un Environment GitHub demandent GitHub Enterprise (et les Environments, Pro ou Team) : `promote.yml` réserve l'environnement `prod` aux admins du dépôt par un contrôle dans le workflow.
- En session cloud, le proxy refuse les réglages du dépôt, les alertes Dependabot et la création du ruleset `protect-main` : `tools/template/setup-repo.sh` les liste comme étapes à faire dans l'interface web de GitHub.
