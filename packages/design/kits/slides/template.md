---
marp: true
theme: project
lang: fr
paginate: true
header: "<span class='logo'>{{PROJECT_TITLE}}</span><span>Titre de la présentation · JJ/MM/AAAA</span>"
---

<!--
  Gabarit de présentation (Marp, 16:9).
  À copier dans docs/deliverables/<slug>/slides.md, puis :
  packages/design/kits/slides/build-slides.sh docs/deliverables/<slug>/slides.md --png
  Une slide = un bloc séparé par une ligne « --- ». Classes de slide : cover, statement.
-->

<!-- _class: cover -->
<!-- _paginate: false -->

<span class="label">Type de présentation · version</span>

# Titre de la présentation, une idée

<p class="lead">Une phrase qui dit à qui elle s'adresse et ce qu'elle doit faire décider.</p>

---

<!-- _class: statement -->

Une seule phrase forte, que le lecteur doit retenir.

---

## Titre de slide

<div class="cols">
<div>

### Colonne de gauche

Texte court. Un chiffre exact : <span class="data">08:42</span>. Un chiffre estimé : <span class="data est">14:20</span>.

</div>
<div>

### Colonne de droite

- Une idée par puce
- Pas plus de quatre puces

</div>
</div>

---

## Dernière slide

Une conclusion, un appel à l'action.

<!-- Mention légale du projet, s'il en a une (sinon, retire la ligne) : -->
<p class="legal">{{LEGAL_NOTICE}}</p>
