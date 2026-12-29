# Consigne d'un sous-agent

Il part sans rien savoir de la conversation. Donne-lui, dans ses mots et en entier :

- **l'issue** : son numéro et le dépôt ; son plan validé et les réponses de l'utilisateur sont en commentaire ;
- **le feu vert est donné** : lire `AGENTS.md`, puis `.agents/skills/task-start/SKILL.md` à partir de « Après le feu vert », puis `.agents/skills/task-ship/SKILL.md`, et les suivre sans l'outil Skill, jusqu'à la PR prête ;
- **sa branche** : `git fetch origin main`, puis `git switch --no-track -c <type>/<n°>-<slug> origin/main` dans son worktree, parce que celui-ci part de la branche par défaut locale, peut-être en retard. En session cloud, la branche porte le préfixe `claude/` et un commit porte `Closes #<n°>` ;
- **son terrain** : les fichiers de son issue, et ceux que prennent les autres agents, qu'il ne touche pas. Il ne supprime ni branche ni worktree, et n'arrête que ce qu'il a lancé ;
- **ses ressources** : un worktree n'a ni `.env` ni paquets installés. Il copie `.env` avec `cp`, sans l'afficher, et installe, `tools/commitlint` compris : sans lui, le hook refuse ses commits. Il prend les ports et la base que tu lui attribues, parce que les serveurs de deux agents sur le même port se remplaceraient ;
- **quand s'arrêter** : les cas de « Buts » de `method.md`. Il ne devine pas et n'attend pas : il commite, pousse, et rend la question avec sa recommandation ;
- **ce qu'il rend** : le lien de la PR, chaque critère et sa preuve, ce qui n'a pas pu être vérifié, ce qui est à proposer avec `/idea`. L'abonnement à la PR reste à la session principale : lui s'arrête à la PR créée.
