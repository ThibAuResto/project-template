---
name: document
description: Crée un document du projet (pitch, one-pager, bilan, rapport, note, proposition) en HTML avec la direction artistique du projet, puis le convertit en PDF A4 vérifié. À utiliser dès qu'on demande un document à lire, envoyer ou imprimer, même sans dire « PDF » ni « DA ». Pas pour les docs techniques du dépôt (docs/, ADR), qui restent en Markdown.
---

# document

Tout document du projet s'écrit **en HTML, puis se convertit en PDF**, avec la DA du projet. Jamais de .docx, de .pptx ni de Markdown pour un document à lire hors du dépôt. Pour des slides, utilise le skill `presentation` (Marp, livré en HTML).

Le kit vit dans [packages/design/kits/document/](../../../packages/design/kits/document/) :
- `document.css` importe `da.css`, que `build-pdf.sh` régénère à chaque génération depuis [packages/design/current.css](../../../packages/design/current.css) en remplaçant la classe racine de la DA par `.doc`. **La DA n'est déclarée que dans `current.css`**, partagé avec les présentations : pour changer de DA, on change ce fichier puis on régénère, sans toucher aux documents. Ne modifie jamais `da.css` à la main.
- `doc-kit.js` ajoute l'en-tête, le pied et les numéros de page, et repère les pages qui débordent.
- `template.html` est le point de départ, et `example/` un document de test qui utilise tous les blocs.
- `build-pdf.sh` produit le PDF et vérifie le résultat.

DA courante : celle que [packages/design/current.css](../../../packages/design/current.css) importe ; sa spec est le `spec.md` de son dossier dans `packages/design/directions/`. En cas de doute sur une règle visuelle, la spec fait foi, pas ce skill. Pour changer de DA, skill `da`.

## Étapes

Lance les commandes comme le dit `.claude/method.md` (« Environnement »).

1. **Cadrer** en une phrase : pour qui, pour décider ou faire quoi, combien de pages au plus. Un pitch tient sur **une page**, un bilan sur deux ou trois. Si la demande ne le dit pas, choisis et annonce-le.
2. **Copier le gabarit** : `mkdir -p docs/deliverables/<slug> && cp packages/design/kits/document/template.html docs/deliverables/<slug>/index.html`. Le slug est en anglais et en kebab-case (`pitch`, `project-report-2026-11`). Les chemins `../../../packages/design/kits/document/` du gabarit supposent cet emplacement.
3. **Écrire le contenu** dans les sections `doc-page`, avec les blocs ci-dessous. Une section = une page A4 de hauteur fixe : si le contenu ne tient pas, raccourcis le texte ou ajoute une page, ne réduis pas les tailles de police.
4. **Générer et vérifier** : `packages/design/kits/document/build-pdf.sh docs/deliverables/<slug>/index.html --png`. Le script :
   - écrit `index.pdf` (et `index.png`, l'aperçu de toutes les pages) à côté du HTML ;
   - échoue si le PDF n'a pas une page par section `doc-page`, si une page déborde (elle est alors entourée de rouge dans l'aperçu) ou si une police de la DA n'a pas pu se charger (il faut une connexion, les polices viennent de Google Fonts).
5. **Regarder l'aperçu** : ouvre `index.png` (outil Read) et vérifie que rien ne se chevauche, que rien n'est coupé et que les accents s'affichent. Corrige, régénère, puis regarde une dernière fois.
6. **Livrer** : donne le chemin du PDF et envoie-le à l'utilisateur (SendUserFile, depuis une copie dans le scratchpad si le chemin est en `\\wsl.localhost`). Le HTML et le PDF se commitent ensemble dans `docs/deliverables/<slug>/`, dans la PR de l'issue en cours.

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

## Règles à respecter

- **Mesuré ou estimé** : une valeur mesurée s'écrit en `doc-data`, une valeur estimée en `doc-est` (badge `--est`). Ne présente jamais une estimation comme un fait.
- **L'IA se signale** : tout texte rédigé par IA va dans un bloc `doc-ai`, avec son badge et un pied qui dit d'où viennent les chiffres. L'IA décrit, elle n'invente pas de chiffre.
- **Couleurs** : une seule mise en avant par bloc. Un statut n'est jamais porté par la couleur seule : les badges ont leur forme.
- **Typo** : les polices et leurs rôles sont dans la spec de la DA ; tout chiffre comparable va en `doc-data`.
- **Ton** : celui que fixe `docs/01-product.md` pour chaque public ; à défaut, vouvoiement factuel.
- **Typo française** : espace insécable avant `: ; ! ?`, guillemets « ».

## Ce qu'il ne faut pas faire

- Ne pas recopier les tokens de couleur dans le document : passe par les classes et les variables de `document.css`.
- Ne pas ajouter de CSS dans un document pour un besoin qui reviendra : ajoute le bloc à `document.css` (et à la table ci-dessus) dans la même PR.
- Ne pas modifier la DA depuis un document : un changement de DA passe par une issue et touche `packages/design/`.
