---
name: verify
description: "Prouve qu'un changement marche dans l'app, puis essaie de le casser : clone neuf, lancement, cas réussis et refusés, configurations touchées, mesures. À lancer avant une PR ou sur « vérifie que ça marche »."
---

# /verify

**But** : montrer que l'app marche vraiment, comme la verra quelqu'un qui clone le dépôt, et trouver ce qui casse avant l'utilisateur. Des tests verts ne suffisent pas. **Preuve** : dans la PR, ce qui a été lancé et ce que cela a montré : installation, lancement, un cas réussi par critère, le tableau des essais de casse (essai, configuration, résultat, correction), les mesures, et ce qui n'a pas pu être essayé.

Sans app (« Commandes » de `AGENTS.md` ne dit pas comment la lancer), dis-le et arrête-toi : rien à lancer.

1. **Partir d'un clone neuf.** Commite, puis clone la branche dans un dossier temporaire du scratchpad (`git clone --quiet --branch <branche> "$PWD" <dossier>`) et vérifie qu'il est au bon commit, parce qu'un commit refusé par un hook laisserait l'ancien code. Le clone ne voit que ce qui est commité, donc il prouve que l'app ne dépend ni d'un fichier oublié ni d'un outil installé à la main. S'il lui faut des variables, copie `.env` avec `cp`, sans l'afficher. Installe et lance avec les commandes de « Commandes », les serveurs en tâche de fond, sur des ports et une base à toi si d'autres tournent déjà ; attends qu'ils répondent. Si l'installation ou le lancement échoue, donne l'erreur : c'est le premier bug. Marche ici et pas dans le clone : ajoute dans la PR le fichier ou la commande qui manque.
2. **Montrer que ça marche.** Fais ce que la branche change, comme un utilisateur : la commande, la requête (`curl`) ou, pour un front web, la page dans un navigateur (`playwright-cli`). Un cas réussi par critère d'acceptation.
3. **Choisir les configurations.** Liste ce que le changement peut toucher, fichiers modifiés à l'appui (`git diff --stat origin/main...HEAD`) : rôles, tailles d'écran, clair et sombre, souris et clavier, options et réglages de l'app. Essaie chaque valeur au moins une fois, et croise seulement celles qui se touchent (un menu qui change de forme sur téléphone : téléphone et clavier). Pas toutes les combinaisons : ce serait sans fin, et la plupart ne diraient rien de neuf.
4. **Essayer de casser.** Ouvre `references/breaking.md` et prends les essais qui visent le changement. Au moins un doit être refusé proprement : message clair, code d'erreur attendu, pas de plantage. Une app qui accepte ce qu'elle doit refuser, perd une saisie, reste bloquée ou écrit une erreur dans la console a un bug.
5. **Mesurer**, si `AGENTS.md` fixe un objectif (temps d'affichage, taille, durée) : sur la version de production, comme il le dit. Un objectif manqué se traite comme un bug.
6. **Corriger et recommencer.** Un bug du changement se corrige avec un test qui l'aurait arrêté ; un bug plus ancien se propose avec `/idea`. Après une correction, commite, mets le clone à jour (`git pull`), refais l'essai et ceux qui passent par le même code, et relance les vérifications locales. Arrête-toi quand un passage complet ne trouve rien de nouveau.

Arrête enfin ce que tu as lancé, par son identifiant, et supprime le clone.
