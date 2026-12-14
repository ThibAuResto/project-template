---
name: presentation
description: Crée une présentation du projet (deck, slides, pitch à présenter ou à envoyer) en Marp avec HTML, CSS et JS dans le thème du projet, livrée en un seul fichier HTML. À utiliser dès qu'on demande une présentation, des slides ou un deck, même sans dire « Marp ». Jamais de .pptx ni de PDF pour une présentation (PDF seulement comme test d'export, si on le demande).
---

# presentation

**But** : une présentation en Markdown Marp (HTML, CSS et JS au besoin) dans le thème du projet, livrée en **un seul fichier HTML autonome** qu'on ouvre dans un navigateur et qu'on envoie tel quel. **Jamais de .pptx ni de PDF** comme livrable ; le PDF ne sert qu'à tester l'export, si on le demande. Un document à lire plutôt qu'à présenter, c'est `document`. **Preuve** : `build-slides.sh` passe, et l'aperçu, regardé, ne montre rien qui déborde du cadre 1280 × 720, se chevauche ou casse un accent ; le HTML est envoyé à l'utilisateur.

## Ce qu'on attend d'un deck
- Présentée à l'oral ou envoyée sans présentateur : envoyée, elle se comprend seule, avec des phrases complètes sur chaque slide.
- **8 à 10 slides** par défaut. Une idée par slide, et un titre qui dit la conclusion (« On livre en deux semaines au lieu de six », pas « Fonctionnalités »).
- Le texte tient dans la slide sans réduire la police : sinon, coupe ou fais deux slides.

## Le kit
[packages/design/kits/slides/](../../../packages/design/kits/slides/) :
- `template.md` est le point de départ, copié en `docs/deliverables/<slug>/slides.md` (slug anglais, kebab-case). Une présentation a **son propre dossier**, jamais celui d'un document : le script refuse d'écraser le `index.html` d'un document. La référence de la présentation va dans la directive `header` du front-matter, après le logotype.
- `build-slides.sh <slides.md> --png` assemble le thème et écrit `index.html` et `preview.png` ; `--pdf` ajoute `slides.pdf` (test d'export) et vérifie une page par slide. Marp tourne par `bunx @marp-team/marp-cli@4.5.1`, rien à installer.
- Le thème est assemblé depuis [packages/design/current.css](../../../packages/design/current.css), comme pour les documents : changer de DA (skill `da`) suffit, les présentations suivent. `slides.css` n'a aucune couleur ni police en dur.
- On commite `slides.md` et `index.html` ; ni l'aperçu ni le PDF. Un chemin en `\\wsl.localhost` s'envoie depuis une copie dans le scratchpad.

## Blocs disponibles

| Besoin | Code |
|---|---|
| Couverture | `<!-- _class: cover -->` + `<!-- _paginate: false -->`, `<span class="label">`, `# Titre`, `<p class="lead">` |
| Phrase seule | `<!-- _class: statement -->` puis un paragraphe |
| Titres | `#` (couverture), `##` (slide), `###` (colonne) |
| Colonnes | `<div class="cols">` (2) ou `<div class="cols-3">` (3), une `<div>` par colonne, avec des lignes vides autour du Markdown |
| Étapes (vraie séquence) | `<div class="steps">` > 4 `<div><b>01</b><p>…</p></div>` |
| Chiffres clés | `<div class="kpis">` > `<div class="kpi"><b>7/10</b><span>libellé</span></div>` ; estimation : `kpi est-kpi` |
| Donnée exacte / estimée | `<span class="data">08:42</span>` / `<span class="data est">14:20</span>` (le `≈` est ajouté) |
| Badges | `<span class="badge auto">`, `self`, `ok`, `ko`, `partial`, `est-badge`, `ia` |
| Encadré | `<div class="note">` (espacé automatiquement après des étapes) |
| Texte rédigé par IA | `<div class="ai"><span class="badge ia">IA</span><p>…</p><small>source des chiffres</small></div>` |
| Surligneur | `<span class="hl">…</span>`, un par slide au plus |
| Mention légale | `<p class="legal">` avec le texte du gabarit (poussée en bas de la slide), sur la dernière slide de toute présentation qui sort de l'équipe, s'il y en a une |

## Règles
- Celles de la DA et des documents (skill `document`, spec de la DA) : mesuré ou estimé, l'IA se signale, un statut n'est jamais porté par la couleur seule, chiffres en mono.
- Pas de couleur, de police ni de taille en dur dans `slides.md` : un besoin qui reviendra s'ajoute à `slides.css` (et à la table ci-dessus) dans la même PR.
- Pas d'image ni de marque d'un tiers sans droit de l'utiliser.
