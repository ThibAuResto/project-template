---
paths:
  - ".claude/skills/**"
  - ".agents/skills/**"
---
# Écrire un skill

Ne vaut que pour les skills maison : les skills tiers de `SOURCES.md` restent tels que leur source les livre, sauf les retouches qui y sont décrites.

La description est le seul texte chargé à chaque session : de 50 à 300 caractères, qui disent ce que fait le skill puis quand s'en servir, avec les mots que l'utilisateur emploierait. Le déroulé n'y a pas sa place.

Le corps commence par **But** et **Preuve**, puis tient en prose à l'impératif. Un titre ou un gras n'y entre que s'il aide à retrouver une consigne ; une liste numérotée sert seulement à des étapes dans l'ordre.

Le détail rare (cas particuliers, exemples, modèles de texte) va dans `references/`, les commandes fixes dans `scripts/`. Le corps dit à quel moment ouvrir chaque fichier.

Teste chaque ligne en la retirant : si le comportement de l'agent ne change pas, supprime-la. Ne répète ni ce que `method.md` dit déjà, ni ce qu'une machine vérifie (CI, commitlint, ruleset, hooks).

L'en-tête porte `argument-hint` quand le skill prend un argument, et `disable-model-invocation: true` quand il pousse, crée un dépôt ou une PR, paie, ou engage un travail, avec le même `agents/openai.yaml` que `task-start`, qui dit la même chose à Codex (`tools/claude/hooks/test.sh` le vérifie). Le vrai dossier est dans `.agents/skills/`, un lien dans `.claude/skills/`, pour que les deux outils lisent le même. Exception : un skill qui n'écrit qu'une issue, réversible et montrée avant création (`idea`, `issue`).
