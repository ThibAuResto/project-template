# Modèle de projet

Point de départ des projets de l'équipe : la méthode de travail avec Claude Code (une issue = une branche = une PR, plan d'abord, `/idea` pour le hors-sujet), les skills et sous-agents, les hooks, la CI générique et ses vérifications de sécurité, le dev container, la direction artistique et les kits de documents et de présentations. **Aucun langage n'est livré** : chacun arrive avec le skill `add-language`, une fois la stack décidée.

Le modèle se **suit** : un projet garde sa version (`.template-version`) et peut se mettre à jour plus tard, fichier par fichier, sans perdre ses modifications.

## Démarrer un projet

1. Installer le skill `bootstrap` une fois sur son poste (il vit dans ce dépôt) :
   ```sh
   git clone https://github.com/<owner>/<ce-dépôt>.git /tmp/project-template
   mkdir -p ~/.claude/skills && cp -r /tmp/project-template/.claude/skills/bootstrap ~/.claude/skills/
   ```
2. Créer le dépôt GitHub du projet (privé, vide, sans README), le cloner, l'ouvrir avec Claude Code.
3. Dire : « nouveau projet depuis le modèle `<owner>/<ce-dépôt>` ». Le skill pose toutes les questions en un tableau, rend le modèle, pousse le premier commit sur `main` et configure le dépôt (`tools/template/setup-repo.sh`).

Le même skill **convertit** un projet existant (« passe ce dépôt au modèle ») et **met à jour** un projet (« mets à jour depuis le modèle ») : voir [.claude/skills/bootstrap/SKILL.md](.claude/skills/bootstrap/SKILL.md).

## Paramètres

Demandés au démarrage, gardés dans `.template-answers.yml` du projet, remplacés partout où le modèle écrit `{{NOM}}`.

| Paramètre | Contenu | Exemple |
|---|---|---|
| `PROJECT_SLUG` | nom technique, kebab-case (paquet, dev container) | `run-coach` |
| `PROJECT_TITLE` | nom affiché | `Run Coach` |
| `PROJECT_PITCH` | une phrase : pour qui, pour quoi | `Des plans de course adaptés à chaque coureur.` |
| `GITHUB_OWNER` | compte ou organisation du dépôt | `my-team` |
| `GITHUB_REPO` | nom du dépôt | `run-coach` |
| `CURRENT_MILESTONE` | premier jalon GitHub | `Phase 1 — cadrage` |
| `TEAM_MEMBERS` | lignes de tableau Markdown, une par membre | `\| @alice \| produit \|` |
| `TRIAGE_OWNER` | qui tranche le tri des idées | `@alice` |
| `LEGAL_NOTICE` | mention légale des documents et slides, vide si aucune | |
| `LICENSE` | `none`, `MIT` ou `Apache-2.0` | `none` |

| Option | Si oui |
|---|---|
| `HAS_WEB_FRONT` | `.claude/web.md` (plateforme d'abord, support navigateur), `modern-web-guidance` et son hook, `playwright-cli`, `emil-design-eng` (les autres skills d'Emil s'installent au besoin), `.claude/launch.json` |
| `HAS_PERSONAL_DATA` | `.claude/privacy.md`, `gdpr-data-handling`, `docs/07-privacy.md` |
| `HAS_TEAM` | `docs/05-team.md` version équipe (sinon version solo), synthèse hebdo (`tools/claude/weekly-summary.md`) |

## Comment ça marche

- [template/manifest.yml](template/manifest.yml) liste ce qui est copié et comment c'est suivi : `managed` (mis à jour tant que le projet ne l'a pas modifié ; sinon conflit montré en diff), `seed` (écrit une fois, au projet ensuite). Ce qui n'y est pas n'est jamais touché.
- [tools/template/render.ts](tools/template/render.ts) fait le rendu et la comparaison à trois (`bun tools/template/render.ts sync|check`). Tests : `bun test tools/template/`.
- Les versions sont des **tags semver** (`v0.1.0`…). Un changement qui demande une action au projet est marqué cassant dans son commit (`feat!:` ou `BREAKING CHANGE:`) : la mise à jour l'annonce en premier.

## Faire évoluer le modèle

Même méthode que dans les projets : issue, branche, PR vers `main`, squash. Avant la PR : `tools/ci/local-checks.sh "<titre>"` et `template/test/selftest.sh` (rendu toutes options puis aucune, hooks, commitlint ; lancé aussi par la CI, workflow `Modèle`). Une fois mergé, un tag publie la version.

Le `CLAUDE.md` de ce dépôt est le seed des projets : ses `{{…}}` y restent. Les instructions propres au modèle (jalon en cours, commandes, limites connues) sont dans [.claude/rules/template-repo.md](.claude/rules/template-repo.md), que Claude Code charge au démarrage et que le manifeste ne liste pas : elles ne partent dans aucun projet.

Ce qui reste propre à ce dépôt et n'est jamais copié : ce README, `template/` (manifeste, variantes, licences, auto-test), `.github/workflows/template.yml`, `.claude/rules/template-repo.md`, `docs/adr/0003-promotion-by-tag.md`.
