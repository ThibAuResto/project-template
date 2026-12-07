---
name: da
description: Crée ou change la direction artistique (DA) du projet — spec, tokens, polices — puis la branche sur les documents, les présentations et la maquette. À utiliser quand on choisit une première DA (le modèle livre une DA neutre), qu'on en essaie plusieurs, ou qu'on en change. Pour un écran ou un composant précis, c'est `impeccable`.
---

# da

Une DA vit dans `packages/design/directions/<slug>/` : `spec.md` (les règles, en français) et `tokens.css` (les variables, sous la classe racine `.<slug>`). **Une seule ligne choisit la DA courante** : l'import de [packages/design/current.css](../../../packages/design/current.css). Les kits (documents, slides, maquette) ne lisent que des tokens : ils suivent sans changement.

La DA livrée par le modèle est `directions/neutral/`. Elle sert de **référence des noms de tokens** : une nouvelle DA définit les mêmes variables (`--bg`, `--text`, `--accent`, `--font-*`, `--fs-*`, `--sp-*`, états `ok` / `ko` / `partial`…). Ne la supprime pas : elle est suivie par le modèle.

## Étapes

1. **Cadrer** (une série de questions, avec une recommandation marquée) : public, ton, références aimées ou à éviter, contraintes (marques tierces à ne pas imiter, mention légale, accessibilité). Lis `docs/01-product.md` d'abord ; n'invente pas la cible.
2. **Proposer** avec le plugin `impeccable` : deux ou trois pistes nettement différentes, chacune en quelques lignes (parti pris, typographie, palette, une phrase sur le ton). L'utilisateur choisit ; **ne tranche pas à sa place**.
3. **Écrire la DA** retenue dans `packages/design/directions/<slug>/` (slug en anglais, kebab-case) :
   - `tokens.css` : copie la structure de `directions/neutral/tokens.css` (mêmes variables, thème clair et sombre), classe racine `.<slug>` ;
   - `spec.md` : parti pris, typographie (rôle de chaque police), couleurs (rôle de chaque token), règles d'usage et ce qu'il ne faut pas faire.
4. **La brancher** : dans `current.css`, remplace la 1re ligne par `@import url("directions/<slug>/tokens.css");` et la 2e par l'URL Google Fonts de ses polices. Dans `packages/design/mockup/index.html`, mets `class="<slug>"` sur `<body>`.
5. **Vérifier** :
   - contrastes AA (texte 4,5:1, grands textes et éléments d'interface 3:1) sur fond clair et sombre, pour chaque couple texte / fond des tokens ; donne le tableau ;
   - `packages/design/kits/document/build-pdf.sh packages/design/kits/document/example/index.html --png` (régénère aussi `da.css`) et `packages/design/kits/slides/build-slides.sh packages/design/kits/slides/template.md --png` ; regarde les deux aperçus (outil Read) ;
   - la maquette : `/run` sur `packages/design/` (`.claude/launch.json`), si le projet a un front web.
6. **Écrire la décision** : la DA retenue et pourquoi, dans `CLAUDE.md` (ligne « La direction artistique ») et, si c'est un choix qui engage, une issue `product` fermée par la PR. Commite `directions/<slug>/`, `current.css`, `mockup/index.html` et `kits/document/da.css` ensemble.

## À ne pas faire
- Pas de couleur ni de police en dur dans les kits : un besoin nouveau devient un token, ajouté aussi à `neutral` s'il sert à tous les projets (alors c'est une issue du modèle de projet).
- Ne modifie pas `da.css` à la main : `build-pdf.sh` le régénère.
- Pas de nom, de logo ni de style qui imite une marque tierce.
