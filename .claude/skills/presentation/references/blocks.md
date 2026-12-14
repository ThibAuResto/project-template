# Blocs du kit slides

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
