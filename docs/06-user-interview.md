# 06 — Guide d'entretien utilisateur

Ce qu'on demande aux futurs utilisateurs pendant la phase de validation, et comment on note leurs réponses pour pouvoir les comparer. Les hypothèses viennent de [01-product.md](01-product.md) ; la synthèse et la décision qui en sortent sont des issues `product`.

## Ce qu'on cherche à savoir

Chaque question du guide sert une hypothèse. Un entretien peut confirmer, infirmer ou laisser une hypothèse floue : les trois sont utiles.

| | Hypothèse |
|---|---|
| **H1** | <!-- un problème : l'utilisateur perd du temps / de l'argent / … à … --> |
| **H2** | <!-- un comportement actuel : il fait déjà … avec … --> |
| **H3** | <!-- la valeur : il paierait / changerait d'outil pour … --> |
| **H4** | <!-- une contrainte du produit qu'il accepte : … --> |

## Principes

- **Des faits passés, pas des avis sur l'avenir.** « Raconte-moi la dernière fois que… » plutôt que « Est-ce que tu ferais… ». Ce que la personne a fait vaut plus que ce qu'elle pense qu'elle ferait.
- **On ne présente pas le produit avant la fin.** Tant qu'elle ne le connaît pas, la personne parle de sa pratique ; après, elle parle de notre idée, et souvent pour nous faire plaisir.
- **Elle parle, on écoute.** Une question, puis on se tait. Les relances servent à creuser une réponse, pas à la suggérer.
- **Un compliment n'est pas un signal.** « C'est génial » ne compte pas ; une action concrète compte (voir [Ce qui compte comme un oui](#ce-qui-compte-comme-un-oui)).

## Organisation

- **Durée : 15 minutes**, en visio ou en vocal.
- **Une personne mène**, une deuxième prend les notes si elle est disponible ; sinon, la grille se remplit juste après l'appel.
- **Audio** : seulement avec l'accord oral de la personne, demandé au début. L'enregistrement sert à remplir la grille, puis il est effacé une fois la synthèse écrite. L'accord est noté dans la grille.
- **Anonymat** : chaque personne reçoit un code (`U1`, `U2`…). Seul ce code apparaît sur GitHub. Le lien entre code et identité reste chez la personne qui mène, hors du dépôt.
- **Conservation** : le lien code ↔ identité et le contact pris en fin d'entretien sont gardés jusqu'à la décision qui suit la synthèse (ou jusqu'au test de la maquette pour qui l'a accepté), puis effacés, ou plus tôt sur demande.
- **Les tiers ne sont jamais nommés** dans les notes (clients, utilisateurs, collègues…).
- **Support à montrer en fin d'entretien** : un brief d'une page (skill `document`), jamais avant.

## Déroulé

### 1. Accueil (1 min)
- Merci, qui on est en une phrase, et qu'on veut d'abord comprendre sa pratique.
- « Je peux enregistrer l'audio ? Il sert juste à prendre les notes, il est effacé ensuite. »
- « Il n'y a pas de bonne réponse : ce qui nous aide, c'est comment tu fais vraiment. »

### 2. Sa pratique aujourd'hui (8 min) — H1, H2
- **Q1.** « Raconte-moi la dernière fois que tu as … (la tâche visée). Qu'as-tu fait, dans l'ordre ? » Relances : combien de temps, avec quels outils, qu'est-ce qui a coincé.
- **Q2.** « Comment sais-tu que … (le résultat attendu) a marché ? »
- **Q3.** « Qu'as-tu déjà essayé pour faire plus simple ? Pourquoi l'as-tu gardé ou abandonné ? »

### 3. Ce qu'elle paie (2 min) — H3
- **Q4.** « Pour cette activité, que paies-tu aujourd'hui (outils, abonnements, services) ? Combien ? »

### 4. Notre idée (4 min) — H3, H4
- Montrer le brief, en une minute.
- **Q5.** « Qu'est-ce qui te paraît utile, inutile, gênant ? »
- **Q6.** Trois montants mensuels : « lequel est trop cher ? lequel n'est pas sérieux ? »
- **Q7.** « Tu l'utiliserais ? » puis l'action : tester la maquette (avec un contact), ou transmettre notre contact.

## Ce qu'on ne demande pas

| À éviter | Pourquoi | À la place |
|---|---|---|
| « Est-ce que tu paierais pour un outil qui… ? » | Avis sur l'avenir, réponse polie | Q4 (ce qu'elle paie déjà), puis Q6 après le brief |
| « Ce serait utile de gagner du temps, non ? » | La question donne la réponse | Q1, et on écoute si elle parle de temps |
| Présenter le produit au début | Elle parle ensuite de notre idée, plus de sa pratique | Brief seulement à l'étape 4 |
| « Combien tu paierais ? », sans repère | Réponse au hasard, souvent basse | Q6, avec trois montants |
| Le nom d'un tiers | Données personnelles | « ton dernier client », « quelqu'un » |

## Ce qui compte comme un oui

Un oui ne compte que s'il s'accompagne d'une **action concrète** : accepter de tester la maquette en donnant un moyen de recontacter, ou transmettre notre contact à quelqu'un d'autre. Un oui oral seul est noté **flou**. Le critère de sortie de la phase (combien de oui, sur quoi) est écrit dans l'issue du jalon.

## Grille de notes

Une grille par entretien, remplie le jour même, collée en commentaire de l'issue des entretiens ; la synthèse compare les grilles hypothèse par hypothèse.

````markdown
### Entretien U<n>

- **Date** : AAAA-MM-JJ · **Durée** : … min · **Accord audio** : oui / non
- **Mené par** : … · **Noté par** : …
- **Profil** : …

| Hypothèse | Verdict | Ce qu'elle a dit ou fait (citation courte) |
|---|---|---|
| H1 | oui / non / flou | |
| H2 | oui / non / flou | |
| H3 | oui / non / flou | |
| H4 | oui / non / flou | |

- **Outils payés aujourd'hui** (et montant) : …
- **Prix jugé trop cher** : … € · **pas sérieux** : … €
- **Dit qu'elle l'utiliserait** (Q7) : oui (avec action) / flou / non
- **Action concrète** : teste la maquette / transmet notre contact / aucune
- **Ce qui nous a surpris** : …
````

Règles de remplissage :
- **Verdict** : « oui » si la personne a décrit un fait qui confirme l'hypothèse, « non » si elle a décrit le contraire, « flou » si elle n'a donné qu'un avis ou rien.
- **Citation** : ses mots, courts, sans nom de tiers.
- Une case sans réponse reste vide : on n'interprète pas après coup.
