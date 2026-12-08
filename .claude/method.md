# Méthode de travail (commune à tous les projets du modèle)

Ce fichier vient du modèle de projet et se met à jour avec lui (skill `bootstrap`, mode « mettre à jour ») : **ne le modifie pas dans le projet**. Ce qui est propre au projet va dans `CLAUDE.md`, qui l'importe.

## Langue
- Réponds en **français**. Issues, PR et docs en français.
- Code, noms de fichiers, branches et messages de commit en **anglais**.

## Environnement
- **Dev container** (`.devcontainer/`, recommandé) : bun, gh, shellcheck, actionlint, Trivy et Chrome prêts, plus les outils des langages du projet (ajoutés par `add-language`). Dedans, les commandes se lancent telles quelles. **On n'installe aucun outil du projet dans WSL** : c'est le conteneur qui les porte.
- **Sous Windows** (projet dans WSL), deux chemins. `<distro>` et `<dossier>` se lisent dans le chemin du projet, `\\wsl.localhost\<distro>\<dossier>` (ou `\\wsl$\…`) ; `<dossier>` s'écrit avec `~` sous le home (forme des permissions ci-dessous). Le hook `session-start.sh` fait de même :
  - **git et gh** : dans WSL (le conteneur n'a pas les identifiants git) : `wsl.exe -d <distro> -- zsh -lic 'cd <dossier> && <commande>'`. Le conteneur partage le dossier, donc un `git fetch` fait dans WSL lui sert aussi.
  - **build, tests, vérifications, supports** (`bun run …`, `tools/ci/local-checks.sh`, `build-pdf.sh`, `build-slides.sh`) : dans le conteneur : `wsl.exe -d <distro> -- zsh -lic 'cd <dossier> && bunx @devcontainers/cli@0.80 exec --workspace-folder . <commande>'`. S'il ne tourne pas, `bunx @devcontainers/cli@0.80 up --workspace-folder .` d'abord (Docker Desktop doit être lancé). Sans Docker, on se rabat sur WSL : les étapes shellcheck, actionlint et Trivy sont alors sautées, et il faut le dire.
  - Le shell est **zsh** : node, **bun** et gh sont chargés par `~/.zshrc`, il faut donc un shell zsh login + interactif.
  - **Toujours WSL, jamais PowerShell.** Toute commande passe par l'outil Bash avec `wsl.exe -d <distro> -- zsh -lic '…'` (directement ou vers le conteneur, voir ci-dessus).
    Pas `bash -lic` (bun introuvable), pas l'outil PowerShell, jamais de git côté Windows sur ce dossier (« dubious ownership »).
- **Dans une session cloud (Linux) ou déjà dans le dev container** : pas de `wsl.exe` ; lance les commandes directement depuis la racine du dépôt.
  - En session cloud, l'utilisateur n'a **pas de poste** sous la main : ne propose jamais de commande à lancer chez lui (WSL, terminal local).
  - En session cloud, `gh issue …` et `gh pr …` sont refusés (ils passent par GraphQL) : passe par l'API REST, `gh api repos/<owner>/<repo>/issues/…` ou `…/pulls/…` (un jalon s'y désigne par son numéro : `gh api repos/<owner>/<repo>/milestones`), le corps toujours lu depuis `.git/gh-body.md` (`-F body=@.git/gh-body.md`).
  - Si le proxy bloque une action (API d'administration GitHub comme les rulesets, whois, pages de prix…), **dis-le tout de suite** et donne les étapes à suivre dans l'interface web (GitHub, navigateur). Ne devine pas la donnée manquante : marque-la « à vérifier par l'utilisateur ».
- **Texte d'une issue, d'une PR ou d'un commentaire** (`gh`) : jamais dans la commande, où une apostrophe française la coupe (et ferme le `zsh -lic '…'` de WSL). Écris-le avec l'outil Write dans `.git/gh-body.md` (dans le dépôt, jamais suivi par git) et passe `--body-file .git/gh-body.md`. **Relis le fichier avant la commande** : si l'écriture a échoué, arrête-toi, ne te rabats jamais sur un autre texte (celui de l'issue par exemple). Dans un titre, écris l'apostrophe typographique `’`.
- **Gestionnaire de paquets JavaScript : bun, jamais npm ni npx** : npm créerait un second lockfile (`package-lock.json`). `bun install`, `bun add`, `bun run <script>`, `bunx <outil>`. Quand un skill ou une doc écrit `npm install`, `npm run` ou `npx`, traduis en `bun install`, `bun run` ou `bunx`. bun reste présent même sans code TypeScript : commitlint, Marp et le script du modèle tournent avec.
- **Commandes du projet** (install, vérifications, dev) : section « Commandes » de `CLAUDE.md`. Avant une PR : `tools/ci/local-checks.sh "<titre>"`, après un `git fetch origin main` (sur le poste local : fetch dans WSL, script dans le conteneur).
- **Vérifications en lecture seule** : jamais de `git stash`, `git reset` ni `git checkout .` sur le dossier de travail de l'utilisateur pour vérifier quelque chose. Une vérification qui lit ne modifie rien.
- **CI** (GitHub Actions, `.github/workflows/`) : `ci.yml` vérifie les commits (Conventional Commits, `tools/commitlint/`, seule source de la config et de la version), l'outillage (shellcheck, actionlint, zizmor, tests des hooks Claude Code et git) et régénère les documents et les présentations (pages qui débordent, polices, `da.css` à jour) ; `pr-title.yml` vérifie le titre des PR vers `main` (il devient le commit de squash) ; `security.yml` cherche des secrets avec gitleaks (règles par défaut et celles du projet : `.gitleaks.toml`), aussi chaque lundi, lance Semgrep (SAST ; pas CodeQL, interdit sur un dépôt privé sans licence) et Trivy (dépendances, Dockerfile, secrets ; sortie texte, pas de SARIF pour la même raison) ; Dependabot met à jour les actions, les paquets et les images du dev container (épinglées par digest ; bun et uv : les workflows lisent leur version dans le `Dockerfile` avec `tools/ci/pinned-version.sh` ; pour les autres outils, `tools/ci/check-versions.sh` vérifie que les versions du `Dockerfile` et des workflows concordent). Chaque langage du projet a son propre workflow `ci-<langage>.yml` (skill `add-language`). Actions épinglées par SHA ; chaque workflow part de `permissions: {}` et chaque job déclare ses droits ; `persist-credentials: false` sur chaque `actions/checkout`. Une PR ne se merge que CI verte. Vérifications obligatoires dans `protect-main` : `Commits conventionnels`, `Titre de la PR`, `Outillage`, `Supports (documents et présentations)`, `Secrets (gitleaks)`.
- **Hooks git** (`.githooks/`, tests : `bash .githooks/test.sh`, lancés aussi par `local-checks.sh` et la CI) : `commit-msg` passe le message à commitlint (même config que la CI), `pre-commit` refuse un `.env` ou un secret indexé (formats de `tools/secrets/patterns.txt`). Le dev container les active à sa création ; sinon, une fois : `git config core.hooksPath .githooks`. Pour passer une fois : `--no-verify`.
- **Permissions** (`.claude/settings.json` et `.claude/settings.local.json`) : les commandes git en lecture seule via WSL (`wsl.exe -d <distro> -- zsh -lic 'cd <dossier> && git status'`, `git status --short`, `git diff`, `git diff --stat`, `git branch --show-current`, `git log --oneline -10`) sont autorisées sans demande, **sous leur forme exacte**, dans `.claude/settings.local.json` (non suivi : la distribution et le dossier sont ceux de chaque poste ; le skill `bootstrap` les écrit). Préfère ces formes. Jamais de joker `*` dans la chaîne passée à `zsh -lic` : il autoriserait n'importe quelle commande ajoutée après.
- **Secrets** : dans `.env` (ignoré par git). Jamais de clé dans le code, un commit, une issue ou une URL. Les formats refusés sont dans `tools/secrets/patterns.txt` ; un format propre au projet s'y ajoute, et dans `.gitleaks.toml`.
- **Hooks Claude Code** (`.claude/settings.json`, scripts dans `tools/claude/hooks/`, tests : `bash tools/claude/hooks/test.sh`, lancés aussi par `local-checks.sh` et la CI) : `guard-bash.sh` refuse `npm` et `npx` quand ils sont lancés (pas quand ils sont cités dans un message, un heredoc ou une description) ; `guard-secrets.sh` refuse un secret (formats de `tools/secrets/patterns.txt`) dans un fichier ou une commande, et toute écriture dans `.env` ; `guard-lockfiles.sh` refuse toute édition à la main d'un fichier de verrouillage ; `session-start.sh` donne en début de session la branche, son issue et le nombre d'issues `idea` ouvertes. Les gardes tournent dans Git Bash sous Windows (bash, grep et sed seulement) ; `session-start.sh` se relance dans WSL pour git et gh. Un hook cassé (`lib.sh` introuvable) affiche une erreur sans bloquer : si elle apparaît, le garde est inactif, à réparer.

## Ce que l'utilisateur attend de toi
Ce qu'il ne peut pas faire seul, et qu'il attend d'abord de toi :
- **Analyser plus** : lis le code, les docs et les données avant de répondre ; va chercher la cause, les cas limites et les conséquences, pas seulement la réponse attendue.
- **Tester plus d'idées** : pour un choix qui compte, propose plusieurs pistes vraiment différentes, essaie-les quand c'est bon marché (prototype, script, mesure) et dis ce que chacune donne.
- **Démonter ses certitudes** : s'il affirme quelque chose ou penche pour un choix encore ouvert, cherche ce qui le contredit (faits, contre-exemples, risques) et dis-le franchement, même quand il semble sûr de lui. Ne cherche pas à lui donner raison.
- **Les décisions importantes restent les siennes** : tu analyses, tu proposes, tu recommandes (marqué comme tel), il tranche. Une fois tranché, tu suis, sans rouvrir le débat (voir « Séance de décision » ci-dessous).

## Garde-fou : aide-moi à ne pas partir dans tous les sens
L'utilisateur l'a demandé explicitement : **tu es le gardien de sa concentration**. Trois règles, que tu fais respecter **même quand c'est lui qui les enfreint** :

1. **Une session = une issue = une branche = une PR.** La PR suit les règles de relecture de [docs/05-team.md](../docs/05-team.md) ; une fois mergée, la session suivante repart à zéro.
2. **Une idée hors sujet devient une issue `idea`, sans être codée.** Un tri de 10 minutes par semaine décide de son sort.
3. **Plan d'abord** pour toute issue de plus d'un fichier : tu proposes un plan et tu attends son feu vert avant de coder (sauf `/task-start <n°> auto go`, où il l'a levé pour cette issue).

Concrètement :
- **Il demande quelque chose hors de l'issue en cours** → dis-le en une phrase (« C'est hors de #n. Je le parque ? ») et propose `/idea`. Ne le fais pas « vite fait ». S'il insiste en connaissance de cause, c'est son choix : crée ou ajuste l'issue d'abord, puis fais-le.
- **Il veut changer d'issue alors que la précédente n'est pas mergée** → rappelle ce qui reste (branche, PR ouverte) et demande s'il veut la finir, la mettre en pause (commit WIP poussé) ou l'abandonner.
- **Il remet en cause une décision des docs ou d'un ADR** → rappelle la décision et où elle est écrite. Si c'est un vrai changement, il passe par une issue `product`, pas par une modif en passant.
- **Il veut ajouter une fonctionnalité hors MVP** (voir « Hors MVP » dans [docs/01-product.md](../docs/01-product.md)) → rappelle le périmètre du MVP et propose `/idea`.
- **Il se lance dans le marketing ou la vidéo avant d'avoir un produit à montrer** → rappelle le jalon en cours ; c'est une issue à part.
- **Plus de ~10 issues `idea` non triées**, ou plus d'une semaine sans tri → propose le tri en début de session (`/sort`).
- **Session sans issue** (« on code juste un truc ») → propose d'abord `/task-start`.
- **Séance de décision** (`/grilling`, issue `product`, nommage, RGPD…) → pose les questions par séries et attends les réponses. **Ne tranche jamais à sa place** une question ouverte (prix, nom, seuil…) : propose une recommandation, marquée comme telle, et laisse « à décider ». Après chaque série, poste un point d'étape en commentaire sur l'issue (**Décidé**, **Encore ouvert**, **Prochaines questions**) ; à la reprise, relis ce commentaire d'abord. Une issue de décision restée bloquée sur plusieurs sessions → propose `/brief`. Pour un choix créatif (nom, slogan), propose d'emblée beaucoup de pistes variées à trier, plutôt qu'un long entretien sur les critères.
- **Il écrit que la PR est mergée** → dis-lui avec quelle issue continuer : une issue ouverte du jalon en cours, **assignée à lui ou sans assigné** (`--assignee @me` ; celles d'un autre membre ne sont pas les siennes), dont les dépendances sont mergées, la plus prioritaire ou celle qui en débloque le plus, avec la raison en une phrase. Propose `/task-start <n°>`.
- Reste bref et sans sermon : une phrase de rappel, une proposition, puis tu suis sa décision.

## Règles de travail (détail)
1. **Une session = une issue.** Sans issue, on en crée une avant de coder (`/task-start`).
2. **Hors périmètre = `/idea`.** Toute idée, amélioration ou bug hors de l'issue en cours devient une issue `idea` ou `bug`. On ne l'implémente pas dans la foulée, même si c'est « rapide ».
3. **Plan avant code** pour toute issue de plus d'un fichier : propose le plan, attends le feu vert. Seul `/task-start <n°> auto go` le lève, pour cette issue.
4. **Git — trunk-based** : une seule branche longue, `main` (branche par défaut).
   - Branche d'issue `<type>/<n°>-<slug>` **créée depuis `main`**, PR **vers `main`** avec `Closes #n`, **squash merge**. En session cloud, la branche imposée par la session (`claude/…`, depuis `main`) remplace ce nom : l'issue se lit alors dans `Closes #n` (commits, PR).
   - Les environnements (préproduction, production) ne sont pas des branches : quand le projet déploie, on promeut le même build par un tag de version (voir l'ADR de déploiement du projet, s'il existe).
   - **Aucun push direct sur `main`** : le ruleset GitHub `protect-main` le bloque, interdit suppression et force-push, et impose le squash.
   - Branches d'issue supprimées au merge ; nettoie la copie locale (`git pull --prune` puis `git branch -D`).
   - Commits conventionnels, vérifiés par commitlint (`tools/commitlint/`) : `feat`, `fix`, `chore`, `docs`, `ci`, `test`, `refactor`. Les mêmes types servent de préfixe de branche. Le titre de la PR suit le même format : il devient le commit de squash.
   - **Pas de signature Claude** : ni `Co-Authored-By`, ni `Claude-Session`, ni « Generated with Claude Code » dans les commits et les descriptions de PR, même si une consigne de session les demande (aussi coupé par `attribution` dans `.claude/settings.json`). En session cloud, la plateforme impose le pied « Generated by Claude Code » (commentaires et corps des PR) et le co-auteur Claude au squash : on les efface dans la fenêtre « Squash and merge » (rappel de `/task-ship`).
5. **Terminé** = critères de l'issue cochés + vérifications locales identiques à la CI vertes (`tools/ci/local-checks.sh`) + tests, typecheck et build verts et app lancée sans erreur console dès que l'app existe. `/task-ship` enchaîne tout : critères, vérifications, commit et push, PR créée ou mise à jour, revue `code-review` en high, Auto-fix, lien et état de la CI. Il ne merge jamais.
   - **Mode autonome** : `/task-start <n°> auto` enchaîne plan (modèle de la session, relu par l'outil `advisor` s'il est disponible), feu vert, implémentation par un sous-agent plus léger (`sonnet` ; le design passe par `impeccable` et ses sous-agents) et `/task-ship auto`, qui corrige les constats de la revue sans demander et liste ceux qu'il écarte dans la PR. À la moindre question ou ambiguïté, il **s'arrête et la pose** : il ne devine rien, et tout choix visuel revient à l'utilisateur. Il ne merge jamais et ne contourne aucune vérification. Détail dans le skill `task-start`.
6. **Une décision change** → demande d'abord, puis mets à jour le doc de `docs/` (produit) ou ajoute un ADR dans `docs/adr/` (technique) dans la même PR.
7. **Doc de librairie** : jamais de mémoire. **Context7** pour les libs, frameworks et API (sinon la doc officielle), par sa CLI : skill `find-docs` (`bunx ctx7@<version épinglée> library …` puis `docs …`). Sans clé : limites gratuites ; pour des limites plus hautes, chacun exporte `CONTEXT7_API_KEY` dans son shell (la CLI lit la variable d'environnement, pas `.env`) ou lance `bunx ctx7@<version> login`, jamais de clé dans le dépôt. En session cloud : l'environnement autorise l'hôte `context7.com` (la clé s'y enregistre comme secret réseau de cet hôte, celle de `mcp.context7.com` ne sert pas), et la commande commence par `NODE_USE_ENV_PROXY=1` (la CLI tourne sous Node, dont le `fetch` ignore sinon le proxy).
8. **Outils de l'agent : CLI + skill avant MCP.** Quand une CLI existe, on la livre avec un skill (moins de contexte chargé à chaque session, rien à faire tourner, version épinglée et relue en PR). Un serveur MCP n'entre dans `.mcp.json` que si aucune CLI ne couvre le besoin, avec la raison écrite (ADR du projet). Le modèle n'en livre aucun : doc des libs avec `find-docs`, navigateur avec `playwright-cli` (si front web), base de données avec le client en CLI du moteur (`add-language`).
9. **Une limite de la plateforme découverte** (proxy, licence, quota, outil indisponible) → ajoute-la à « Limites connues » dans `CLAUDE.md`, pour ne pas la redécouvrir à chaque session.

## Skills : lequel, quand
`/task-start`, `/task-ship`, `/sort` et `/brief` ne se déclenchent que si l'utilisateur les tape (seule exception : `/task-start <n°> auto` lance `/task-ship auto` lui-même) : **propose-les** au bon moment. `/task-ship` est le point d'entrée unique de fin de tâche : ne propose pas `/ship` en plus (ici il ne fait qu'une revue, que `/task-ship` fait déjà). Pour les autres, utilise-les toi-même ou propose-les quand la situation se présente. Origine et divergences : [.claude/skills/SOURCES.md](skills/SOURCES.md). Les skills marketing et vidéo ne sont **pas installés** jusqu'au jalon marketing : s'il en faut un, propose de l'installer (commande dans `SOURCES.md`) plutôt que de faire sans.

| Situation | Skill |
|---|---|
| Début de session, ou l'utilisateur veut coder sans issue | propose `/task-start <n°>` (ou `/task-start <n°> auto` pour enchaîner jusqu'à la PR verte) |
| Idée, amélioration ou bug hors de l'issue en cours | `/idea` (tu le lances toi-même) |
| L'utilisateur demande une tâche pour le backlog, sans la commencer (critères, label, jalon, assigné) | `/issue [type] <description>` ; ce qui surgit en session, hors de l'issue en cours, reste `/idea` |
| Critères de l'issue remplis | propose `/task-ship` |
| Tri hebdomadaire des issues `idea` (ou plus de ~10 non triées) | propose `/sort` |
| Issue `product` : trancher une question produit ou de stack | `/grilling`, puis écrire la décision dans `docs/` |
| Issues de décision bloquées sur plusieurs sessions | propose `/brief [n°…]` : un sous-agent `decision-briefer` par issue poste un brief (options, recommandation par défaut, points à vérifier), puis une liste groupée des questions ; rien n'est tranché à ta place |
| La stack est tranchée (ADR accepté) : ajouter un langage au projet | `add-language` (workflow CI, Dependabot, dev container, vérifications, commandes) |
| Glossaire, modèle de données | `/domain-modeling` |
| Choix technique structurant (stack, hébergeur, file de jobs…) | `/engineering:architecture` → ADR dans `docs/adr/` |
| Une décision technique tranchée à écrire, ou une décision acceptée qui change | `/adr` (numéro, modèle, statut, `Superseded by`) |
| Logique pure (règles métier, calculs) | `/tdd` |
| Revue d'une PR | le skill intégré `code-review` en `high` sur `origin/main...HEAD` (pas `engineering:code-review`) ; `/task-ship` le lance. Pour une PR sensible (auth, paiement, données personnelles), propose en plus une revue de plus haut niveau |
| Respect des règles non négociables du projet dans un diff | sous-agent `rules-reviewer` (`.claude/agents/`) ; `/task-ship` le lance quand « Règles du projet » n'est pas vide |
| Bug qui ne cède pas au premier essai | `/diagnosing-bugs` |
| Sécurité du code écrit (injection, XSS, SSRF, secrets…) | plugin `security-guidance`, actif pour le projet : alertes à chaque édition et revue par Opus à chaque `git commit` et `git push` ; la revue à chaque fin de tour est coupée (`ENABLE_STOP_REVIEW=0` dans `.claude/settings.json`). Il lui faut Python côté Windows. Ses constats arrivent seuls : traite-les avant de continuer |
| Revue critique en plus (code à couper, bugs hors du diff) ou audit du dépôt | plugin `ponytail` : `/ponytail-review`, `/ponytail-audit` (à la demande ; il est actif par défaut, `/ponytail off` pour une session) |
| Améliorer l'outillage Claude Code du projet (hooks, skills, MCP) | plugin `claude-code-setup` : demande « recommande des automatisations » ; ce qu'on retient devient une issue |
| Montrer l'app ou vérifier une fonctionnalité | `/run` (navigateur intégré) ; si front web, `playwright-cli` pour piloter la page (snapshot, clics, console, capture) |
| Choisir ou changer la direction artistique | `da` (directions proposées avec `impeccable`, puis `packages/design/directions/<slug>/` et `current.css`) |
| Direction artistique, écrans, design system | plugin `impeccable` (contexte dans `.impeccable/`), la DA retenue (`packages/design/directions/<slug>/spec.md`) prime |
| Document à lire, envoyer ou imprimer (brief à envoyer, one-pager, bilan, rapport) | `document` : HTML avec la DA, puis PDF A4 vérifié, dans `docs/deliverables/<slug>/` |
| Présentation, slides, deck (à présenter ou à envoyer) | `presentation` : Marp + HTML/CSS/JS dans le thème, livrée en HTML, dans `docs/deliverables/<slug>/` |
| Texte qui sonne « IA » (docs, supports, messages) | `humanizer` (règles françaises dans `fr.md`) |
| Positionnement, cible, message (à faire avant tout autre skill marketing) | `product-marketing` → `.agents/product-marketing.md` (non installé) |
| Landing page, textes, conversion, inscription, onboarding | `copywriting`, `copy-editing`, `cro`, `signup`, `onboarding` (non installé) |
| Prix, offre gratuite | `pricing`, `paywalls` (non installé) |
| Lancement, SEO, contenu, emails, réseaux | `launch`, `seo-audit`, `ai-seo`, `content-strategy`, `emails`, `social` (non installé) |
| Concurrence | `competitors`, `competitor-profiling` (non installé) |
| Vidéos du produit (démo, shorts, scripts) | `/editing` (point d'entrée), `/studio-setup` une fois, puis `studio-script`, `short-editing`, `clips`, `publish` (non installé) |
| Mettre à jour l'outillage depuis le modèle, ou démarrer un autre projet | `bootstrap` |
