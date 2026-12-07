---
name: presentation
description: Crée une présentation du projet (deck, slides, pitch à présenter ou à envoyer) en Marp avec HTML, CSS et JS dans le thème du projet, livrée en un seul fichier HTML. À utiliser dès qu'on demande une présentation, des slides ou un deck, même sans dire « Marp ». Jamais de .pptx ni de PDF pour une présentation (PDF seulement comme test d'export, si on le demande).
---

# presentation

Une présentation du projet s'écrit **en Markdown Marp**, avec du HTML, du CSS et du JS au besoin, dans le **thème du projet**. Elle se livre en **un seul fichier HTML autonome**, qu'on ouvre dans un navigateur et qu'on peut envoyer tel quel. **Jamais de .pptx, jamais de PDF** comme livrable. Le PDF ne sert qu'à tester l'export, et seulement si on le demande.

Pour un document à lire plutôt qu'à présenter (brief, bilan, rapport), utilise le skill `document`.

Le kit vit dans [packages/design/kits/slides/](../../../packages/design/kits/slides/) :
- `slides.css` : la mise en page des slides 16:9, sans aucune couleur ni police en dur.
- `build-slides.sh` : assemble le thème et génère le HTML, plus l'aperçu PNG et le PDF de test.
- `template.md` : le point de départ.

Le thème est assemblé à chaque génération à partir de [packages/design/current.css](../../../packages/design/current.css), qui déclare la DA courante. C'est le même fichier que pour les documents : **changer de DA = changer `current.css`**, et les présentations suivent. La spec de la DA courante est le `spec.md` de son dossier dans `packages/design/directions/`.

## Étapes

Lance les commandes comme le dit `.claude/method.md` (« Environnement »). Marp est lancé par `bunx @marp-team/marp-cli@4.5.1`, rien à installer.

1. **Cadrer** : présentée à l'oral ou envoyée sans présentateur ? Pour combien de temps de lecture ? Une présentation envoyée doit se comprendre seule : des phrases complètes sur chaque slide, pas de mots-clés à commenter. Vise **8 à 10 slides** par défaut.
2. **Copier le gabarit** : `mkdir -p docs/deliverables/<slug> && cp packages/design/kits/slides/template.md docs/deliverables/<slug>/slides.md`. Le slug est en anglais et en kebab-case. Une présentation a **son propre dossier**, jamais celui d'un document : le script refuse d'écraser le `index.html` d'un document.
3. **Écrire les slides**, séparées par `---`, avec les blocs ci-dessous. Une idée par slide, un titre qui dit la conclusion (« On livre en deux semaines au lieu de six », pas « Fonctionnalités »). Mets la référence de la présentation dans la directive `header` du front-matter, après le logotype.
4. **Générer** : `packages/design/kits/slides/build-slides.sh docs/deliverables/<slug>/slides.md --png`. Ajoute `--pdf` seulement si on demande un test d'export : le script écrit alors `slides.pdf` (non versionné) et vérifie une page par slide.
5. **Regarder l'aperçu** `docs/deliverables/<slug>/preview.png` (outil Read) : rien ne déborde du cadre 1280 × 720, rien ne se chevauche, les accents s'affichent. Corrige, régénère, puis regarde une dernière fois.
6. **Livrer** `docs/deliverables/<slug>/index.html` : donne le chemin et envoie le fichier (SendUserFile, depuis une copie dans le scratchpad si le chemin est en `\\wsl.localhost`). On commite `slides.md` et `index.html` ; l'aperçu et le PDF de test ne se commitent pas.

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

- Les règles visuelles et de ton de la DA sont les mêmes que pour les documents (voir le skill `document` et la spec de la DA) : mesuré ou estimé, l'IA se signale, un statut n'est jamais porté par la couleur seule, chiffres en mono.
- Pas de couleur, de police ni de taille en dur dans `slides.md`. Un besoin qui reviendra s'ajoute à `packages/design/kits/slides/slides.css` (et à la table ci-dessus) dans la même PR.
- Pas d'image ni de marque d'un tiers sans droit de l'utiliser.
- Le texte tient dans la slide sans réduire la police : si ça déborde, coupe ou fais deux slides.
