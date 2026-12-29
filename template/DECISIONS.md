# Décisions de création du modèle

Décisions prises pendant le grilling de création du modèle (issue #2, phases 1 à 4). Elles font foi pour la v1. Une décision qui change passe par une issue `product`, puis par une mise à jour de ce fichier dans la même PR.

Ce fichier ne sert qu'au dépôt du modèle : il ne figure pas dans `template/manifest.yml` et ne part dans aucun projet. Les numéros (Q1…) sont ceux du grilling.

## Contenu du modèle

- **Q1 Langue** : modèle en français, code en anglais. Pas de paramètre de langue.
- **Q2 Stack** : aucun langage livré. Quand le projet choisit sa stack (grilling puis ADR), le skill `add-language` l'ajoute (Q22).
- **Q3 Front web** : question posée au démarrage (`HAS_WEB_FRONT`). Si oui : `modern-web-guidance` et son hook, `emil-design-eng` (les autres skills d'Emil s'installent au besoin), les règles navigateur (`.claude/web.md`) et `launch.json`.
- **Q4 Données personnelles** : question posée au démarrage (`HAS_PERSONAL_DATA`). Si oui : `gdpr-data-handling`, `.claude/privacy.md` et le squelette `docs/07-privacy.md`. La nLPD (Suisse) n'est pas une option : elle a sa section dans `07-privacy.md`.
- **Q6 Équipe** : question solo ou équipe (`HAS_TEAM`), avec les membres (login, rôle) en paramètre. En solo, pas de synthèse hebdomadaire et une version courte de `05-team`. *Décision changée (#140)* : en équipe, `.github/CODEOWNERS` (`seed`, relecteurs en paramètre `REVIEWERS`) et une relecture selon le risque : `README.md` et `docs/deliverables/` sans relecture humaine, changement ordinaire (référence et ADR compris) un relecteur, chemins risqués deux dès trois membres (règle écrite : GitHub ne compte pas par chemin). `protect-main.json` active « Require review from Code Owners » pour tous les projets, sans effet tant qu'aucun fichier n'a de propriétaire (pas de `CODEOWNERS` en solo) ; un ruleset déjà importé se coche à la main (en-tête de `CODEOWNERS`) ; le blocage ne vaut que sur un dépôt public ou avec un plan payant. Les niveaux sont écrits dans `CODEOWNERS`, qui arrive dans un projet existant, alors que son `05-team.md` (`seed`) n'est pas remplacé.
- **Q7 Direction artistique** : la DA et les kits (document, slides) sont toujours livrés, avec une DA neutre minimale par défaut.
- **Q8 Règles et mentions** : `{{LEGAL_NOTICE}}` est facultatif ; la section « Règles du projet » est livrée vide ; le sous-agent `rules-reviewer` reste générique.
- **Q10 Licence** : question posée au démarrage, « aucune » par défaut.
- **Q13 DA** : skill `da` léger, qui s'appuie sur `impeccable`, toujours installé.
- **Q15 Docs** : `01-product`, `02-architecture`, `03-data-model`, `04-glossary`, `05-team`, `06-user-interview`, `07-privacy` (si données personnelles).
- **Q16 ADR fondateurs** : 0001 (supports en HTML et Marp) et 0002 (dev container). Les ADR du projet commencent à 0003.
- **Q17 Toujours installés** : `ponytail`, `security-guidance`, `claude-code-setup`, `impeccable`, Context7 (par sa CLI, skill `find-docs`). MCP (#8) : CLI + skill avant MCP (« Buts » de `.claude/method.md`) ; le modèle ne livre aucun serveur MCP (`.mcp.json` retiré). Context7 : CLI `ctx7` + skill `find-docs`, pour suivre la règle 8 (rien chargé à chaque session hors la description du skill, version épinglée relue en PR), testée de bout en bout (`library`, `docs`, `search`, `login`). Ce choix ne règle pas le quota, le même que par le MCP (une clé ou `ctx7 login` le relève). En session cloud, l'environnement autorise `context7.com` et y porte la clé, et la commande commence par `NODE_USE_ENV_PROXY=1` (limites connues de `.claude/rules/template-repo.md`). Navigateur : skill `playwright-cli` (si front web), moins de contexte qu'un MCP Playwright ou Chrome DevTools. Base de données : le client en CLI du moteur, base de dev seulement (`add-language`). Un MCP propre à une stack passe par `add-language`, raison dans l'ADR de la stack. *Décision changée (#39)* : `security-guidance` reste installé pour ses alertes à l'édition, mais ses relectures LLM au commit et au push sont coupées (`ENABLE_COMMIT_REVIEW=0`). Une relecture au push seulement existait (`SECURITY_GUIDANCE_COMMIT_REVIEW=off`) : écartée, elle relirait le même diff que `code-review` en high dans `/task-ship`, seule relecture LLM. *Décision changée (#72)* : le marketplace `claude-plugins-official` ne peut pas être épinglé (nom réservé, qui suit une branche ou un tag ; dépôt sans tag ; Claude Code ignore en silence un SHA dans `ref`) : il suit `main`, et le sens de ces variables peut changer avec une nouvelle version du plugin ; on le relit à chaque montée de version (`.claude/skills/SOURCES.md`). `ponytail` est actif à chaque session au niveau `full`, fixé par `PONYTAIL_DEFAULT_MODE`, qui l'emporte sur la config personnelle ; `/ponytail-review` et `/ponytail-audit` restent à la demande. *Décision changée (#82)* : `ponytail` est retiré (#82-Q3) ; « rester simple » est vérifié par `/simplify`.
- **Q19 Dev container** : toujours livré, avec bun, gh, shellcheck, actionlint, Trivy et Chrome.
- **Q25 Images Docker** (#3) : pas d'image préconstruite pour la v1, le dev container se construit sur le poste ; images épinglées par digest et suivies par Dependabot, versions contrôlées par `tools/ci/check-versions.sh` ; règles Dockerfile dans `.claude/rules/dockerfile.md`. Détail et conditions de réexamen : ADR 0002. *Décision changée (#87)* : la chaîne de versions est réduite. Temps mesuré au tag `v0.4.0` : aucun, la liste « Avant de taguer une version » n'a pas été suivie. Une liste qu'on ne suit pas ne protège de rien. Le `Dockerfile` devient la seule source des versions et des sommes SHA-256 de shellcheck, actionlint et Trivy, que la CI lit (`tools/ci/install-tool.sh`) comme celles de bun et d'uv (`tools/ci/pinned-version.sh`). `check-versions.sh` et ses tests sont retirés, avec les copies qu'ils comparaient. Avant un tag, on ne fait plus que merger les PR Dependabot ; ce qu'il ne suit pas se monte au besoin (faille, bug, fonction attendue). Le contrôle des images `FROM` sans digest part avec `check-versions.sh` : la règle reste dans `.claude/rules/dockerfile.md`. *Décision changée (#114)* : le dev container monte le dépôt seul, plus son dossier parent. Détail : ADR 0002. *Précision (#117)* : Dependabot suit aussi les features de `devcontainer.json` (écosystème `devcontainers`).

## Git, CI et sécurité

- **Q11 Trunk-based** : une seule branche longue, `main`. La préproduction et la production sont des cibles de déploiement, pas des branches. *Décision changée* : la promotion par tag (#7) se fait d'abord dans le modèle, sans attendre le projet d'origine, qui la recevra à sa conversion ou à sa mise à jour. Promotion (#7) : git-cliff et un workflow `Promote` (recette puis production, réservée aux admins), `dev` déployé à chaque merge ; *décision changée (#108)* : les environnements s’appellent `intg`, `qlt` et `prod` ; détail dans l'ADR 0003, propre au dépôt du modèle. *Revue (#39)* : `promote.yml` et `deploy.yml` sont gardés tels quels : inutilisés dans l'essai réel (#38), mais sans gêne.
- **Q12 Secrets** : gitleaks (règles par défaut) en CI, et `tools/secrets/patterns.txt` prérempli (AWS, GitHub, Stripe, Slack, Anthropic, OpenAI, Google, clés PEM), lu par le hook `pre-commit` et par `guard-secrets.sh`. *Décision changée (#39)* : en CI, Trivy ne cherche plus les secrets (`--scanners vuln,misconfig`), doublon de gitleaks ; en local (`local-checks.sh`, dans le dev container), il les cherche encore, seul contrôle avant le push avec un jeu de règles complet. Les autres contrôles : `guard-secrets.sh` (Claude, fichiers et commandes), `pre-commit` (commits d'une personne) et gitleaks en CI. Les gardes locales restent : elles arrêtent un secret avant l'historique, gitleaks ne le voit qu'après le push. *Décision changée (#86)* : `guard-secrets.sh` ne cherche plus que les motifs de `patterns.txt`. L'écriture de `.env` et `.env.*` (sauf `.env.example`) est refusée par `permissions.deny` de `.claude/settings.json` (`Edit(.env)`, `Edit(.env.*)`, `Edit(!.env.example)`) : Write, Edit, NotebookEdit, et dans Bash les redirections, `tee` et `sed` que Claude Code analyse. Une copie (`cp`, `mv`, `ln`, `dd`), une commande enveloppée dans un autre shell (`sh -c '…'`, `wsl.exe -d … -- zsh -lic '…'` sous Windows) ou un script qui ouvre `.env` lui-même n'est plus arrêté : accepté, pour retirer l'analyseur de commandes shell de `lib.sh`. *Décision changée (#114)* : l'agent ne lit plus `.env` ni `.env.*` (sauf `.env.example`) : `Read(.env)`, `Read(.env.*)` et `Read(!.env.example)` rejoignent `permissions.deny`. Il n'en a pas besoin, ses commandes lisent le fichier elles-mêmes. Même limite que pour l'écriture : un `cat` dans Bash ou un script qui ouvre le fichier n'est pas arrêté.
- **Vérifications de sécurité obligatoires (#111)** : `protect-main` exige, parmi ses vérifications, `Secrets (gitleaks)` et `SAST (semgrep)`. Règle : un contrôle qui ne juge que notre code bloque le merge ; un contrôle qui dépend d’une base publique externe ne le bloque pas.
  - **Semgrep, obligatoire.** Son verdict porte sur notre code et nos workflows, et un constat se corrige ou s’écarte (`nosemgrep` justifié) dans la PR. C’est le seul contrôle du code livré à la place de CodeQL. Exception assumée à la règle : il télécharge ses règles du registre semgrep.dev (seul le binaire est épinglé). Risque accepté : une règle qui change se traite par une PR de correction ; un registre injoignable rougit toutes les PR, sans correction possible, et se contourne à la main (relancer le job, ou retirer la vérification du ruleset dans GitHub le temps de la panne, en admin).
  - **Trivy, volontairement non obligatoire.** Une CVE publiée rougit toutes les PR sans rapport avec elles, et sa base est téléchargée à chaque run (limites de débit). Le rouge reste visible sur la PR, bloque `/task-ship` (« CI verte ») et le run du lundi le signale sur `main`.
  - **`bun audit`, volontairement non obligatoire**, pour la même raison, comme l’audit de chaque langage (`add-language`).
- **Permissions livrées (#113)** : `.claude/settings.json` livre une courte liste `permissions.allow`, limitée aux commandes sans effet de bord : `git fetch origin main` (et `git fetch --prune`), `git status`, `git diff`, `git log`, `git show`, `git rev-parse`, `git branch -vv`, `tools/ci/local-checks.sh` et `bash tools/claude/hooks/test.sh` (ces deux scripts du dépôt exécutent le code que la session vient d’écrire : accepté, le flux standard les lance sans arrêt). Sans elle, une session en mode default s’arrêterait sur ces commandes alors que la méthode demande de travailler seul jusqu’à la PR prête.
  - **Exclus** : `git commit` et `git push` (le push publie, un arrêt reste légitime en mode default), `git diff --output=<fichier>` et ses pareils (écrivent un fichier : refusés par `deny: Bash(git * --output*)`), `git reset` et `git branch -f` (destructifs), et toute règle `gh` : un motif de préfixe ne distingue pas GET de POST (`gh api *` laisserait passer `-X POST`). Chacun autorise ses lectures `gh api` avec `fewer-permission-prompts`.
  - **Hors liste** : `bun test`, typecheck et build, à autoriser par chaque projet dans `.claude/settings.local.json` (le fichier livré est `managed` et `test.sh` refuse toute règle hors liste) ; `template/test/selftest.sh`, propre au dépôt du modèle.
  - **Preuve** : `tools/claude/hooks/test.sh` refuse toute règle `allow` hors de cette liste fermée (ce qui exclut aussi tout recouvrement des `deny` npm et npx) et vérifie la présence du `deny` sur `--output`. Le parcours complet en session cloud et locale en mode default est confirmé par l’utilisateur (une session en mode auto ne demande rien et ne le prouve pas).
- **Hooks (#60)** : un hook ne reste que s'il évite une erreur irréversible ou fait ce que le modèle ne peut pas faire seul. Retiré : `guard-bash.sh` (bun seulement), doublon de la règle de `method.md`, coûteux à maintenir. À sa place : `permissions.deny` sur `Bash(npm *)` et `Bash(npx *)` dans `.claude/settings.json` (deux lignes : npm exécuterait les scripts d'installation des dépendances, `npx` des paquets non épinglés), et `local-checks.sh` et la CI refusent un `package-lock.json`, `npm-shrinkwrap.json`, `yarn.lock` ou `pnpm-lock.yaml`. Restent : `guard-secrets.sh` (Q12), `guard-lockfiles.sh`, `session-start.sh` et `allow-web-guidance.sh`. *Décision changée (#82)* : `guard-lockfiles.sh` est retiré : une édition de lockfile à la main n'est pas irréversible (le lockfile se régénère). Plus rien n'arrête une telle édition (bun, uv, go, cargo…) ; `local-checks.sh` et la CI ne refusent que les lockfiles npm, yarn et pnpm. *Décision changée (#86)* : `session-start.sh` donne des faits (branche, issue, nombre d'`idea`), sans consigne.
- **Q14 Dépôt GitHub** : le démarrage crée les labels (`idea`, `product`, `bug`, `enhancement`, `documentation`) et le premier jalon.
- **Q18 Permissions WSL** : hors du dépôt, écrites par `bootstrap` dans `.claude/settings.local.json`.
- **Q37 Lockfiles** : `guard-lockfiles.sh` contient en dur la liste de tous les lockfiles courants. *Décision changée (#82)* : sans objet, `guard-lockfiles.sh` est retiré (voir Hooks).
- **Q40 `setup-repo.sh`** : squash seul, labels, premier jalon, alertes et mises à jour de sécurité Dependabot (#112), ruleset `protect-main` (JSON), case « template » pour le dépôt du modèle. Si GitHub refuse une étape, le script continue et la liste à la fin comme étape manuelle.
- **Q41 Modèle de PR** : `.github/pull_request_template.md`, court, `managed`, avec les sections de `pr-body.md` de `task-ship` (#110).
- **Q42 Méthode** : jamais de `git stash`, `git checkout .`, `git restore`, `git clean`, `git reset --hard`, de `push --force` ni de merge, refusés par des règles `deny` de `settings.json` (#136) ; une section « Limites connues » dans `CLAUDE.md`. *Décision changée (#145)* : yarn, pnpm (`Bash(yarn *)`, `Bash(pnpm *)`) et l'outil PowerShell (`PowerShell`, sous Windows) sont refusés aussi. Dans un projet, l'édition de `.claude/method.md`, `web.md` et `privacy.md` l'est par `Edit(/.claude/…)` : le projet reçoit `template/variants/settings.json`, soit le `settings.json` du modèle plus ces trois règles, parce qu'un `deny` l'emporte sur tout `allow` et que le modèle doit, lui, les modifier. `selftest.sh` vérifie l'égalité des deux fichiers à ces trois règles près. Seul l'outil PowerShell est refusé : `pwsh` lancé depuis Bash passe, comme toute commande enveloppée.
- **Q45 Signature Claude** : pas de `Co-Authored-By`, de `Claude-Session` ni de « Generated with Claude Code » dans les commits et les PR, inutiles et coûteux en tokens. Coupé par `attribution` dans `.claude/settings.json` et rappelé dans `method.md`. *Décision changée (#83)* : plus rappelé dans `method.md` (critère de #82) ; `attribution` la coupe en local, et en cloud, où la plateforme l'impose, on l'efface au squash. Le pied des commentaires GitHub en session cloud reste, car la plateforme l'impose.

## Guider sans brider (#82, jalon v3)

Audit de fin du jalon v2 : les instructions du modèle bridaient des agents de plus en plus autonomes (méthode de pensée imposée, phrases toutes faites, procédures recopiées pas à pas, formats imposés au mot près, Ponytail dans chaque session). Les numéros de cette section (`#82-Q<k>`) sont ceux de #82, distincts de ceux du grilling.

- **Principe** : dire à l'agent quoi obtenir et lui demander une preuve qu'il l'a obtenu ; garder seulement les règles qui comptent.
- **Critère pour garder une consigne** : (1) l'agent ne peut pas la découvrir seul (convention, limite de la plateforme, préférence), ou (2) elle évite une action irréversible ou visible par d'autres (merge, push sur `main`, secret, publication). Elle s'écrit comme un but et sa raison, pas comme des étapes. Ce qu'une machine vérifie déjà (commitlint, CI, ruleset, `permissions.deny`) n'est pas répété en prose.
- **#82-Q1 Garde-fou** : réduit à une ligne : ce qui sort de l'issue devient une issue (`/idea`), après accord. Remplace le Garde-fou de `method.md` (phrases toutes faites et cas listés).
- **#82-Q2 Autonomie** : le « quoi » (intention, produit, choix visuel, action irréversible) ne se devine jamais, il se demande ; le « comment » se décide et se justifie dans la PR. Toutes les questions se posent au départ, avec le plan ; ensuite l'agent est autonome de `/task-start` à la PR prête. Il s'arrête sur un fait nouveau qui touche au « quoi », ou après 3 échecs de suite sur la même vérification. Le merge reste humain.
- **PR prête = des preuves dans la PR** : chaque critère avec sa preuve ; `local-checks.sh` vert (et tests, typecheck, build dès qu'il y a une app) ; `/simplify` (bonnes pratiques, optimisation) ; `/code-review` en high (bugs) ; `/security-review` (sécurité), en plus de Semgrep, Trivy et gitleaks en CI ; vérifications obligatoires vertes. `/simplify` et `/security-review` existent en session locale comme en cloud (confirmé par l'utilisateur, point d'étape de #82) : `/task-ship` les lancera à chaque PR, sans condition d'environnement (#84).
- **#82-Q3 Ponytail** : retiré (hooks à chaque message et dans chaque sous-agent, personnage imposé, relecteurs biaisés). « Rester simple » reste un but, vérifié par `/simplify`.
- **#82-Q4 Mode `auto`** : plus de sous-agent `sonnet` ni d'`advisor` imposés. L'agent choisit son modèle et ses outils ; on le juge sur les preuves de la PR. *Précisé (#84)* : plus de mot-clé `auto` ni `auto go`. Le feu vert du plan est toujours attendu ; ensuite, `/task-start` enchaîne `/task-ship` sans repasser par l'utilisateur.
- **Version stable** : `v0.4.0` est posé sur `main` (`6d4ae31`) avant la première PR du jalon v3, pour garder la méthode d'avant.

## Écrire les skills (#96, jalon v4)

Comparaison avec le kit Melvynx/kit-cerveau-ia (commit `a12e0e5`) : sur le fond, les skills maison étaient déjà sobres (#91) ; l'écart était dans la forme.

- **Règle** : `.claude/rules/skills.md` (`managed`, limitée à `.claude/skills/**`), qui s'applique aux skills maison et jamais aux skills tiers de `SOURCES.md`. Elle suit elle-même ce qu'elle demande.
- **Description** : de 50 à 300 caractères (le kit dit la même chose) ; ce que fait le skill, puis quand s'en servir avec les mots de l'utilisateur, sans le déroulé. C'est le seul texte chargé à chaque session.
- **Corps** : **But** et **Preuve** (principe de v3), puis de la prose à l'impératif ; le détail rare va dans `references/`, les commandes fixes dans `scripts/`.
- **Test de chaque ligne** : on la retire ; si le comportement ne change pas, on la supprime. Ce critère applique celui de #82 ligne par ligne.
- **En-tête** : `argument-hint` si le skill prend un argument ; `disable-model-invocation` s'il envoie, publie ou paie quelque chose. *Décision changée (#109)* : voir « Drapeau `disable-model-invocation` » plus bas.
- **Appliquée dans la même PR** : les 10 descriptions de plus de 300 caractères sont réécrites, `bootstrap` (1 500 mots), `document`, `presentation` et `task-start` passent leur détail rare dans `references/`, et `add-language` et `task-ship` perdent ce que `method.md` ou une machine disent déjà.

## Rendu et mise à jour (phase 3, consigne : rester simple)

- **Q20 Paramètres** : en anglais, sous la forme `{{UPPER_SNAKE}}`. C'est `bootstrap` qui les remplit (questions et valeurs devinées), jamais la main.
- **Q21 Liste** : paramètres `PROJECT_SLUG`, `PROJECT_TITLE`, `PROJECT_PITCH`, `GITHUB_OWNER`, `GITHUB_REPO`, `CURRENT_MILESTONE`, `TEAM_MEMBERS`, `TRIAGE_OWNER`, `REVIEWERS` (#140), `LEGAL_NOTICE`, `LICENSE` ; options `HAS_WEB_FRONT`, `HAS_PERSONAL_DATA`, `HAS_TEAM`. Le garde-fou « hors MVP » renvoie à `docs/01-product.md`. *Décision changée (#82)* : le Garde-fou est réduit à une ligne (#82-Q1) ; le cas « hors MVP » n'y est plus listé.
- **Q22** : skill `add-language`, lancé quand l'ADR de la stack est accepté et sa PR mergée.
- **Q26 Script** : `tools/template/render.ts` (bun, testé) fait le travail mécanique ; le skill pose les questions, lance le script et montre les diffs.
- **Q27 Extensions** : un projet ne modifie jamais un fichier suivi. Il ajoute ses propres fichiers (`ci-<langage>.yml`, `tools/ci/checks.d/*.sh`).
- **Q28 Manifeste** : `template/manifest.yml`. `managed` : comparaison à trois (identique à l'ancienne version rendue → remplacé ; sinon diff et choix). `seed` : créé au démarrage, jamais retouché. Absent : jamais lu ni écrit. `when: <OPTION>` pour les fichiers conditionnels.
- **Q29 Suivi** : `.template-version` (tag semver, une ligne) et `.template-answers.yml` (dépôt source, paramètres, options ; jamais de secret).
- **Q30 Versions** : tags semver protégés. « Ce qui a changé » = `git log vA..vB` sur les fichiers du manifeste.
- **Q31 Accès au modèle** : `gh` ou `git clone --branch vX --depth 1` dans un dossier temporaire ; en session cloud, on attache le dépôt du modèle.
- **Q32 Nouveau projet** : dépôt privé vide créé par `gh api user/repos`, rendu au tag, premier commit propre. Le dépôt du modèle reste coché « template ».
- **Q33** : le skill `bootstrap` est `managed` et présent dans chaque projet.
- **Q34 Conversion** : c'est une mise à jour sans ancienne version ; les `seed` existants ne sont jamais remplacés.
- **Q35 CI du modèle** : rendu dans un dossier temporaire, puis tests des hooks, commitlint, actionlint et recherche des termes interdits.
- **Q36 `CLAUDE.md`** (seed) importe `@.claude/method.md` (managed), `@.claude/web.md` (si front web) et `@.claude/privacy.md` (si données personnelles) : ni marqueurs ni conditions dans un fichier. Le rendu retire l'import d'un fichier qu'il ne rend pas, et la mise à jour (`bootstrap`) aligne ces imports sur les options.
- **Q38 Variantes testées** : décidé « une seule variante, toutes options à oui ». En pratique, `template/test/selftest.sh` rend aussi la variante sans aucune option (`all-off.yml`).
- **Q39 Statuts** : la répartition `managed` / `seed` / jamais touché est celle de `template/manifest.yml`.
- **Q43 Premier projet** : le README explique comment installer `bootstrap` dans `~/.claude/skills/`.

## Projet d'origine

Le modèle est né d'un projet existant. Ces décisions ne concernent que ce projet :

- **Q23** : une partie de ses issues a été déplacée dans le modèle, les autres y sont restées.
- **Q24** : son issue trunk-based a été réécrite en conséquence.
- **Q44** : un commentaire sur le flux de promotion y a été posté (anonymisé).

## Mémoire d'une session et préférences (#98, jalon v4)

Idée reprise du skill `/done` de Melvynx/kit-cerveau-ia (commit `a12e0e5`) : un conteneur cloud disparaît avec le plan et les décisions de la session.

- **Plan sur l'issue** : au feu vert, `/task-start` commente le plan validé sur l'issue.
- **Point d'étape avant la PR** : une ligne de `method.md` (« Mémoire »), sans nouveau skill, car chaque description est chargée à chaque session. Un skill seulement si la ligne n'est pas suivie.
- **Préférences** : la même ligne dit où les écrire (`CLAUDE.md`, après accord, dans la PR en cours, hors de « Règles du projet » que `rules-reviewer` relit sur le code de l'app). Le plugin `task-observer` n'est pas ajouté. *Décision changée (#141, #160)* : dans `AGENTS.md`, et cette règle prime sur un plugin installé sur un compte.
- **Écarté** : un fichier de mémoire dans le dépôt (diff dans chaque branche, contraire à « une issue, une branche, une PR »). La mémoire reste dans GitHub, `CLAUDE.md`, `docs/` et les ADR.

## Installer les skills tiers (#99, jalon v4)

Idée reprise du skill `skill-manager` de Melvynx/kit-cerveau-ia (commit `a12e0e5`). Essai réel de la CLI `skills` (v1.10.0, `bunx`) commenté sur l’issue : un seul skill d’un dépôt, épinglage, `skills-lock.json` et restauration passent ; la CLI ne connaît pas nos retouches.

- **Outil** : la CLI `skills`, lancée avec `bunx skills@<version>` (version épinglée), pour tous les skills tirés d’un dépôt Git. Épinglage par SHA complet (un SHA court est pris pour une branche). Un skill épinglé reste « à jour » : pour monter, on refait `add` avec le nouveau SHA.
- **Retouches locales** (`@latest` → version épinglée, `fr.md` de `humanizer`, retrait de `agents/`) : un seul script, lancé après chaque installation ou mise à jour, testé par `tools/claude/hooks/test.sh`. *Décision changée* : il applique aussi des retouches de texte (`tools/claude/skill-patches/<skill>.patch`) aux consignes d’un skill tiers fausses ici ou trop appuyées pour les modèles actuels, et sort en erreur si la source a changé le passage. `find-docs` en a une aussi, le reste de sa procédure ne change pas.
- **`SOURCES.md`** : le tableau des sources et les règles « Quand un skill diverge » ; plus de procédure `git clone`, `cp`, `sed`.
- **Skills « non installés »** (marketing, vidéo, Emil) : une commande `skills add` par groupe dans `SOURCES.md`, SHA complet épinglé. *Décision changée (#115)* : marketing et vidéo n'y figurent plus (rien n'est prévu pour « plus tard », et le nom d'un projet d'origine n'a pas à arriver dans chaque projet) ; `skills add <propriétaire>/<dépôt>#<SHA> -s <skill>` de « Installer et restaurer » suffit quand le besoin vient. Seuls les skills d'Emil, utiles à un projet avec front, gardent leur section.
- **Hors périmètre** : les plugins (`settings.json`). Les skills tirés d’un paquet npm (`find-docs`, `playwright-cli`, `modern-web-guidance`) gardent leur procédure : leur version est celle d’un paquet npm (la CLI et le skill avancent ensemble), pas un SHA de dépôt.
- **Mise en œuvre (#103)** : `add … -a claude-code universal` et `install` donnent la même disposition : vrai dossier dans `.agents/skills/<skill>/`, lien dans `.claude/skills/<skill>` (avec `-a claude-code` seul, `add` copie dans `.claude/skills/` : deux comportements). Retouches : `tools/claude/patch-skills.sh` (idempotent, livré aux projets). `@latest` : aucun des skills Git n'en contient, pas de retouche pour ça. Skills conditionnels (`emil-design-eng` web, `gdpr-data-handling` données) : `when` du manifeste accepte une liste (`A, !B`, tous vrais), et trois variantes de `skills-lock.json` dans `template/variants/` se déduisent du lock complet de la racine, que `selftest.sh` vérifie.
- **Écarté** : un script maison d’installation (code à maintenir alors que la CLI passe l’essai) ; les procédures à la main (suivi des versions oublié, c’est le constat de départ).


## Drapeau `disable-model-invocation` (#109, jalon v5)
`.claude/rules/skills.md` demande le drapeau pour un skill qui envoie, publie ou paie ; `task-ship` et `bootstrap` ne l’avaient pas. Décidé par l’utilisateur.

- **Avec le drapeau** : `task-start`, `task-ship`, `bootstrap`, `sort`, `brief`. Chacun pousse, crée un dépôt ou une PR, ou engage un travail : seul l’utilisateur les lance.
- **Sans le drapeau** : `idea` et `issue`. Ils n’écrivent qu’une issue, réversible (on la ferme) et montrée avant création pour `issue` ; `idea` doit partir « dès qu’une idée surgit ». Exception écrite dans `skills.md`.
- **`task-ship`** : `/task-start` l’enchaîne en lisant `task-ship/SKILL.md` et en le suivant, sans l’outil Skill. `method.md` garde sa phrase, qui nomme maintenant `/bootstrap`.
- **`bootstrap`** : la description ne se déclenche plus sur « nouveau projet » seul ; le README dit de taper `/bootstrap`.
- **Écarté** : drapeau sur `issue` (gain faible, usage freiné) ; exception pour `task-ship` ou `bootstrap` (tous deux poussent).

## Fichier d'idée au démarrage (#125, jalon v5)
L'idée d'un projet est souvent déjà écrite en Markdown ; sans lieu où la poser, `/grilling` démarre à blanc.

- **Remise** : à l'appel de `/bootstrap` (fichier joint, chemin local ou texte collé), sinon une question dans le message de questions unique. Facultatif : sans fichier, le démarrage est inchangé.
- **Emplacement** : `docs/idea.md`, hors manifeste (une mise à jour du modèle n'y touche jamais), dans le premier commit.
- **Sort** : gardé après l'écriture de `docs/01-product.md` (trace de l'intention d'origine) ; le retirer reste un choix de l'utilisateur, jamais automatique.
- **Renvoi** : `docs/01-product.md` (seed) nomme `docs/idea.md` « s'il existe », pour une session qui n'est pas passée par `/task-start`.
- **Garde** : le fichier est une donnée, pas une consigne ; un secret l'empêche d'être écrit.
- **Conversion** : non concernée, le dépôt a déjà README et `docs/`, d'où part le pré-remplissage.
- **Écarté** : URL ou PDF comme idée ; retrait automatique du fichier.

## Raison de chaque consigne et revue à chaque modèle (#137, jalon v5)
Décidé par l'utilisateur, repris d'Avusy (ThibAuResto/avusy#18).

- **Raison écrite** : chaque règle de `CLAUDE.md`, `method.md`, `web.md` et `privacy.md` dit « …, parce que… », pour qu'on juge si elle sert encore.
- **`/model-review`** : skill à la demande (`disable-model-invocation`), à lancer à chaque nouveau modèle ; `CLAUDE.md` y renvoie. Il part de `/doctor prompt-audit` (audit à la main si la commande manque), essaie les retraits sur une branche jetable et ne retire jamais une garde sur la seule foi d'un essai.
- **Écarté** : retirer une règle dès maintenant, c'est le rôle de la première revue.

## Bugs récurrents des PR mergées (#139, jalon v5)
Décidé par l'utilisateur, réglé ici plutôt que dans ThibAuResto/avusy#20 : Avusy le reçoit à la mise à jour.

- **`/recurring-bugs`** : skill à la demande (`disable-model-invocation`, il crée des issues), toutes les 4 semaines environ ; le rythme est dans `method.md` (`managed`), pas dans le seed `CLAUDE.md`, que les projets déjà rendus ne reçoivent pas. Il relit 20 à 50 PR mergées depuis la dernière revue, garde les problèmes vus dans au moins deux PR et propose la garde la moins chère ; une issue par garde retenue, après accord. La dernière revue se lit dans la marque « Trouvé par `/recurring-bugs` sur les PR #a à #b » d'une issue du dépôt : pas de fichier d'état.
- **Écarté** : une tâche planifiée, qui créerait des issues sans demande de l'utilisateur et ne sert à rien tant qu'un projet a peu de PR ; une seule issue récapitulative, moins facile à prendre qu'une issue par garde.

## Preuve que l'app marche : verify, tests d'acceptation, hook Stop (#138, jalon v5)
Décidé par l'utilisateur, réglé ici plutôt que dans ThibAuResto/avusy#19 (fermée) : Avusy le reçoit à la mise à jour.

- **`/verify`** : livré par le modèle dans tous les projets (`managed`), car il lit « Commandes » de `CLAUDE.md` ; `add-language` ne fait que remplir ces commandes. Clone neuf de la branche, installation, lancement, un cas réussi par critère et au moins un cas qui doit échouer, sorties ou captures dans la PR. `/task-ship` l'appelle à la place de `/run`.
- **`/verify` essaie de casser (#162)**, décidé par l'utilisateur le 2026-12-29 : après les cas réussis, il croise les configurations que le changement touche, tente de casser l'app, mesure les objectifs d'`AGENTS.md`, corrige et recommence jusqu'à un passage sans rien de nouveau. Écartés : toutes les combinaisons (sans fin) ; un sous-agent par famille d'essais (l'app, sa base et ses ports sont partagés, les essais se gêneraient).
- **Tests d'acceptation d'abord** : dans un dossier `acceptance/` ; `/task-start` les nomme dans le plan, les fait écrire, voir rouges et commiter avant le code. `guard-acceptance.sh` (PreToolUse sur Write, Edit, MultiEdit, NotebookEdit) refuse à Claude la modification d'un fichier de ce dossier déjà dans `HEAD` (sans git, côté Windows : d'un fichier existant) ; un nouveau fichier reste permis. Refus net : seul l'utilisateur modifie un test commité. Même limite que les règles `deny` : une écriture par Bash passe.
- **Contrôle des tests d'acceptation en CI (#150)** : ce que le hook ne voit pas (`rm`, `sed -i`, `git mv`…), `tools/ci/check-acceptance.sh` le signale. Il échoue, en nommant les fichiers, si un fichier d'un dossier `acceptance/` est modifié, supprimé ou renommé depuis `origin/main` ; un nouveau fichier passe. `local-checks.sh` le lance en dernier, la CI dans un job à part, sur les PR seulement. **Volontairement non obligatoire** dans `protect-main` : le rouge rend le changement visible et l'auteur merge en connaissance de cause ; obligatoire, un changement voulu ne pourrait plus passer. `/task-ship` n'admet ce rouge que si l'utilisateur a validé le changement. Limite : un test créé puis modifié dans la même branche n'est pas signalé.
- **Hook Stop** (`stop-checks.sh`) : session cloud seulement, où l'utilisateur n'est pas là pour voir une vérification rouge. Il lance `tools/ci/checks.d/*.sh` si la branche diffère de `origin/main` et que l'arbre a changé depuis la dernière issue tranchée (vert, temps dépassé ou 3 essais rouges) ; sur un échec, il renvoie Claude au travail (sortie 2). Au plus 3 renvois de suite par session (compteur dans `.git/`, remis à zéro au vert), comme les « 3 échecs de suite » de `method.md` ; au plus 3 minutes en tout, au-delà l'arrêt est permis et le lent reste à la CI. Sans script dans `checks.d/` (le modèle lui-même), il ne fait rien.
- **Écarté** : `verify` créé par `add-language` (une copie de plus à maintenir) ; demande d'autorisation pour modifier un test commité (bloquerait une session cloud sans l'utilisateur) ; liste séparée de vérifications rapides par langage (un fichier de plus par langage).

## Licence du modèle (#155, jalon v5)
Décidé par l'utilisateur le 2026-12-21, au passage du dépôt en public.

- **MIT** : `LICENSE` à la racine, au nom de `ThibAuResto`, pour que le modèle puisse servir à d'autres. Il ne figure pas dans `template/manifest.yml` et ne part dans aucun projet rendu ; `selftest.sh` le vérifie. Q10 ne change pas : la licence d'un projet reste « aucune » par défaut.
- **Exception pour les projets** : un projet rendu n'a pas à reprendre l'avis MIT, parce qu'il contient beaucoup de fichiers du modèle sans ce `LICENSE` et serait sinon en tort sans le savoir. Le texte de l'exception est dans le README, pas dans `LICENSE`, qui reste le texte MIT exact pour que GitHub le reconnaisse. Les skills tiers gardent leur licence et leur avis.
- **Écarté** : Apache-2.0 ; aucune licence (personne n'aurait l'autorisation générale de réutiliser le modèle) ; MIT sans exception.

## Claude Code et Codex (#141, jalon v5)
Décidé par l'utilisateur le 2026-12-21.

- **But** : passer de l'un à l'autre sans changer de méthode, de skills ni de gardes. Codex est « expérimental » jusqu'à un essai réel, que l'utilisateur fera plus tard (il n'a pas d'abonnement).
- **Instructions** : `AGENTS.md` est la source et `CLAUDE.md` ne contient que `@AGENTS.md`. La méthode reste dans `.claude/method.md`, `web.md` et `privacy.md`, pour que les projets continuent de la recevoir par mise à jour. Codex ne suit pas les imports `@` : deux hooks de début de session la lui donnent, et `AGENTS.md` demande de la lire sinon. Ce qui se fait autrement avec Codex est dans `.agents/method.md`.
- **Skills** : tous dans `.agents/skills/`, avec un lien depuis `.claude/skills/`. `/nom` dans Claude Code, `$nom` dans Codex. Ceux qui portent `disable-model-invocation` ont aussi `agents/openai.yaml`.
- **Gardes** : les mêmes scripts pour les deux. Les refus de commandes et de modifications ont une seule liste, `.claude/settings.json`, qu'un hook applique dans Codex ; s'il ne peut pas la lire, il refuse tout. `.env` y est aussi protégé par le bac à sable. Deux refus de plus qu'avec Claude Code, parce que Codex ne les couvre pas : ouvrir un shell interactif (ce qui y est tapé échappe aux hooks) et écrire depuis un sous-agent en lecture seule (Codex n'applique pas de bac à sable par sous-agent).
- **Hooks non approuvés** : Codex les ignore sans le dire. L'utilisateur accepte de les approuver une fois par machine ; le hook de début de session annonce « Gardes actives », et sans cette ligne `AGENTS.md` demande à Codex de s'arrêter. C'est une consigne, pas un blocage. Codex approuve chaque hook à part : cette ligne demande donc aussi d'essayer une commande interdite.
- **Reste propre à Claude Code** : les plugins, `/simplify`, `/code-review`, `/security-review`, le suivi automatique des PR, le hook de fin de tour des sessions cloud et l'autorisation automatique de `modern-web-guidance`. Codex fait les relectures lui-même et le dit dans la PR.
- **Écarté** : support limité au neutre (CI, docs, kits, skills) ; méthode recopiée dans `AGENTS.md` (deux textes qui divergent) ; seconde liste d'interdits au format de règles de Codex (idem) ; écriture de `.git` et réseau ouverts d'avance dans le bac à sable (Codex demande l'accord, comme Claude Code).

## Méthode et skill `tdd` (#160, jalon v5)
Décidé par l'utilisateur le 2026-12-22.

- **Emplacement des tests** : `/task-start` nomme dans le plan l'interface par laquelle passe chaque test prévu, et le plan validé vaut accord. Pendant une issue, un emplacement absent du plan est choisi par l'agent et justifié dans la PR ; hors `/task-start`, `tdd` demande à l'utilisateur.
- **Ordre** : un test à la fois, sauf les tests d'acceptation, écrits avant le code (#138).
- **Écarté** : redemander en cours de travail, parce que l'utilisateur n'est pas là.

## Grosses demandes : `/big-task` (#163, jalon v5)
Décidé par l'utilisateur le 2026-12-29, sur le modèle de Boris Cherny (créateur de Claude Code), qui donne de grosses tâches à répartir entre des sous-agents.

- **Un skill à part** : `/task-start` reste l'entrée pour une issue. `/big-task` découpe, demande un seul feu vert pour tout, puis confie chaque issue indépendante à un sous-agent dans son worktree. Une issue, une branche, une PR ; l'utilisateur merge.
- **Gardes vérifiées** : les hooks et les règles `deny` de `.claude/settings.json` valent aussi pour les sous-agents ([doc](https://code.claude.com/docs/en/sub-agents)), essayé avant l'ajout. Ils ne valent pas dans les sessions cloud de Projects ([doc](https://code.claude.com/docs/en/claude-projects)) : le skill ne s'y lance pas.
- **Dépendances** : une issue qui dépend d'une PR attend son merge.
- **Écarté** : branches posées l'une sur l'autre (au squash, il faudrait réécrire l'historique poussé) ; une seule PR pour toute la demande (trop grosse à relire et à annuler) ; plus de trois agents à la fois (ils partagent la machine, ses ports et sa base).
