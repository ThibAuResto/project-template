# Essais de casse

Un choix, pas une liste à dérouler : prends ce que le changement peut casser, et ajoute ce que son code te suggère.

| Famille | Essais |
|---|---|
| Saisie | vide, espaces seuls, énorme (10 000 caractères), la plus longue encore acceptée, un mot sans espace, accents, emoji, écriture de droite à gauche, `<b>` et guillemets, collé au lieu de tapé |
| Nombre et date | 0, négatif, décimal, virgule et point, très grand, changement d'année ou d'heure |
| Répétition | double clic, même envoi deux fois, deux onglets sur la même donnée |
| Interruption | « Précédent » puis « Suivant », rechargement pendant un envoi, Échap ou Ctrl+C au milieu, relance après un arrêt brutal |
| Accès | sans session, session finie pendant l'usage, autre rôle, identifiant de la donnée d'un autre dans l'adresse ou la requête |
| Panne | service coupé, lent (5 s et plus), réponse 500 ou illisible, retour du service puis nouvel essai |
| Données | aucune, une seule, des centaines, champ facultatif absent, noms très longs |
| Limite | envois répétés jusqu'au refus ; prévois plusieurs comptes fictifs, pour ne pas bloquer les autres essais |
| Commande | argument absent, inconnu ou en double, fichier absent ou vide, entrée par un tube, option coupée |

## Dans un navigateur
Avec `playwright-cli` (la commande exacte est dans `.claude/web.md`). Une session par configuration (`-s=<nom>`) garde ses cookies à part : utile pour deux rôles à la fois.

- **Navigateur introuvable** : `open --config=<fichier>`, qui contient `{"browser": {"browserName": "chromium", "launchOptions": {"executablePath": "<chemin>"}}}` : le navigateur de `CHROME_PATH` en session cloud, ou un Chromium de `~/.cache/ms-playwright/`.
- **Téléphone** : `resize 390 844` ; **ordinateur** : `resize 1440 900`. Regarde la capture, et mesure ce qu'elle cache : la page déborde si `document.documentElement.scrollWidth` dépasse `innerWidth`.
- **Sombre** : `set-color-scheme dark`. Croise sombre et téléphone avec les messages d'erreur et les longues valeurs, pas seulement avec l'écran au repos : c'est là que ça casse. Un texte a un contraste d'au moins 4,5.
- **Clavier seul** : `press Tab`, `press Enter`, `press Escape` ; à chaque Tab, le focus se voit et suit l'ordre de lecture.
- **Double clic, attente** : clic, 300 ms, lecture de l'écran et compte des requêtes dans un seul `run-code`. En commandes séparées, la réponse est déjà arrivée et l'essai ne prouve rien.
- **Panne** : `route "**/api/**" --status=500`, puis `unroute`. **Hors ligne** : `run-code "async page => { await page.context().setOffline(true); }"`.
- **Lent** : `run-code "async page => { await page.route('**/api/**', async route => { await new Promise(r => setTimeout(r, 5000)); await route.continue(); }); }"`.
- **Console** : `console` avant chaque changement de page, qui la vide. Une erreur attendue (un 401 voulu) se dit ; les autres sont des bugs.
- **Temps d'affichage** : sur le build de production, servi par un petit serveur qui renvoie `index.html` pour les routes et transmet l'API (le serveur de développement envoie des fichiers bien plus lourds). Dans un script (`run-code --filename=<fichier>`), note `Date.now()`, clique, attends le contenu (`waitFor`), note la différence. Cinq fois, et donne la médiane et le pire : une mesure seule ne dit rien.

## En session cloud
Le navigateur, Docker, Postgres et Redis sont déjà dans l'image, mais rien ne tourne : lance le service avant l'app. Il n'y a pas de dev container.
