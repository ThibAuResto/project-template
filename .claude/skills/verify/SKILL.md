---
name: verify
description: "Prouve qu'un changement marche dans l'app : clone neuf, installation, lancement, un cas qui réussit et un cas qui doit échouer, sortie ou capture à l'appui. À lancer avant une PR ou sur « vérifie que ça marche »."
---

# /verify

**But** : montrer que l'app marche vraiment, comme la verra quelqu'un qui clone le dépôt, et pas seulement que les tests passent. **Preuve** : dans la PR, les commandes lancées et leurs sorties utiles (ou les captures) : installation, lancement, un cas réussi par critère et au moins un cas qui doit échouer.

Sans app (« Commandes » de `CLAUDE.md` ne dit pas comment la lancer), dis-le et arrête-toi : rien à lancer.

1. Commite d'abord, puis clone la branche dans un dossier temporaire du scratchpad (`git clone --quiet --branch <branche> "$PWD" <dossier>`) : le clone ne voit que ce qui est commité, il prouve que l'app ne dépend ni d'un fichier oublié ni d'un outil installé à la main. S'il lui faut des variables, copie `.env` avec `cp`, sans l'afficher.
2. Dans le clone, lance l'installation puis l'app avec les commandes de « Commandes ». Un serveur tourne en tâche de fond ; attends qu'il réponde.
3. Fais ce que la branche change, comme un utilisateur : la commande, la requête (`curl`) ou, pour un front web, la page avec `playwright-cli` (capture, console sans erreur). Un cas qui réussit pour chaque critère d'acceptation.
4. Tente au moins un cas qui doit échouer : entrée invalide, droit manquant, ressource absente. L'app doit le refuser proprement (message clair, code d'erreur attendu, pas de plantage) ; si elle l'accepte ou plante, c'est un bug à corriger avant la PR.
5. Arrête ce que tu as lancé, par son identifiant, et supprime le clone.

Si l'app marche dans le dossier de travail mais pas dans le clone, il manque un fichier commité ou une commande dans « Commandes » de `CLAUDE.md` : corrige-le dans la PR.
