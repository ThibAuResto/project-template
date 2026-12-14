# Humanizer : texte en français

Ajout local au modèle de projet (pas dans `blader/humanizer`). À lire en plus de `SKILL.md` dès que le texte est en français. Les motifs de `SKILL.md` restent valables : ce fichier donne leur forme française, les tics propres au français, et les règles de grammaire et de typographie qui priment sur les règles anglaises.

## Ce qui prime sur SKILL.md

- **§8 (tirets)** : pas de tiret cadratin (—) pour relier deux idées, comme en anglais. Mais le tiret demi-cadratin reste correct dans un intervalle (`30/11 – 01/12`, `2024–2026`) et le tiret cadratin pour ouvrir une réplique de dialogue. Une incise se met entre virgules ou entre parenthèses.
- **§10 (traits d'union)** : la règle anglaise ne s'applique pas. En français, le trait d'union dépend du mot (dictionnaire), pas de sa place : « peut-être », « c'est-à-dire », « vis-à-vis », « grand-chose ». Ne retire pas un trait d'union exigé, n'en ajoute pas à « long terme » ni à « temps réel ».
- **§11 (voix passive)** : le passif est plus courant en français qu'en anglais. Ne le corrige que s'il cache qui agit et que l'information compte.
- **§20 (titres)** : en français, un titre ne prend la majuscule qu'au premier mot et aux noms propres. C'est déjà la règle du projet.
- **§21 (guillemets)** : la règle anglaise ne s'applique pas. En français, on écrit « » avec une espace insécable à l'intérieur ; les guillemets anglais "…" ne servent qu'à l'intérieur d'une citation déjà entre « ». Laisse les guillemets droits du code, des commandes et des chemins.

## Grammaire et typographie à garder intactes

La réécriture ne doit jamais casser ces règles. Vérifie-les à l'étape 3 (« Check the draft »).

- **Espaces** : espace insécable avant `:` `;` `?` `!` et à l'intérieur des « ». Pas d'espace avant `.` ni `,`.
- **Accords** : en déplaçant ou en fusionnant une phrase, accorde à nouveau le participe passé (avec *être* : avec le sujet ; avec *avoir* : avec le COD placé avant), l'adjectif et le verbe. « Les décisions qu'on a prises », « les ADR sont écrits ».
- **Majuscules accentuées** : « État », « À partir de », « Élève ».
- **Nombres** (typographie seulement, jamais la valeur ; dans la prose, pas dans le code ni les données) : virgule décimale (`2,5`), espace insécable pour les milliers (`7 691`), espace avant `%` et les unités (`49 %`, `27 s`, `24 h`). Ne touche pas aux nombres dans le code.
- **Élision et négation** : « l'API », « qu'il », « jusqu'à » ; garde le « ne » de la négation à l'écrit (« on n'en crée pas », jamais « on en crée pas »).
- **Registre** : vouvoiement ou tutoiement, garde celui du texte. Le projet écrit sans « nous » de majesté ni « je » dans les documents.
- **Anglicismes du projet** : PR, issue, merge, ADR sont le vocabulaire de l'équipe (`docs/04-glossary.md`). Ne les traduis pas.

## Formes françaises des motifs de SKILL.md

### §1 « Ce n'est pas X, c'est Y »

**Repère :** « Il ne s'agit pas de X, mais de Y » ; « Ce n'est pas X, c'est Y » ; « non seulement X, mais aussi Y » ; « plutôt que X, Y » ; « loin de X » ; une fin du type « …, sans approximation ».

**Avant :**
> Il ne s'agit pas simplement d'un outil, mais d'une véritable révolution pour les équipes.

**Après :**
> L'outil signale les tests lents avant la fusion, sans relancer toute la suite.

### §2 Phrases de chute

**Repère :** « Et c'est là toute la différence. » ; « Tout est dit. » ; « Le constat est sans appel. » ; « En somme, … », « En définitive, … », « Au final, … » qui répètent ce qui précède.

**Avant :**
> La CI cherche maintenant les secrets. Et c'est là toute la différence.

**Après :**
> La CI cherche maintenant les secrets.

### §3 Formules qui font profond

**Repère :** « au cœur de », « la vraie question est », « fondamentalement », « l'enjeu majeur », « X, c'est le Y de Z », « dans un monde où ».

**Avant :**
> Au cœur de ce projet se trouve une conviction : la donnée est le langage de la progression.

**Après :**
> Le projet part des données d'usage pour montrer à chacun ce qu'il doit améliorer.

### §4 Mises en scène avant le propos

**Repère :** « Plongeons dans… », « Voici ce qu'il faut savoir », « Penchons-nous sur… », « Décortiquons… », « Soyons honnêtes : », « Le point clé, c'est… », « La partie difficile, c'est… ».

**Avant :**
> Plongeons dans les nouveautés de la semaine. Voici ce qu'il faut retenir.

**Après :**
> Cette semaine, trois ADR ont été acceptés.

### §5 Répondre à une objection que personne n'a faite

**Repère :** « Attention, il ne s'agit pas de dire que… », « Entendons-nous bien », « Certes… mais », « On pourrait être tenté de… », « Loin de nous l'idée de… ».

### §12 Mots IA en français

**Repère :** crucial, essentiel, incontournable, véritable, majeur, clé (adjectif), levier, pilier, écosystème (figuré), paysage (figuré), robuste (figuré), optimiser (sans mesure), garantir, permettre de (en cascade), favoriser, renforcer, mettre en lumière, souligner, témoigner de, s'inscrire dans, en effet, par ailleurs, de plus, ainsi (en tête de phrase répétée).

**Avant :**
> Par ailleurs, cette évolution majeure permet de renforcer la robustesse de l'écosystème, s'inscrivant ainsi dans une démarche essentielle.

**Après :**
> Ce changement fait échouer la CI quand une clé d'API est commitée.

### §13 Importance gonflée

**Repère :** « marque un tournant », « une étape décisive », « joue un rôle clé », « ouvre la voie à », « pose les jalons de », « l'avenir s'annonce prometteur ».

### §15 Participes présents plaqués

**Repère :** une phrase qui finit sur « …, permettant ainsi de… », « …, garantissant… », « …, soulignant… », « …, témoignant de… ». Le français les supporte encore moins que l'anglais : coupe en deux phrases ou dis la conséquence avec un verbe conjugué.

**Avant :**
> Le worker respecte la limite de l'API, garantissant ainsi la stabilité du service.

**Après :**
> Le worker respecte la limite de l'API : 20 requêtes par seconde.

### §18 Éviter « est » et « a »

**Repère :** « constitue », « représente », « s'impose comme », « fait figure de », « se positionne comme », « dispose de », « bénéficie de ». Préfère « est », « a ».

### §22 Restes de chatbot

**Repère :** « Bien sûr ! », « Excellente question ! », « J'espère que cela vous aide », « N'hésitez pas à… », « Voici un résumé… », « Souhaitez-vous que… ? ».

### §25 Parler du document au lieu du sujet

**Repère :** « Ce document présente… », « Dans cette section, nous verrons… », « Le tableau ci-dessous compare… ».
