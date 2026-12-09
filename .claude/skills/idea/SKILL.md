---
name: idea
description: Parque une idée, une amélioration ou un bug hors du périmètre de l'issue en cours du projet, sous forme d'issue GitHub, sans l'implémenter. À utiliser dès qu'une idée hors périmètre surgit pendant une session.
---

# /idea <description>

But : ne rien perdre **et** ne pas se disperser. On note, on ne fait pas.

1. Formule en 1 ligne de titre (français) + 2 à 5 lignes de corps : le constat, l'idée, d'où elle vient (issue/fichier en cours).
2. Crée l'issue (commande lancée comme le dit `CLAUDE.md`, « Environnement ») :
   `gh api repos/{owner}/{repo}/issues -f title="…" -F body=@.git/gh-body.md -f "labels[]=idea"`, le corps écrit dans ce fichier comme le dit `CLAUDE.md` (« Environnement », texte d'une issue)
   (label `bug` à la place de `idea` si c'est un défaut avéré ; pas de milestone : le tri le fera.)
3. Donne le lien en une ligne, puis **reprends l'issue en cours** là où tu en étais.
