---
name: bootstrap
description: Démarre un projet depuis le modèle de projet, convertit un projet existant au modèle, ou met à jour un projet vers une nouvelle version du modèle. À utiliser quand on dit « nouveau projet depuis le modèle », « passe ce dépôt au modèle », « mets à jour depuis le modèle » ou qu'on parle de `.template-version`.
---

# bootstrap

Le modèle de projet est un dépôt GitHub privé. Ce qu'il copie et comment il le suit est écrit dans son `template/manifest.yml` ; le script `tools/template/render.ts` du modèle fait le travail. **Ce skill ne copie rien à la main** : il pose les questions, lance le script, résout les conflits avec l'utilisateur et vérifie.

- `managed` : suivi par les mises à jour. Un fichier que le projet n'a pas touché est remplacé ; un fichier touché est un **conflit**, jamais écrasé.
- `seed` : écrit une fois s'il manque, puis il appartient au projet.
- Hors manifeste (`apps/`, ADR du projet, livrables…) et chemins listés sous `exclude:` dans `.template-answers.yml` : jamais lus ni écrits.

Le projet garde deux fichiers à sa racine, commités : `.template-version` (le tag, ex. `v0.3.0`) et `.template-answers.yml` (dépôt du modèle, paramètres, options).

## 0. Accès (avant toute question)
1. Le dépôt du modèle : lu dans `.template-answers.yml` (`template:`), sinon demandé (`<owner>/<repo>`). Vérifie `gh api repos/<owner>/<repo> --jq .full_name`. En session cloud, attache-le d'abord (outil `add_repo`, lecture), mais ne lance pas la commande de clone qu'il propose (`--depth 1`, dans le dossier de travail) et n'appelle pas `register_repo_root` : le `CLAUDE.md` du modèle se chargerait dans la session du projet. Clone comme au point 2.
2. Clone **complet** (pas `--depth 1` : il faut l'historique pour `git log` entre deux tags) dans un dossier temporaire hors du projet et hors du dossier de travail : `git clone https://github.com/<owner>/<repo>.git <tmp>/template`. Version cible : le dernier tag, `git -C <tmp>/template tag --sort=-v:refname | head -1`, sauf si l'utilisateur en demande une autre. Pas de tag : arrête-toi et dis-le.
3. Exporte la version cible proprement (sans fichiers ignorés) : `mkdir <tmp>/next && git -C <tmp>/template archive <tag> | tar -x -C <tmp>/next`. Le script se lance avec **bun** (dev container ou poste).
4. Si une étape échoue (droits, réseau), arrête-toi et dis ce qui bloque ; ne reconstitue jamais le modèle de mémoire.

## 1. Quel mode
| Le projet a… | Mode |
|---|---|
| un `.template-answers.yml` | **mise à jour** (§4) |
| du contenu, sans `.template-answers.yml` | **conversion** (§3) |
| rien (dossier vide ou dépôt neuf) | **nouveau projet** (§2) |

Annonce le mode en une phrase avant de continuer.

## Les questions (nouveau projet et conversion)
**Toutes en un seul message**, sous forme de tableau : paramètre, question, ta proposition (marquée « recommandé » quand tu en as une, tirée du dépôt ou de la conversation), et l'utilisateur corrige ce qu'il veut. Ne pose jamais une question à la fois. Les paramètres et options sont ceux du `template/manifest.yml` de la version cible (lis ses commentaires), à ce jour :

| Paramètre | Question |
|---|---|
| `PROJECT_SLUG` | nom technique, kebab-case |
| `PROJECT_TITLE` | nom affiché |
| `PROJECT_PITCH` | une phrase : pour qui, pour quoi |
| `GITHUB_OWNER`, `GITHUB_REPO` | où vit le dépôt |
| `CURRENT_MILESTONE` | premier jalon (ex. « Phase 1 — cadrage ») |
| `TEAM_MEMBERS` | membres et rôles, mis en lignes de tableau `\| @login \| rôle \|` |
| `TRIAGE_OWNER` | qui tranche le tri des idées |
| `LEGAL_NOTICE` | mention légale des documents et slides (vide si aucune) |
| `LICENSE` | `none` (recommandé pour un dépôt privé), `MIT`, `Apache-2.0` |
| `HAS_WEB_FRONT` | une interface web ? |
| `HAS_PERSONAL_DATA` | des données personnelles ? |
| `HAS_TEAM` | plusieurs personnes ? |

**Nouveau projet en session cloud** : sous le tableau, demande aussi l'accord pour pousser le premier commit directement sur `main` (sans accord, la plateforme ne permet que la branche `claude/…`). Sans proposition ni « recommandé » : il faut un oui ou un non explicite, qu'un « ok pour tout » ne vaut pas. Ce n'est pas un paramètre : il ne s'écrit pas dans `.template-answers.yml`.

Puis écris `.template-answers.yml` :
```yaml
template: <owner>/<repo du modèle>
params:
  PROJECT_SLUG: …
  # tous les paramètres, chaînes entre guillemets si elles contiennent « : » ou « # »
options:
  HAS_WEB_FRONT: true
  HAS_PERSONAL_DATA: false
  HAS_TEAM: true
exclude: []   # chemins du modèle que le projet refuse (un dossier finit par /)
```

## 2. Nouveau projet
1. **En session cloud, d'abord** : `git branch --show-current` donne la branche `claude/…` de la session et `git rev-parse --verify -q HEAD` ne donne rien (aucun commit). Sinon (pas de dépôt, autre branche, dépôt GitHub non vide), arrête-toi avant le rendu et dis-le : le dépôt doit être créé vide. Puis questions, et `.template-answers.yml` à la racine du projet.
2. `bun <tmp>/next/tools/template/render.ts sync --template <tmp>/next --project .` : tout doit être `add`.
3. `echo <tag> > .template-version`.
4. Installation : `git init -b main` si besoin (en session cloud, jamais : le dépôt est déjà cloné sur une branche `claude/…` sans commit ; on y reste, `main` naîtra sur GitHub au push du point 7), `git config core.hooksPath .githooks`, `(cd tools/commitlint && bun install)`.
5. **Sous Windows avec WSL** : écris dans `.claude/settings.local.json` (non suivi) les permissions de lecture git sous leur forme exacte, avec la distribution et le dossier de l'utilisateur (`<dossier>` écrit avec `~` sous le home) , chacune sous la même forme complète : `wsl.exe -d <distro> -- zsh -lic 'cd <dossier> && git status'`, puis `git status --short`, `git diff`, `git diff --stat`, `git branch --show-current` et `git log --oneline -10`. Jamais de joker `*` dans la chaîne passée à `zsh -lic` : il autoriserait n'importe quelle commande ajoutée après. Ailleurs, rien.
6. Vérifie : `bash .githooks/test.sh`, `bash tools/claude/hooks/test.sh`, `bun test tools/template/`, et `grep -rnE '\{\{[A-Z][A-Z0-9_]*\}\}' --exclude-dir=node_modules --exclude-dir=.git .` ne trouve rien hors de `tools/template/`.
7. Premier commit sur `main` (en session cloud, sur la branche `claude/…`) : `chore: start from project template <tag>`. Puis, si le dépôt GitHub existe et qu'il est vide : **dis à l'utilisateur** que tu pousses directement sur `main` (seul push direct permis, avant la protection) et que Dependabot peut ouvrir des PR dès ce push, parfois en une minute, car les versions épinglées au tag sont déjà en retard : il les laisse ouvertes jusqu'à la fin de l'initialisation (protection de `main` et réglages du dépôt faits), puis les traite comme les autres PR. Pousse (en session cloud, voir ci-dessous), puis `tools/template/setup-repo.sh <owner>/<repo> "<jalon>"`. **En session cloud, préviens avant de le lancer** : le proxy refusera les réglages du dépôt et le ruleset, qui se feront à la main dans GitHub ; seuls les labels et le jalon seront créés. Si le script s'arrête sur un refus, garde les étapes manuelles qu'il affiche : ton dernier message les reprend mot pour mot (point 9).
   **Push en session cloud** : il faut l'accord explicite demandé avec les questions. Avec lui : `git push origin HEAD:main` **d'abord** (le premier push d'un dépôt vide fixe la branche par défaut : poussée en premier, la branche `claude/…` le deviendrait), puis `git push -u origin <branche claude/…>`, au même commit ; jamais `git push` seul. Sans lui : redemande une fois, en disant que le rendu n'existe que dans le conteneur et sera perdu avec lui ; si c'est encore non, ne pousse rien (pas même la branche `claude/…`), ne lance pas `setup-repo.sh` et arrête-toi en le disant.
8. Propose la suite, dans cet ordre : définir le produit (`docs/01-product.md`, issue `product`, `/grilling`), puis choisir la stack (issue `product`, ADR, `add-language`) et une DA (`da`).
9. **En session cloud, arrête-toi après la liste « Avant de dire « terminé » »** : ne tranche ni le produit ni la stack. Cette session n'a chargé ni le `CLAUDE.md` et la méthode du projet, ni ses skills et ses hooks, ni son `.claude/settings.json` : le travail fait ici se ferait sans ses garde-fous. Ton dernier message reprend mot pour mot les étapes manuelles affichées par `setup-repo.sh` (toujours le cas en session cloud), rappelle de laisser les PR Dependabot ouvertes jusqu'à ce que ces étapes soient faites, puis dit à l'utilisateur d'ouvrir une nouvelle session sur le projet avant la première issue.

## 3. Conversion d'un projet existant
Principe : **ne rien débrancher**. Le projet garde ses fichiers, sa CI, ses règles ; le modèle s'ajoute à côté.
1. Une issue et une branche, comme toute tâche (`/task-start`).
2. Questions, en pré-remplissant depuis le dépôt (README, `CLAUDE.md`, `docs/`, `gh api repos/<owner>/<repo>`). Puis `.template-answers.yml`.
3. **À blanc d'abord** : `render.ts sync --template <tmp>/next --project . --dry-run --verbose`. Montre le rapport groupé : `add` (nouveaux fichiers), `keep` (seeds déjà là, gardés), `conflict` (le projet a déjà ce fichier, différent). Attends le feu vert.
4. **Doublons** : un fichier `add` qui fait double emploi avec un fichier du projet (même numéro de doc, ADR du modèle déjà couvert par un ADR du projet, autre nom pour le même rôle) va dans `exclude:`, avec l'accord de l'utilisateur ; sinon il reviendrait à chaque mise à jour. Les ADR du modèle (`0001`, `0002`) ne doivent pas prendre un numéro déjà utilisé par le projet : exclus-les si le projet a déjà des ADR et note les leurs qui couvrent le même sujet. Relance à blanc.
5. Lance sans `--dry-run`. Le script donne le dossier rendu (`rendered <dir>`).
6. **Chaque conflit**, un par un ou par groupe évident : `diff -u <fichier> <dir>/<fichier>`, puis propose : garder le projet, prendre le modèle, ou fusionner (le cas normal : on ajoute ce que le modèle apporte sans retirer ce qui est propre au projet). L'utilisateur décide.
7. Ce que le script ne fait pas, à faire et à cocher :
   - `CLAUDE.md` existant (seed, donc gardé) : il n'importe pas la méthode. Propose d'ajouter la section « Méthode » du modèle (les lignes `@.claude/method.md`, et `@.claude/web.md` / `@.claude/privacy.md` selon les options) et de retirer de `CLAUDE.md` ce qui est désormais dans ces fichiers ; garde tout ce qui est propre au projet (règles non négociables, commandes, statut).
   - `tools/secrets/patterns.txt` et `.gitleaks.toml` : ajoute les formats de clé propres au projet (ceux que ses anciens hooks bloquaient).
   - Hooks et CI du projet gardés en conflit : tant qu'ils ne lisent pas `tools/secrets/patterns.txt`, ce fichier ne sert à rien ; fusionne-les avec ceux du modèle ou dis-le.
   - Langages déjà là : leur CI reste ; range les vérifications locales dans `tools/ci/checks.d/` (skill `add-language`, points 3 et 8).
   - Vérifications obligatoires du ruleset : les noms des jobs génériques ont pu changer (`Outillage`…) ; liste ceux à ajouter ou retirer, l'utilisateur les change dans GitHub.
   - PR Dependabot : au merge de la conversion, `.github/dependabot.yml` arrive sur `main` et Dependabot peut ouvrir des PR tout de suite ; préviens l'utilisateur de les laisser ouvertes jusqu'à ce que ces vérifications obligatoires soient à jour, puis de les traiter comme les autres.
8. `.template-version`, vérifications du §2 point 6, `tools/ci/local-checks.sh`, puis `/task-ship`.

## 4. Mise à jour
1. Une issue et une branche (`/task-start`), titre « Mettre à jour le modèle de projet vers <tag> ».
2. Version actuelle : `.template-version` (`A`). Cible : `B`. Si `A` = `B`, dis-le et arrête-toi, sauf si l'utilisateur vient de changer une option : alors saute le point 3, et `A` sert aussi de base au point 4.
3. **Ce qui change** : `git -C <tmp>/template log --format='- %h %s%n%b' A..B`. Résume-le, et **annonce en premier les changements cassants** (`!` après le type, ou `BREAKING CHANGE:` dans le corps) avec ce qu'ils demandent au projet.
4. Exporte aussi l'ancienne version : `mkdir <tmp>/base && git -C <tmp>/template archive A | tar -x -C <tmp>/base`.
5. Nouveaux paramètres ou options dans le manifeste de `B` absents de `.template-answers.yml` : pose-les (même tableau), ajoute-les.
6. À blanc : `render.ts sync --template <tmp>/next --project . --base <tmp>/base --dry-run`, montre le rapport (`update`, `add`, `delete`, `conflict`), puis lance pour de vrai.
7. Conflits : comme au §3 point 6. Un conflit sur un fichier que le projet adapte souvent (`.claude/settings.json`, `.github/dependabot.yml`, `.devcontainer/`) est attendu : on fusionne.
   Puis les imports du modèle dans `CLAUDE.md` (seed, que le script ne touche pas) : `@.claude/web.md` et `@.claude/privacy.md` sont présents, sous `@.claude/method.md`, si et seulement si le fichier existe. Ne touche à aucun autre import.
8. `echo B > .template-version`, vérifications du §2 point 6, `tools/ci/local-checks.sh`, puis `/task-ship`.

## Avant de dire « terminé »
- [ ] `.template-version` et `.template-answers.yml` écrits et commités.
- [ ] Aucun conflit laissé sans décision ; aucun paramètre `{{…}}` restant hors de `tools/template/`.
- [ ] Tests des hooks, de commitlint et de `render.ts` verts (et `local-checks.sh` en conversion et en mise à jour).
- [ ] Nouveau projet : dépôt configuré (`setup-repo.sh`), ou étapes manuelles qu'il a affichées reprises mot pour mot dans le dernier message (toujours le cas en session cloud).
- [ ] Conversion : la liste du §3 point 7 cochée ou laissée à l'utilisateur, dite explicitement.
- [ ] Dossiers temporaires du modèle supprimés.
