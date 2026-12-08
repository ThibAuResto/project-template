# Sources des skills du projet

| Skills | Source | Version |
|---|---|---|
| Marketing (`product-marketing`, `copywriting`, `cro`, `seo-audit`, `pricing`, `launch`, `onboarding`… 53 skills), **non installés** (voir plus bas) | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) (MIT) | `2bf95ed` |
| Vidéo (`editing`, `studio-setup`, `studio-script`, `short-editing`, `clips`, `broll`, `steal`, `vox`, `publish`… 13 skills), **non installés** (voir plus bas) | [melvynx/video-agent-skills](https://github.com/melvynx/video-agent-skills) | `f454292` |
| `modern-web-guidance` (**si front web** ; guides web modernes de Chrome, Edge, Firefox et MDN ; la CLI vient du registre npm, lancée avec `bunx`) | [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) (Apache-2.0) | npm `1.0.2` (CLI et skill, épinglé ; à l'origine `2b4aa13`) |
| `gdpr-data-handling` (**si données personnelles** ; RGPD : consentement, minimisation, effacement, conservation ; installé par `skills add` : vrai dossier dans `.agents/skills/`, lien symbolique ici, version suivie dans `skills-lock.json`) | [wshobson/agents](https://github.com/wshobson/agents) | `c96b5f6` |
| `grilling`, `tdd`, `domain-modeling`, `diagnosing-bugs` (sans leur dossier `agents/`, propre à OpenAI) | [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) | `fe3b143` |
| `idea`, `task-start`, `task-ship` | adaptés d'onmyo | — |
| `sort`, `adr`, `issue`, `da`, `add-language`, `bootstrap`, et le sous-agent `rules-reviewer` (`.claude/agents/`) | écrits pour le modèle de projet | — |
| Plugin `ponytail` (`/ponytail`, `/ponytail-review`, `/ponytail-audit`, `/ponytail-debt`, `/ponytail-gain`, `/ponytail-help`) : activé pour le projet dans `.claude/settings.json` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) | 5.3.3 (tag `v5.3.3`, épinglé par SHA dans `ref`) |
| Plugin `security-guidance` (alertes à l'édition, revue par Opus au `git commit` et `git push` ; revue à chaque fin de tour coupée par `ENABLE_STOP_REVIEW=0`) : activé pour le projet dans `.claude/settings.json`. Python requis côté Windows ; au premier lancement, il installe l'Agent SDK dans `~/.claude/security/` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | 2.0.21 |
| Plugin `claude-code-setup` (`claude-automation-recommender`) : activé pour le projet dans `.claude/settings.json` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | 1.0.0 |
| Skills d'Emil, **si front web** (`emil-design-eng`, `animate`, `animation-performance`, `animation-vocabulary`, `apple-design`, `break-ui`, `choreograph`, `find-animation-opportunities`, `gestures`, `improve-animations`, `learn-taste`, `prototype`, `remove-animations`, `review-animations`) | [emilkowalski/skills](https://github.com/emilkowalski/skills) (MIT) | `cdc447a` |
| Plugin `impeccable` (skill `/impeccable` et ses commandes, sous-agents, hook qui scanne chaque fichier UI édité) : activé pour le projet dans `.claude/settings.json`, contexte dans `.impeccable/` | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (Apache-2.0) | 4.12.1 (tag `skill-v4.12.1`, épinglé par SHA dans `ref`) |
| `humanizer` (`SKILL.md` et `LICENSE` seulement : sans son plugin, ses scripts ni son dossier `agents/` ; ajout local : `fr.md` et une ligne dans `SKILL.md` qui y renvoie, à remettre à chaque mise à jour) | [blader/humanizer](https://github.com/blader/humanizer) (MIT) | 4.0.0 (`a32f244`) |

Non repris de modern-web-guidance : `chrome-extensions` (hors sujet).

Non repris d'Emil : `mobile-native` (cible desktop, voir `.claude/web.md`), `pick-ui-library` et `ask-sonner` (bibliothèques React), `ask-emil` (aiguillage vers des skills non repris), `animate-expo` et `write-swift` (natif).

## Skills marketing et vidéo : non installés
Ils ne servent pas avant d'avoir un produit à montrer, et la description de chaque skill de `.claude/skills/` est chargée dans le contexte de toutes les sessions. Ils ne sont donc pas copiés. Les installer au jalon marketing, en tout ou en partie :

```sh
git clone https://github.com/coreyhaines31/marketingskills.git /tmp/marketingskills
git -C /tmp/marketingskills checkout 2bf95ed
cp -r /tmp/marketingskills/skills/<skill> .claude/skills/
# vidéo : https://github.com/melvynx/video-agent-skills.git, commit f454292, même dossier skills/
```

Le tableau des skills de `.claude/method.md` les cite déjà, marqués « non installé ». Les règles de divergence ci-dessous s'appliquent dès qu'ils sont installés.

Mise à jour : recloner le dépôt source et recopier ici **seulement les skills listés** dans le tableau (pas les « non repris »), puis mettre à jour la version.
Les plugins ne sont pas copiés : `.claude/settings.json` déclare leur marketplace et les active, Claude Code les installe à l'ouverture du projet (mise à jour : `/plugin`). `impeccable` et `ponytail` sont épinglés (`ref` = SHA du tag) ; `/plugin` ne met à jour que les autres.

## Mise à jour des versions épinglées
Dependabot ne les voit pas : on les change à la main dans le modèle, quand quelqu'un le décide ; les projets les reçoivent par la mise à jour du modèle (skill `bootstrap`).
- **ponytail, impeccable** : prendre le SHA du nouveau tag (`git ls-remote --tags <dépôt>`), le mettre dans `ref` de `.claude/settings.json`, puis changer la version dans le tableau.
- **modern-web-guidance** : la CLI et la copie du skill avancent ensemble, donc on ne reclone pas le dépôt Git (ligne « Mise à jour » plus haut). Prendre la version npm X, recopier le skill de ce paquet (`https://registry.npmjs.org/modern-web-guidance/-/modern-web-guidance-X.tgz`, dossier `skills/modern-web-guidance/`, sans les fichiers de la CLI : `*.mjs`, `*.mjs.map`, `gen/`, `watchdog/`, `package.json`, `skill-version.txt`), refaire `@latest` → `@X` avec sed dans le dossier, mettre `version=` à jour dans `tools/claude/hooks/allow-web-guidance.sh`, puis la version du tableau. `bash tools/claude/hooks/test.sh` vérifie la concordance.

## Quand un skill diverge du projet, le projet prime
- **Skills d'Emil** : écrits pour React et Motion (`@base-ui/react`, `useMotionValue`, `useReducedMotion`…). Si l'app n'est pas en React, on garde leurs décisions (faut-il animer, courbe, durée, interruption) et on les applique avec la plateforme d'abord (CSS, View Transitions, Web Animations), selon `.claude/web.md` (plateforme, puis lib, puis code maison). Quand un skill renvoie à `pick-ui-library` (non repris), on suit cette même règle : plateforme, puis `modern-web-guidance`, puis une lib compatible avec le framework. `learn-taste` n'écrit pas de `DESIGN.md` : une règle de goût va dans la spec de la DA (`packages/design/directions/`) ou dans `.impeccable/`.
- **Skills de Matt Pocock** (`domain-modeling`, `tdd`, `diagnosing-bugs`) : ils parlent d'un `GLOSSARY.md` à la racine et de leur propre format d'ADR (`ADR-FORMAT.md`, `GLOSSARY-FORMAT.md`). Ici, le glossaire est [docs/04-glossary.md](../../docs/04-glossary.md) et les ADR suivent [docs/adr/template.md](../../docs/adr/template.md) : on n'en crée pas d'autre, et on ne supprime pas un ADR remplacé (on change son statut). `grilling` sert aux issues `product` ; la décision tranchée s'écrit dans `docs/`.
- **bun, jamais npm ni npx** : plusieurs skills (`modern-web-guidance`, `studio-setup`, `video`, `vox`, `codex-images`, `ai-seo`, `reverse-engineer-marketing`) écrivent `npx` ou `npm`. On ne modifie pas leurs fichiers (pour pouvoir les mettre à jour ; seule exception, mécanique et refaite à chaque mise à jour : `@latest` devient la version épinglée dans `modern-web-guidance`) : on traduit à l'exécution, `npx -y <outil>` → `bunx <outil>`, `npm install` → `bun install`, `npm run` → `bun run`. Vérifié : `bunx modern-web-guidance@1.0.2 search` fonctionne et ne laisse rien dans le projet.
- **Contexte produit** : les skills marketing lisent d'abord `.agents/product-marketing.md`. Le créer avec `/product-marketing` à partir du README et de `docs/`, pas en inventant.
- **Marques tierces** : tout contenu marketing (site, vidéo, visuels) respecte les « Règles du projet » de `CLAUDE.md` (mention légale, pas de logo ni d'asset tiers détourné).
- **Vidéo** : les skills vidéo travaillent dans `video-agent/` (à ajouter au `.gitignore` pour les rushs et rendus). Les installeurs `curl … | sh` qu'ils proposent (Treg, deno, uv) se lancent seulement après accord de l'utilisateur. Rien n'est publié sans son oui.
- **modern-web-guidance** : ses guides sont en HTML/CSS/JS vanilla, à adapter au framework choisi sans retirer la fonctionnalité moderne. La politique de support navigateur de `.claude/web.md` prime sur son défaut. La DA courante (`packages/design/current.css`, spec dans `packages/design/directions/`) et `impeccable` priment pour le visuel ; ce skill décide du *comment* (API, accessibilité, perf).
- **Outils payants** (Treg, ElevenLabs, données SEO) : annoncer le coût avant tout appel.
- **ponytail** : il pousse vers la solution la plus courte (YAGNI, bibliothèque standard d'abord). Les règles de `.claude/method.md` priment : plan d'abord, puis plateforme, puis lib, puis code maison, et jamais de tests, de validation, d'i18n ni d'accessibilité retirés pour faire court. La revue de fin de tâche reste `code-review` en high via `/task-ship` ; `/ponytail-review` et `/ponytail-audit` sont des revues en plus, à la demande. Ses hooks lancent `node` à chaque session et chaque message, et écrivent hors du dépôt (`~/.claude/.ponytail-active`, `~/.config/ponytail/`). Le registre des tâches (`ledger`) reste local ; on ne renseigne pas `webhookUrl` (rien ne doit sortir de la machine). Le désactiver pour une session : `/ponytail off`.
- **claude-code-setup** : lecture seule, il recommande des automatisations (hooks, skills, MCP, sous-agents). Toute recommandation retenue devient une issue, pas une modif en passant.
- **humanizer** : écrit pour l'anglais. Pour un texte en français, `fr.md` (ajout local) donne la forme française de ses motifs et les règles de grammaire et de typographie qui priment. Il passe sur tout le texte des slides de la synthèse hebdo (`tools/claude/weekly-summary.md`, si équipe).
