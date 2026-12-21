---
name: presentation
description: Crée une présentation (slides, deck, pitch) en Marp, à la DA du projet, en un seul fichier HTML. À utiliser dès qu'on demande des slides ; jamais de pptx.
---

# presentation

**But** : une présentation en Markdown Marp (HTML, CSS et JS au besoin) dans le thème du projet, livrée en un seul fichier HTML autonome qu'on ouvre dans un navigateur et qu'on envoie tel quel. Jamais de pptx ; le PDF ne sert qu'à tester l'export, si on le demande. Un document à lire plutôt qu'à présenter, c'est `document`. **Preuve** : `build-slides.sh` passe, et l'aperçu, regardé, ne montre rien qui déborde du cadre 1280 × 720, se chevauche ou casse un accent ; le HTML est envoyé à l'utilisateur.

Un deck envoyé sans présentateur se comprend seul, avec des phrases complètes sur chaque slide. Compte 8 à 10 slides par défaut, une idée par slide, avec un titre qui dit la conclusion (« On livre en deux semaines au lieu de six », pas « Fonctionnalités »). Un texte qui déborde se coupe ou passe sur deux slides, sans réduire la police.

Le kit est [packages/design/kits/slides/](../../../packages/design/kits/slides/). Copie `template.md` en `docs/deliverables/<slug>/slides.md` (slug anglais, kebab-case) : une présentation a son propre dossier, jamais celui d'un document, car le script refuse d'écraser le `index.html` d'un document. La référence de la présentation va dans la directive `header` du front-matter, après le logotype. `build-slides.sh <slides.md> --png` assemble le thème et écrit `index.html` et `preview.png` ; `--pdf` ajoute `slides.pdf` (test d'export) et vérifie une page par slide. Marp tourne par `bunx @marp-team/marp-cli@4.5.1`, rien à installer. Le thème est assemblé depuis [packages/design/current.css](../../../packages/design/current.css), comme pour les documents : changer de DA (skill `da`) suffit.

Commite `slides.md` et `index.html`, sans l'aperçu ni le PDF. Un chemin en `\\wsl.localhost` s'envoie depuis une copie dans le scratchpad.

Avant d'écrire `slides.md`, ouvre `references/blocks.md` (les blocs, classes et code) ; un besoin qui reviendra s'ajoute à `slides.css` et à ce fichier, dans la même PR. Les règles du kit de documents s'appliquent aussi (`../document/references/rules.md` : mesuré ou estimé, l'IA se signale, un statut n'est jamais porté par la couleur seule, chiffres en mono). Pas de couleur, de police ni de taille en dur dans `slides.md`, ni de couleur ou de police en dur dans `slides.css`. Pas d'image ni de marque d'un tiers sans droit de l'utiliser.
