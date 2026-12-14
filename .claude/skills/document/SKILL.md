---
name: document
description: Crée un document (pitch, one-pager, bilan, rapport, note, proposition) en HTML à la DA du projet, converti en PDF A4. À utiliser dès qu'on veut un document à lire, envoyer ou imprimer, même sans dire « PDF ». Pas pour docs/ ni les ADR.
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

Les blocs (classes et code) sont dans `references/blocks.md` : ouvre-le avant d'écrire le HTML ; un besoin qui reviendra devient un bloc de `document.css` et une ligne de ce fichier, dans la même PR.

## Règles du kit

- **Mesuré ou estimé** : une valeur mesurée s'écrit en `doc-data`, une valeur estimée en `doc-est` (badge `--est`). Ne présente jamais une estimation comme un fait.
- **L'IA se signale** : tout texte rédigé par IA va dans un bloc `doc-ai`, avec son badge et un pied qui dit d'où viennent les chiffres. L'IA décrit, elle n'invente pas de chiffre.
- **Couleurs** : une seule mise en avant par bloc. Un statut n'est jamais porté par la couleur seule : les badges ont leur forme.
- **Typo** : les polices et leurs rôles sont dans la spec de la DA ; tout chiffre comparable va en `doc-data`.
- **Ton** : celui que fixe `docs/01-product.md` pour chaque public ; à défaut, vouvoiement factuel.
- **Typo française** : espace insécable avant `: ; ! ?`, guillemets « ».
- **Pas de couleur en dur** : les classes et variables de `document.css`.
