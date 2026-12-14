---
name: document
description: Crée un document du projet (pitch, one-pager, bilan, rapport, note, proposition) en HTML avec la direction artistique du projet, puis le convertit en PDF A4 vérifié. À utiliser dès qu'on demande un document à lire, envoyer ou imprimer, même sans dire « PDF » ni « DA ». Pas pour les docs techniques du dépôt (docs/, ADR), qui restent en Markdown.
---

# document

**But** : un document à lire, envoyer ou imprimer, écrit en HTML avec la DA du projet et livré en PDF A4. Jamais de .docx, de .pptx ni de Markdown pour un document hors du dépôt ; des slides, c'est `presentation`. **Preuve** : `build-pdf.sh` passe, et l'aperçu PNG, regardé, ne montre rien de coupé, de chevauché ni d'accent cassé ; le PDF est envoyé à l'utilisateur.

Dis en une phrase pour qui, pour décider ou faire quoi, et combien de pages au plus : un pitch tient sur **une page**, un bilan sur deux ou trois. Si la demande ne le dit pas, choisis et annonce-le.

## Le kit
[packages/design/kits/document/](../../../packages/design/kits/document/) :
- `template.html` est le point de départ, copié en `docs/deliverables/<slug>/index.html` (slug anglais, kebab-case) : ses chemins relatifs supposent cet emplacement. `example/` utilise tous les blocs.
- `build-pdf.sh <index.html> --png` écrit `index.pdf` et `index.png` (aperçu de toutes les pages) à côté du HTML. Il échoue si le PDF n'a pas une page par `doc-page`, si une page déborde (entourée de rouge dans l'aperçu) ou si une police de la DA ne charge pas (Google Fonts : il faut le réseau).
- Une `doc-page` est une page A4 de hauteur fixe : un contenu trop long se raccourcit ou passe sur une autre page, sans réduire la police.
- `document.css` importe `da.css`, que `build-pdf.sh` régénère depuis [packages/design/current.css](../../../packages/design/current.css) : jamais à la main. La spec de la DA courante (`spec.md` de son dossier dans `packages/design/directions/`) fait foi sur toute règle visuelle ; changer de DA, c'est le skill `da`, jamais depuis un document.
- `doc-kit.js` ajoute l'en-tête, le pied et les numéros de page.
- Le HTML et le PDF se commitent ensemble dans `docs/deliverables/<slug>/`, dans la PR de l'issue en cours. Un chemin en `\\wsl.localhost` s'envoie depuis une copie dans le scratchpad.

## Blocs disponibles

Racine : `<body class="doc" data-doc-ref="Bilan · novembre 2026">`. `data-doc-ref` remplit l'en-tête de chaque page. `data-doc-foot` remplace la légende du pied, et `data-foot` sur une section la remplace pour cette page seulement.

| Besoin | Code |
|---|---|
| Page | `<section class="doc-page">…</section>` ; couverture : `doc-page doc-page--cover` |
| Couverture | `.doc-cover` > `.doc-kicker`, `h1.doc-title`, `p.doc-subtitle`, `dl.doc-meta` (`dt` / `dd`) |
| Titres et texte | `h2.doc-h1`, `h3.doc-h2`, `p.doc-lead`, `p.doc-p`, `.doc-label`, `.doc-small`, `ul.doc-list` |
| Ligne « carnet » | `.doc-row` > `.doc-aside` (libellé, horodatage, badge) + `.doc-main` (contenu) |
| Donnée exacte | `<span class="doc-data">08:42</span>` |
| Donnée estimée | `<span class="doc-data doc-est">14:20</span>` (le `≈` est ajouté tout seul) |
| Chiffres clés | `.doc-kpis` > `.doc-kpi` > `<b>7/10</b><span>libellé</span>` ; estimation : `.doc-kpi--est` |
| Badges | `.doc-badge` + `--auto` (mesuré par l'outil), `--self` (déclaré par une personne), `--ok`, `--ko`, `--partial`, `--est`, `--ia` |
| Tableau | `table.doc-table`, nombres alignés avec `td.doc-num` |
| Encadré | `.doc-note` (jamais de barre colorée sur le côté) |
| Texte rédigé par IA | `.doc-ai` > `.doc-ai-head` (badge `--ia` + titre), `p.doc-ai-text`, `.doc-ai-foot` (source des chiffres, obligatoire) |
| Surligneur | `<span class="doc-hl">7 sur 10</span>` : un par bloc au plus |
| Mention légale | `p.doc-legal` (texte du gabarit) : sur tout document qui sort de l'équipe, s'il y en a une |

## Règles du kit

- **Mesuré ou estimé** : une valeur mesurée s'écrit en `doc-data`, une valeur estimée en `doc-est` (badge `--est`). Ne présente jamais une estimation comme un fait.
- **L'IA se signale** : tout texte rédigé par IA va dans un bloc `doc-ai`, avec son badge et un pied qui dit d'où viennent les chiffres. L'IA décrit, elle n'invente pas de chiffre.
- **Couleurs** : une seule mise en avant par bloc. Un statut n'est jamais porté par la couleur seule : les badges ont leur forme.
- **Typo** : les polices et leurs rôles sont dans la spec de la DA ; tout chiffre comparable va en `doc-data`.
- **Ton** : celui que fixe `docs/01-product.md` pour chaque public ; à défaut, vouvoiement factuel.
- **Typo française** : espace insécable avant `: ; ! ?`, guillemets « ».
- **Pas de couleur en dur** : les classes et variables de `document.css`. Un besoin qui reviendra devient un bloc de `document.css` (et une ligne de la table ci-dessus) dans la même PR.
