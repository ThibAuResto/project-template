# Blocs du kit document

Racine : `<body class="doc" data-doc-ref="Bilan · novembre 2026">`. `data-doc-ref` remplit l'en-tête de chaque page. `data-doc-foot` remplace la légende du pied, et `data-foot` sur une section la remplace pour cette page seulement.

| Besoin | Code |
|---|---|
| Page | `<section class="doc-page">…</section>` ; couverture : `doc-page doc-page--cover` |
| Couverture | `.doc-cover` > `.doc-kicker`, `h1.doc-title`, `p.doc-subtitle`, `dl.doc-meta` (`dt` / `dd`) |
| Titres et texte | `h2.doc-h1`, `h3.doc-h2`, `p.doc-lead`, `p.doc-p`, `.doc-label`, `.doc-small`, `ul.doc-list` |
| Ligne « carnet » | `.doc-row` > `.doc-aside` (libellé, horodatage, badge) + `.doc-main` (contenu) |
| Donnée exacte | `<span class="doc-data">08:42</span>` |
| Donnée estimée | `<span class="doc-data doc-est">14:20</span>` (le `≈` est ajouté tout seul) |
| Chiffres clés | `.doc-kpis` > `.doc-kpi` > `<b>7/10</b><span>libellé</span>` ; estimation : `.doc-kpi--est` |
| Badges | `.doc-badge` + `--auto` (mesuré par l'outil), `--self` (déclaré par une personne), `--ok`, `--ko`, `--partial`, `--est`, `--ia` |
| Tableau | `table.doc-table`, nombres alignés avec `td.doc-num` |
| Encadré | `.doc-note` (jamais de barre colorée sur le côté) |
| Texte rédigé par IA | `.doc-ai` > `.doc-ai-head` (badge `--ia` + titre), `p.doc-ai-text`, `.doc-ai-foot` (source des chiffres, obligatoire) |
| Surligneur | `<span class="doc-hl">7 sur 10</span>` : un par bloc au plus |
| Mention légale | `p.doc-legal` (texte du gabarit) : sur tout document qui sort de l'équipe, s'il y en a une |
