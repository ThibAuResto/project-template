---
name: da
description: Crée ou change la direction artistique (DA) du projet — spec, tokens, polices — puis la branche sur les documents, les présentations et la maquette. À utiliser quand on choisit une première DA (le modèle livre une DA neutre), qu'on en essaie plusieurs, ou qu'on en change. Pour un écran ou un composant précis, c'est `impeccable`.
---

# da

**But** : une DA choisie par l'utilisateur, écrite une fois, et que documents, présentations et maquette suivent sans retouche. **Preuve** : le tableau des contrastes, les aperçus PNG du document d'exemple et du gabarit de slides (regardés), la maquette ouverte si le projet a un front web.

## Le choix revient à l'utilisateur
Cadre d'abord (public, ton, références aimées ou à éviter, contraintes : accessibilité, mention légale, marques tierces), en lisant `docs/01-product.md` : n'invente pas la cible. Puis propose, avec `impeccable`, deux ou trois pistes nettement différentes (parti pris, typographie, palette, ton). **Ne tranche pas à sa place.** Aucun nom, logo ni style qui imite une marque tierce.

## Comment une DA est rangée
- Dossier `packages/design/directions/<slug>/` (slug anglais, kebab-case) : `spec.md` (parti pris, rôle de chaque police et de chaque token, usages et interdits, en français) et `tokens.css` (classe racine `.<slug>`, thèmes clair et sombre).
- `directions/neutral/` est la **référence des noms de tokens** (`--bg`, `--text`, `--accent`, `--font-*`, `--fs-*`, `--sp-*`, états `ok` / `ko` / `partial`…) : une nouvelle DA définit les mêmes. Ne la supprime pas, le modèle la suit.
- **Une seule ligne choisit la DA** : l'import de [packages/design/current.css](../../../packages/design/current.css), dont la 2e ligne charge ses polices (Google Fonts). La maquette `packages/design/mockup/index.html` porte `class="<slug>"` sur `<body>`.
- Les kits ne lisent que des tokens : pas de couleur ni de police en dur. Un besoin nouveau devient un token, ajouté aussi à `neutral` s'il sert à tous les projets (issue du modèle).
- `kits/document/da.css` est généré par `build-pdf.sh` : jamais à la main, mais commité avec la DA.

## Vérifier
- Contrastes AA (texte 4,5:1 ; grands textes et éléments d'interface 3:1), pour chaque couple texte / fond des tokens, en clair et en sombre.
- `packages/design/kits/document/build-pdf.sh packages/design/kits/document/example/index.html --png` et `packages/design/kits/slides/build-slides.sh packages/design/kits/slides/template.md --png`.
- La maquette : `/run` sur `packages/design/` (`.claude/launch.json`).

La DA retenue et sa raison vont sur la ligne « La direction artistique » de `CLAUDE.md`, et dans une issue `product` fermée par la PR si le choix engage.
