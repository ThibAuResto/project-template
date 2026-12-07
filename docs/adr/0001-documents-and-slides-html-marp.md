# ADR 0001 — Documents en HTML → PDF, présentations en Marp → HTML, DA en un seul fichier

- Status: Accepted
- Date: 2026-12-07
- Author: `modèle de projet`
- Domain: `group`

## Contexte
Le projet produit des supports (brief, bilans, pitch, présentations) qui doivent porter la même identité que le site et l'application, et la direction artistique change en cours de route (la DA neutre du modèle, puis celle du projet). Ces supports doivent se relire en PR et se régénérer en CI.

## Options envisagées
- **Word, PowerPoint ou Google Docs** : familiers. Contre : binaires illisibles en diff, la DA se recopie à la main dans chaque fichier, aucune vérification possible en CI.
- **HTML + CSS pour tout, rendu par un navigateur** : texte relu en PR, une DA en CSS partagée, génération en CI. Contre : demande un Chromium headless.

## Décision
- **Documents** : HTML avec le kit `packages/design/kits/document/`, convertis en PDF A4 par un navigateur Chromium headless (`build-pdf.sh`). Pas de .docx ni de .pptx.
- **Présentations** : Markdown Marp (`@marp-team/marp-cli` via `bunx`, version épinglée) avec HTML, CSS et JS, dans le thème `packages/design/kits/slides/`, livrées en un seul fichier HTML. Pas de .pptx ; le PDF ne sert qu'à tester l'export.
- **DA** : déclarée uniquement dans `packages/design/current.css`, lu par les deux kits et la maquette. Les kits n'ont aucune couleur ni police en dur.

## Conséquences
- Changer de DA = changer `packages/design/current.css` (skill `da`), puis régénérer les supports. Les scripts réécrivent la classe racine de la DA (`.doc` pour les documents via `da.css` généré, `section` pour les slides) : aucun support ne porte de classe propre à une DA.
- Aucune dépendance à installer : Marp passe par `bunx`, et le PDF utilise le Chrome du dev container (ou celui de Windows depuis WSL).
- Les skills `document` et `presentation` décrivent la marche à suivre ; les PDF de documents et les HTML de présentations sont versionnés, pas les aperçus.
- Les supports envoyés vivent dans `docs/deliverables/<slug>/`.
