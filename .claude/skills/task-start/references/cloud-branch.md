# Branche d'une session cloud qui a déjà des commits

Rien ne doit se perdre :
- recale-la sans demander seulement si sa dernière PR est mergée (`merged_at` non nul), qu'aucune n'est ouverte et que `git diff HEAD <commit de squash>` est vide ; sinon, arrête-toi et dis-le ;
- d'abord une sauvegarde (`git branch -f backup/<branche>`), puis `git switch --no-track -C <branche> origin/main` (le dossier de travail est propre, `/task-start` l'exige), **jamais un merge** : ses anciens `Closes #n` tromperaient le hook et `/task-ship` ;
- si le recalage est refusé, demande l'accord de l'utilisateur ; si la branche distante garde les anciens commits, le premier push se fait avec `--force-with-lease`.
