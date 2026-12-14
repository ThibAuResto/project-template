---
name: presentation
description: Crée une présentation (deck, slides, pitch) en Marp, thème du projet, livrée en un seul fichier HTML. À utiliser dès qu'on demande une présentation ou des slides, même sans dire « Marp ». Jamais de pptx ni de PDF.
---

# presentation

**But** : une présentation en Markdown Marp (HTML, CSS et JS au besoin) dans le thème du projet, livrée en **un seul fichier HTML autonome** qu'on ouvre dans un navigateur et qu'on envoie tel quel. Le PDF ne sert qu'à tester l'export, si on le demande. Un document à lire plutôt qu'à présenter, c'est `document`. **Preuve** : `build-slides.sh` passe, et l'aperçu, regardé, ne montre rien qui déborde du cadre 1280 × 720, se chevauche ou casse un accent ; le HTML est envoyé à l'utilisateur.

## Ce qu'on attend d'un deck
- Présentée à l'oral ou envoyée sans présentateur : envoyée, elle se comprend seule, avec des phrases complètes sur chaque slide.
- **8 à 10 slides** par défaut. Une idée par slide, et un titre qui dit la conclusion (« On livre en deux semaines au lieu de six », pas « Fonctionnalités »).
- Un texte qui déborde se coupe ou passe sur deux slides, sans réduire la police.

## Le kit
[packages/design/kits/slides/](../../../packages/design/kits/slides/) :
- `template.md` est le point de départ, copié en `docs/deliverables/<slug>/slides.md` (slug anglais, kebab-case). Une présentation a **son propre dossier**, jamais celui d'un document : le script refuse d'écraser le `index.html` d'un document. La référence de la présentation va dans la directive `header` du front-matter, après le logotype.
- `build-slides.sh <slides.md> --png` assemble le thème et écrit `index.html` et `preview.png` ; `--pdf` ajoute `slides.pdf` (test d'export) et vérifie une page par slide. Marp tourne par `bunx @marp-team/marp-cli@4.5.1`, rien à installer.
- Le thème est assemblé depuis [packages/design/current.css](../../../packages/design/current.css), comme pour les documents : changer de DA (skill `da`) suffit, les présentations suivent.
- On commite `slides.md` et `index.html` ; ni l'aperçu ni le PDF. Un chemin en `\\wsl.localhost` s'envoie depuis une copie dans le scratchpad.

Les blocs (classes et code) sont dans `references/blocks.md` : ouvre-le avant d'écrire `slides.md` ; un besoin qui reviendra s'ajoute à `slides.css` et à ce fichier, dans la même PR.

## Règles
- Celles de la DA et des documents (skill `document`, spec de la DA) : mesuré ou estimé, l'IA se signale, un statut n'est jamais porté par la couleur seule, chiffres en mono.
- Pas de couleur, de police ni de taille en dur dans `slides.md`, ni de couleur ou de police en dur dans `slides.css`.
- Pas d'image ni de marque d'un tiers sans droit de l'utiliser.
