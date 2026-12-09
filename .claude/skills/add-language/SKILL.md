---
name: add-language
description: Ajoute un langage ou une app au projet (TypeScript, Go, Python… dans apps/ ou packages/) avec tout ce que le modèle attend autour — job de CI, vérification locale, Dependabot, dev container, commandes de CLAUDE.md, vérification obligatoire. À utiliser quand l'ADR de la stack est accepté (en solo, il peut l'être dans la même PR) et qu'on crée le squelette d'une app, ou qu'un nouveau langage arrive.
---

# add-language

Le modèle de projet ne livre aucun langage : chacun arrive avec ce skill, une fois la stack décidée (issue `product` puis ADR). Il suit la règle « un squelette par langage, pas encore de fonctionnalité » : une app qui démarre, un test qui passe, et l'outillage autour.

## Avant de commencer
- La décision est écrite dans un ADR qui nomme le langage, l'outil de build, le linter et le gestionnaire de paquets, et cet ADR est accepté ; en solo, il peut l'être dans la même PR que le squelette, comme le dit `docs/05-team.md` (« Cycle d'un ADR »). Sinon, propose `/grilling` puis `/adr` d'abord.
- Plan d'abord : liste les fichiers ci-dessous avec ce que tu y mets, et attends le feu vert.
- La doc des outils (versions, options) vient de Context7 (skill `find-docs`) ou de la doc officielle, jamais de mémoire.

## Ce qu'il faut toucher (un langage = tous ces points)
1. **Le squelette** dans `apps/<nom>/` ou `packages/<nom>/` : manifeste du paquet, un point d'entrée, un test, la config du linter et du typage stricts. Le gestionnaire de paquets JS reste **bun** (`bun.lock` seul lockfile). Les sorties de build de l'app (`dist/`, `build/`…) vont de préférence dans un `.gitignore` local de l'app, qui n'est jamais en conflit avec le modèle ; le `.gitignore` racine reste possible.
2. **La CI** : `.github/workflows/ci-<langage>.yml` (un par langage, comme le disent `ci.yml` et `.claude/rules/workflows.md`), sur le modèle de `ci.yml` : `permissions: {}` en tête et droits par job, actions épinglées par SHA (avec la version en commentaire), `persist-credentials: false` sur chaque checkout, versions d'outils lues depuis le dépôt (fichier de version, manifeste), pas recopiées. Un job nommé en français : `<Nom> (<langage>)` — lint, typage, tests, build.
3. **La vérification locale** : `tools/ci/checks.d/<langage>.sh` (exécutable, `set -euo pipefail`) qui lance exactement les mêmes commandes que le job `<Nom> (<langage>)`, sans l'audit des dépendances, qui interroge le réseau et reste en CI ; `tools/ci/local-checks.sh` le lance tout seul. Il doit passer shellcheck.
4. **Les dépendances** : une entrée dans `.github/dependabot.yml` (écosystème, dossier, rythme hebdomadaire, `cooldown` de 7 jours comme les autres) ; s'il existe un outil standard (`bun audit`, `uv audit`, `govulncheck`…), l'audit du langage est un job `Dépendances <langage> (<outil>)` de `ci-<langage>.yml` (le langage dans le nom, pour ne pas doubler `Dépendances (bun audit)` de `security.yml`). Il ne va pas dans `security.yml` : le modèle le met à jour, et l'audit a sa place dans un fichier du projet (DECISIONS Q27), alors que Dependabot et le dev container n'ont qu'un fichier possible. `ci-<langage>.yml` se déclenche aussi par `schedule` (un `cron` hebdomadaire, comme `security.yml`) et `workflow_dispatch`, pour que l'audit tourne chaque semaine sans PR ; les autres jobs portent `if: github.event_name != 'schedule'`, pour ne pas relancer lint, tests et build chaque semaine.
5. **Le dev container** : l'outil dans `.devcontainer/Dockerfile` (règles de `.claude/rules/dockerfile.md` : image épinglée par tag et digest, étape nommée `FROM … AS <nom>` ; le workflow lit la version dans le `Dockerfile` avec `tools/ci/pinned-version.sh <nom>`, comme bun et uv, plutôt que de la réécrire : Dependabot n'a qu'un fichier à monter ; s'il doit l'épingler lui-même, sa variable s'appelle `<NOM>_VERSION`, pour que `tools/ci/check-versions.sh` les compare), et un service dans `compose.yaml` s'il en faut un (base de données). Reconstruis-le et vérifie que les commandes tournent dedans.
6. **Les outils de l'agent pour la stack** (règle 8 de `.claude/method.md`) : CLI + skill avant MCP. Si le framework ou le langage a une CLI utile à l'agent (générateur, inspection, migrations), documente-la dans `CLAUDE.md` (« Commandes ») ou un skill. Un serveur MCP propre à la stack n'entre dans `.mcp.json` que si aucune CLI ne couvre le besoin, avec la raison dans l'ADR de la stack. **Base de données** : pas de MCP ; le client en CLI du moteur (`psql`, `sqlite3`, `mysql`…) dans le dev container, branché sur `$DATABASE_URL` (dans `.env`), et sur la base de dev seulement, jamais la production ; la commande va dans `CLAUDE.md` (« Commandes »).
7. **Les hooks Claude** : si le langage a un lockfile qui n'est pas déjà dans `tools/claude/hooks/guard-lockfiles.sh`, ajoute-le (et un test dans `test.sh`).
8. **CLAUDE.md**, section « Commandes » : install, tout vérifier, par morceau, lancer en dev. Section « Statut » : la stack.
9. **La vérification obligatoire** : ajoute le nom du job `<Nom> (<langage>)` au ruleset `protect-main` de GitHub avec `tools/template/require-check.sh <owner>/<repo> "<Nom> (<langage>)"`, jamais à `tools/template/protect-main.json`. Ne le fais qu'une fois la PR mergée et le job passé sur `main`, pas avant (ADR 0002) : les autres PR ouvertes, sans ce job, resteraient bloquées. Avant le merge, dis à l'utilisateur que ce sera à faire juste après. Si le script s'arrête (droits, proxy en session cloud), reprends mot pour mot l'étape manuelle qu'il affiche dans ton message à l'utilisateur. Le job d'audit n'y entre pas, comme celui de `security.yml` : une faille publiée sur une dépendance bloquerait toutes les PR.

## Terminé quand
- `tools/ci/local-checks.sh` passe, et les nouveaux jobs sont verts sur la PR ;
- l'app démarre (ou la lib s'importe) et son test passe, dans le dev container ;
- après le build, `git status` ne montre aucune sortie de build ;
- `.github/dependabot.yml` et `CLAUDE.md` sont à jour, et l'utilisateur sait que la vérification obligatoire s'ajoute au ruleset après le merge (point 9).

Ces fichiers (`ci-<langage>.yml`, `checks.d/`, le Dockerfile, `dependabot.yml`) appartiennent ensuite au projet ; les mises à jour du modèle montrent un conflit sur ceux qu'il suit (`Dockerfile`, `dependabot.yml`, `.gitignore` racine s'il a été modifié) : c'est attendu, garde les deux.
