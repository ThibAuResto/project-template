# Mise à jour

Une issue et une branche (`/task-start`), « Mettre à jour le modèle de projet vers <tag> ».

La version actuelle `A` est dans `.template-version`, la cible `B`. `A` = `B` : rien à faire, sauf si une option vient de changer (alors `A` sert de base).

Dis ce qui change : le `git log A..B` du modèle, résumé, les changements cassants en premier (`!` après le type, ou `BREAKING CHANGE:`) avec ce qu'ils demandent au projet.

Un nouveau paramètre ou une nouvelle option du manifeste de `B` se pose d'abord (même tableau que pour un nouveau projet) et s'écrit dans `.template-answers.yml` : le script traite une option absente comme fausse, sans rien dire.

Les skills ont changé de dossier (#141) : dans `exclude:` de `.template-answers.yml`, remplace chaque `.claude/skills/<nom>/` par `.agents/skills/<nom>/` et `.claude/skills/<nom>`, sinon le skill écarté revient.

Fais le rendu à trois avec `--base` (l'export de `A`), à blanc puis pour de vrai : `update`, `add`, `delete`, `conflict`. Puis `.template-version` passe à `B`. Les conflits se traitent comme en conversion ; ceux sur `.claude/settings.json`, `.github/dependabot.yml` ou `.devcontainer/` sont attendus : on fusionne.

Si le rendu ajoute `.github/CODEOWNERS` (`HAS_TEAM`) : un `CODEOWNERS` à la racine ou dans `docs/` n'est plus lu par GitHub, qui lit d'abord `.github/` ; fusionne-le dans le nouveau, puis supprime-le. Et le ruleset `protect-main` importé avant n'exige pas la relecture des propriétaires : donne l'étape à faire à la main (en-tête du fichier).

**Instructions dans `AGENTS.md`** (Codex, #141). Si le `CLAUDE.md` du projet contient plus que `@AGENTS.md`, le projet date d'avant : le script vient d'ajouter un `AGENTS.md` rempli par le modèle, ou a gardé celui du projet. Le contenu de `CLAUDE.md` passe dans `AGENTS.md` : garde du modèle le titre, la phrase de présentation et le paragraphe « Codex, ou tout agent autre que Claude Code », puis tout ce que le projet avait écrit, sans rien perdre ni résumer ; un `AGENTS.md` propre au projet s'y fusionne. `CLAUDE.md` ne garde que la ligne `@AGENTS.md`. Montre le diff et attends l'accord avant de commiter, parce que ces instructions sont celles du projet. Déplace aussi ses propres skills (`conversion.md`), et dans son `.gitleaks.toml` remplace `^\.claude/skills/` par `^\.(claude|agents)/skills/`, sinon le skill `modern-web-guidance` déplacé peut faire échouer gitleaks. Avec `HAS_TEAM`, ajoute à son `.github/CODEOWNERS` les lignes `/AGENTS.md`, `/CLAUDE.md`, `/.agents/` et `/.codex/`. Dis enfin à l'utilisateur que chaque personne qui se sert de Codex approuve une fois les hooks sur sa machine (`codex` dans le projet, puis `/hooks`), et de nouveau quand `.codex/hooks.json` change.

Dans `AGENTS.md`, que le script ne touche plus une fois écrit, `@.claude/web.md` et `@.claude/privacy.md` sont importés, sous `@.claude/method.md`, si et seulement si le fichier existe. Aucun autre import ne change.
