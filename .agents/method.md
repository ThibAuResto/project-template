# Méthode sous Codex

Vient du modèle et se met à jour avec lui : ne le modifie pas dans un projet. La méthode est la même qu’avec Claude Code (`.claude/method.md`) ; ce fichier dit seulement ce qui s’appelle ou se fait autrement, pour qu’on passe d’un outil à l’autre sans rien changer d’autre. Claude Code ne le charge pas.

## Ce qui change de nom
- `/nom` d’un skill s’écrit `$nom` : `/task-start 12` devient `$task-start 12`. Les skills sont dans `.agents/skills/`. Lis la description d’un skill en tête de son `SKILL.md`, parce que ta liste peut n’en donner que le nom. Ceux qui portent `disable-model-invocation` ne se lancent qu’à la demande de l’utilisateur, sauf l’enchaînement que décrit `method.md`.
- « Sans l’outil Skill » : lis le `SKILL.md` et suis-le.
- Les sous-agents `rules-reviewer` et `decision-briefer` sont dans `.codex/agents/`, en lecture seule comme dans Claude Code.
- `.claude/rules/*.md` : lis celles sans `paths:` au départ, et les autres avant de toucher un fichier que leurs `paths:` couvrent, parce que rien ne les charge pour toi.

## Ce que Codex n’a pas
- `/simplify`, `/code-review` et `/security-review` : fais ces trois relectures toi-même, l’une après l’autre, sur le même diff (simplifier ; chercher les bugs ; chercher les failles), avec un sous-agent neuf pour les deux dernières si tu peux, parce que celui qui a écrit le code voit mal ses erreurs. La PR dit « relectures faites par Codex, sans les skills de Claude Code ».
- `subscribe_pr_activity` et `set_monitor` : rien ne te réveille après la PR. Donne son lien et l’état de la CI, et dis à l’utilisateur de te relancer si elle devient rouge ou si un commentaire arrive.
- Les plugins de `.claude/settings.json` (`impeccable`, `security-guidance`…) : dis-le si la tâche en dépend, ne fais pas semblant de les avoir.
- Les sous-agents dans leur propre worktree (`$big-task`) : traite les issues l’une après l’autre, toi-même, après le même feu vert unique, et dis-le.

## Gardes
- Les mêmes interdits qu’avec Claude Code, lus dans `.claude/settings.json` par `tools/claude/hooks/codex.sh`. Un refus se respecte : ne le contourne pas par une autre commande, un script ou un sous-agent.
- Le bac à sable met `.git`, `.agents`, `.codex`, `.claude`, `tools/claude` et `tools/secrets` en lecture seule et coupe le réseau : une tâche qui doit modifier un de ces dossiers demande l’accord ; demande-le aussi pour `git commit`, `git push`, `git fetch` et `gh`, sans changer de bac à sable ni de réglage.
- `.env` ne se lit pas ; `.env.example` si. Le bac à sable le cache aussi aux programmes : copier `.env` (`$verify`) ou lancer une app qui le charge y échoue, sans que l’app soit en cause. Demande l’accord pour lancer cette commande-là hors du bac à sable, sans jamais afficher le contenu.
