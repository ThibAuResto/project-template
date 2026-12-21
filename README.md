# Modèle de projet

Point de départ des projets de l'équipe : la méthode de travail avec Claude Code ou Codex (une issue = une branche = une PR, plan d'abord, `/idea` pour le hors-sujet), les skills et sous-agents, les hooks, la CI générique et ses vérifications de sécurité, le dev container, la direction artistique et les kits de documents et de présentations. **Aucun langage n'est livré** : chacun arrive avec le skill `add-language`, une fois la stack décidée.

Le modèle se **suit** : un projet garde sa version (`.template-version`) et peut se mettre à jour plus tard, fichier par fichier, sans perdre ses modifications.

## Démarrer un projet

1. Installer le skill `bootstrap` une fois sur son poste (il vit dans ce dépôt) :
   ```sh
   git clone https://github.com/<owner>/<ce-dépôt>.git /tmp/project-template
   mkdir -p ~/.claude/skills && cp -r /tmp/project-template/.agents/skills/bootstrap ~/.claude/skills/
   ```
2. Créer le dépôt GitHub du projet (privé, vide, sans README), le cloner, l'ouvrir avec Claude Code.
3. Dire : « /bootstrap nouveau projet depuis le modèle `<owner>/<ce-dépôt>` ». Le skill pose toutes les questions en un tableau, rend le modèle, pousse le premier commit sur `main` et configure le dépôt (`tools/template/setup-repo.sh`).

Le même skill **convertit** un projet existant (« /bootstrap passe ce dépôt au modèle ») et **met à jour** un projet (« /bootstrap mets à jour depuis le modèle ») : voir [.agents/skills/bootstrap/SKILL.md](.agents/skills/bootstrap/SKILL.md). Un projet rendu avant #108 doit, en recevant `promote.yml`, adapter son `deploy.yml` (fichier du projet) et ses Environments GitHub ou secrets : `dev`, `recette` et `production` deviennent `intg`, `qlt` et `prod` (ADR 0003).

## Démarrer un projet en session cloud

Rien à installer : la session attache elle-même le modèle. Marche à suivre constatée en démarrant un vrai projet depuis `v0.3.0` (#38).

1. Créer sur GitHub le dépôt du projet, privé et **vide** : sans « Start with a template », sans README, sans `.gitignore` ni licence.
2. Donner à l'app GitHub Claude l'accès à ce dépôt.
3. Ouvrir une session cloud sur ce dépôt, avec l'environnement `project-template`.
4. Premier message : « Nouveau projet depuis le modèle ThibAuResto/project-template ». La session pose les questions en un tableau, puis rend le modèle et le vérifie.
5. Répondre oui à la question posée sous le tableau, l'accord explicite au push de `main` : en cloud, la session ne pousse d'elle-même que sur sa branche `claude/…`.
6. Elle lance `tools/template/setup-repo.sh`, qui crée les labels et le jalon. Le proxy refuse les réglages du dépôt, les alertes Dependabot et le ruleset : le script affiche les étapes manuelles et sort en erreur. La session reprend ces étapes dans son dernier message, puis s'arrête.

**À la main dans GitHub** (Settings du dépôt) :

1. General > Pull Requests : ne cocher que « Allow squash merging », avec comme message par défaut « Pull request title and description ». Cocher « Automatically delete head branches ».
2. Settings > Advanced Security : activer « Dependabot alerts », puis « Dependabot security updates » et « Dependabot malware alerts » (ce dernier n’a pas de point d’API connu : toujours à la main ; sans les deux premiers, `dependabot.yml` ne propose que des montées de version, jamais d’alerte de faille).
3. Vérifier les labels (`idea`, `product`, `bug`, `enhancement`, `documentation`) et le premier jalon.
4. Attendre que la CI de `main` ait tourné une fois : GitHub ne propose une vérification obligatoire qu'après avoir vu son job.
5. Télécharger le `tools/template/protect-main.json` **du projet** depuis GitHub (bouton « Raw »), puis Rules > Rulesets > New branch ruleset > Import, sans rien ajouter : il exige déjà Semgrep, mais ni Trivy ni `bun audit`, qui dépendent de bases externes (`template/DECISIONS.md`, #111). « Modèle (rendu et vérifications) » n'existe que dans le dépôt du modèle et bloquerait toutes les PR. Plus tard, quand `add-language` ajoute un langage, ajouter sa vérification au ruleset dans GitHub (skill `add-language`, « Vérification obligatoire »), pas au fichier.

**Ensuite** :

- Ouvrir une **nouvelle session** sur le projet : celle du bootstrap n'a chargé ni l'`AGENTS.md`, ni la méthode, ni les skills et les hooks du projet. Le produit passe avant la stack. Une idée déjà écrite en Markdown se donne à `/bootstrap` (fichier joint, chemin ou texte collé, sinon il la demande) : elle est enregistrée en `docs/idea.md`, et `/grilling` part de ce fichier si le premier message le cite (voir ci-dessous), comme d'un point de départ dont chaque point est confirmé par une question. Premier message : `/task-start Définir le produit : cible, problème, MVP et hors MVP dans docs/01-product.md` (avec une idée fournie : `/task-start Définir le produit à partir de docs/idea.md : …`). Dans #38, c'est une issue `product` de ce type, menée avec `/grilling`, qui a marché ; cette commande précise n'y a pas été tapée telle quelle.
- À la création de chaque conteneur de session (pas à la reprise d'une session), le script d'installation de l'environnement `project-template` active les hooks git, installe commitlint et les plugins dans **chaque** dépôt issu du modèle (voir ci-dessous). shellcheck, actionlint et Trivy ne s'y installent pas : en session cloud, `tools/ci/local-checks.sh` les télécharge à la version épinglée au premier lancement. Vérifié en lançant le script dans une session déjà ouverte, sur le modèle et sur un projet rendu ; **non vérifié dans une nouvelle session** sur un projet (état au 2026-12-15).

### Script d'installation de l'environnement cloud

Il vit dans les réglages de l'environnement (claude.ai, environnement `project-template`, « Setup script »), pas dans le dépôt : le recopier ici quand on le change. Il traite chaque dossier qui a `.githooks/` et `tools/commitlint/bun.lock`, le modèle compris, et ne fait jamais échouer le démarrage de la session. Il ne contient ni version ni liste de plugins : il lit `.claude/settings.json` de chaque dépôt (marketplaces à leur `ref`, plugins activés), et les versions des outils viennent du dépôt (Dockerfile, workflows, lockfile de commitlint). Un marketplace déjà connu sous une autre source (ajouté avant son `ref`, ou à un ancien) refuse l'`add` : le script retire alors la déclaration utilisateur qu'avait écrite l'`add` précédent (`remove --scope user`, qui garde les plugins installés et les réglages du projet) et le rajoute à son `ref` (#72) ; une source choisie exprès dans les réglages utilisateur (un fork, par exemple) est remplacée de même, et si le rajout échoue, le journal le dit : ses plugins ne se chargent pas dans la session. Un projet rendu avant #72 épingle encore `claude-plugins-official` par un SHA, que ce nom réservé refuse : le journal dit `skipped` et `security-guidance` et `claude-code-setup` ne s'y chargent pas tant qu'il n'est pas mis à jour vers une version postérieure à #72 (skill `bootstrap`).

```bash
# Every repository of the session made from the project template (the template itself included):
# git hooks, commitlint and the plugins of its .claude/settings.json, marketplaces at their declared ref
# (cloud sessions do not install them). A failing step is skipped: a failing script blocks the session.
for d in */; do
  [ -d "$d.githooks" ] && [ -f "${d}tools/commitlint/bun.lock" ] || continue
  (
    cd "$d" || exit 0
    git config core.hooksPath .githooks || echo "$d: hooks skipped"
    (cd tools/commitlint && bun install --frozen-lockfile) || echo "$d: commitlint skipped"
    s=.claude/settings.json
    if command -v claude > /dev/null && command -v jq > /dev/null && [ -f "$s" ]; then
      jq -r '.extraKnownMarketplaces // {} | to_entries[] | select(.value.source.source == "github")
        | .key + " " + .value.source.repo + (if .value.source.ref then "#" + .value.source.ref else "" end)' "$s" |
      while read -r n m; do
        out=$(claude plugin marketplace add "$m" 2>&1) && continue
        # known at another source (added before its ref, at an older one, or by the user): the user-scope
        # entry is replaced; installed plugins and the project settings are kept
        case $out in
          *"doesn't match"*) claude plugin marketplace remove --scope user "$n" || { echo "$d: $m skipped"; continue; }
            claude plugin marketplace add "$m" || echo "$d: $m removed and not added back: its plugins do not load" ;;
          *) echo "$d: $m skipped: $out" ;;
        esac
      done
      jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true) | .key' "$s" | while read -r p; do
        claude plugin install "$p" --scope local || echo "$d: $p skipped"
      done
    fi
  )
done
true
```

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
| `REVIEWERS` | relecteurs de `.github/CODEOWNERS` (avec `HAS_TEAM`), séparés par des espaces | `@alice @bob` |
| `LEGAL_NOTICE` | mention légale des documents et slides, vide si aucune | |
| `LICENSE` | `none`, `MIT` ou `Apache-2.0` | `none` |

| Option | Si oui |
|---|---|
| `HAS_WEB_FRONT` | `.claude/web.md` (plateforme d'abord, support navigateur), `modern-web-guidance` et son hook, `playwright-cli`, `emil-design-eng` (les autres skills d'Emil s'installent au besoin), `.claude/launch.json` |
| `HAS_PERSONAL_DATA` | `.claude/privacy.md`, `gdpr-data-handling`, `docs/07-privacy.md` |
| `HAS_TEAM` | `docs/05-team.md` version équipe (sinon version solo), synthèse hebdo (`tools/claude/weekly-summary.md`), `.github/CODEOWNERS` (relecture selon le risque) |

## Claude Code et Codex

Un projet s'ouvre avec l'un ou l'autre, avec la même méthode, les mêmes skills et les mêmes gardes. **Codex est expérimental** : le chargement et les gardes sont vérifiés avec sa CLI et un faux modèle, pas encore avec un vrai (il faut un abonnement). Les autres agents ne reçoivent que `AGENTS.md`, les skills de `.agents/skills/`, les hooks git et la CI : aucune garde ne tourne avant leurs commandes.

| | Claude Code | Codex |
|---|---|---|
| Instructions | `CLAUDE.md`, qui importe `AGENTS.md` et la méthode | `AGENTS.md`, et la méthode donnée par un hook au début de session |
| Skills (`.agents/skills/`) | `/nom`, par un lien dans `.claude/skills/` | `$nom` |
| Commandes et fichiers interdits | règles `deny` de `.claude/settings.json` | les mêmes règles, lues par un hook (`tools/claude/hooks/codex.sh`) |
| Secrets, tests d'acceptation | hooks | les mêmes scripts |
| Lecture de `.env` | règles `deny` | bac à sable (`.codex/config.toml`) et hook |
| Sous-agents `rules-reviewer`, `decision-briefer` | `.claude/agents/` | `.codex/agents/`, qui y renvoient |
| Relectures avant la PR | `/simplify`, `/code-review`, `/security-review` | faites par Codex lui-même, et dites dans la PR |
| Suivi de la PR, plugins (`impeccable`, `security-guidance`…), hook de fin de tour en session cloud, `modern-web-guidance` sans demande | oui | non |

**À faire une fois par machine avec Codex** : ouvrir `codex` dans le projet, approuver le dossier, puis ses hooks (`/hooks`). Tant qu'ils ne le sont pas, Codex les ignore sans le dire ; `AGENTS.md` lui demande alors de s'arrêter, mais rien ne l'y oblige : le vrai filet reste la CI et le ruleset. Ne pas lancer Codex avec `--sandbox` : l'option remplace le bac à sable du projet.

## Comment ça marche

- [template/manifest.yml](template/manifest.yml) liste ce qui est copié et comment c'est suivi : `managed` (mis à jour tant que le projet ne l'a pas modifié ; sinon conflit montré en diff), `seed` (écrit une fois, au projet ensuite). Ce qui n'y est pas n'est jamais touché.
- [tools/template/render.ts](tools/template/render.ts) fait le rendu et la comparaison à trois (`bun tools/template/render.ts sync|check`). Tests : `bun test tools/template/`.
- Les versions sont des **tags semver** (`v0.1.0`…). Un changement qui demande une action au projet est marqué cassant dans son commit (`feat!:` ou `BREAKING CHANGE:`) : la mise à jour l'annonce en premier.

## Faire évoluer le modèle

Même méthode que dans les projets : issue, branche, PR vers `main`, squash. Avant la PR : `tools/ci/local-checks.sh "<titre>"` et `template/test/selftest.sh` (rendu toutes options puis aucune, hooks, commitlint ; lancé aussi par la CI, workflow `Modèle`). Une fois mergé, un tag publie la version.

Avant de taguer une version, merger les PR Dependabot ouvertes. Ce que Dependabot ne suit pas (shellcheck, actionlint, Trivy, la majeure de node, zizmor, semgrep, gitleaks, git-cliff, les CLI en `bunx <paquet>@<version>`, les skills et plugins de `.claude/skills/SOURCES.md`) se monte au besoin seulement (faille, bug, fonction attendue), avec une version publiée depuis au moins 7 jours (comme son `cooldown`). shellcheck, actionlint et Trivy : version et sommes SHA-256 dans le seul `.devcontainer/Dockerfile`, que la CI lit (`tools/ci/install-tool.sh`).

L'`AGENTS.md` de ce dépôt est le seed des projets (`CLAUDE.md` l'importe) : ses `{{…}}` y restent. Les instructions propres au modèle (jalon en cours, commandes, limites connues) sont dans [.claude/rules/template-repo.md](.claude/rules/template-repo.md), que Claude Code charge au démarrage et que le manifeste ne liste pas : elles ne partent dans aucun projet.

Ce qui reste propre à ce dépôt et n'est jamais copié : ce README, `LICENSE` (celui d'un projet vient de `template/licenses/`), `template/` (manifeste, variantes, licences, auto-test), `.github/workflows/template.yml`, `.claude/rules/template-repo.md`, `docs/adr/0003-promotion-by-tag.md`.

## Licence

Le modèle est publié sous licence [MIT](LICENSE). Par exception, les fichiers du modèle rendus dans un projet peuvent y être utilisés, modifiés et distribués sans reprendre cet avis, et chaque projet choisit sa licence.

Les skills tiers ne sont pas couverts par cette licence ni par cette exception : chacun garde la sienne, dans son dossier, à conserver avec lui ([.claude/skills/SOURCES.md](.claude/skills/SOURCES.md)).
