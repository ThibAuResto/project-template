---
name: document
description: Crée un document (pitch, one-pager, bilan, rapport) à la DA du projet, en PDF A4. À utiliser pour tout document à lire, envoyer ou imprimer. Pas pour `docs/` ni les ADR.
---

# document

**But** : un document à lire, envoyer ou imprimer, écrit en HTML avec la DA du projet et livré en PDF A4. Jamais de .docx, de .pptx ni de Markdown pour un document hors du dépôt ; des slides, c'est `presentation`. **Preuve** : `build-pdf.sh` passe, et l'aperçu PNG, regardé, ne montre rien de coupé, de chevauché ni d'accent cassé ; le PDF est envoyé à l'utilisateur.

Dis en une phrase pour qui, pour décider ou faire quoi, et combien de pages au plus : un pitch tient sur une page, un bilan sur deux ou trois. Si la demande ne le dit pas, choisis et annonce-le.

Le kit est [packages/design/kits/document/](../../../packages/design/kits/document/). Copie `template.html` en `docs/deliverables/<slug>/index.html` (slug anglais, kebab-case) : ses chemins relatifs supposent cet emplacement ; `example/` utilise tous les blocs. `build-pdf.sh <index.html> --png` écrit `index.pdf` et `index.png` (aperçu de toutes les pages) à côté du HTML. Il échoue si le PDF n'a pas une page par `doc-page`, si une page déborde (entourée de rouge dans l'aperçu) ou si une police de la DA ne charge pas (Google Fonts : il faut le réseau). Une `doc-page` est une page A4 de hauteur fixe : un contenu trop long se raccourcit ou passe sur une autre page, sans réduire la police.

`document.css` importe `da.css`, que `build-pdf.sh` régénère depuis [packages/design/current.css](../../../packages/design/current.css), jamais à la main. La spec de la DA courante (`spec.md` de son dossier dans `packages/design/directions/`) fait foi sur toute règle visuelle ; changer de DA, c'est le skill `da`, jamais depuis un document. `doc-kit.js` ajoute l'en-tête, le pied et les numéros de page.

Commite le HTML et le PDF ensemble dans `docs/deliverables/<slug>/`, dans la PR de l'issue en cours. Un chemin en `\\wsl.localhost` s'envoie depuis une copie dans le scratchpad.

Avant d'écrire le HTML, ouvre `references/blocks.md` (les blocs, classes et code) et `references/rules.md` (mesuré ou estimé, signalement de l'IA, couleurs, typo, ton). Un besoin qui reviendra devient un bloc de `document.css` et une ligne de `blocks.md`, dans la même PR.
