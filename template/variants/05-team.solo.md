# Équipe

Projet mené seul. Ce document dit comment on décide et on livre ; il passe en version « équipe » (rôles, relecture croisée) quand quelqu'un rejoint le projet.

## Rôle

| Membre | Domaine |
|---|---|
{{TEAM_MEMBERS}}

Le tri des issues `idea` revient à `{{TRIAGE_OWNER}}`.

## Décisions

- Toute décision est écrite dans son issue. Si elle change la référence, elle va aussi dans `docs/` (issue `product`) ou dans un ADR (`docs/adr/`, modèle [`template.md`](adr/template.md)).
- Une décision produit ouverte se tranche par `/grilling`, jamais en passant.

## Cycle d'un ADR

`Proposed` → `Accepted` ou `Rejected`, après une relecture à froid (le lendemain, ou par `code-review`). Un ADR rejeté reste dans le dépôt. Quand une décision acceptée change, l'ancien ADR passe à `Superseded by NNNN`.

L'ADR et le code qui en découle (le squelette d'une stack, par exemple) peuvent aller dans la même PR : l'ADR y est écrit `Proposed` et passe `Accepted` après la revue `code-review` de `/task-ship`, avant le merge. Si la revue le conteste, on tranche avant de poursuivre le code.

## Workflow

- une issue, une branche `<type>/<n°>-<slug>` depuis `main` (en session cloud Claude Code, la branche imposée par la session), une PR vers `main` (squash) ;
- des commits et un titre de PR en Conventional Commits ;
- la CI verte avant le merge ; la revue `code-review` de `/task-ship` tient lieu de relecture.

**Langue** : code, noms de fichiers, branches, commits et valeurs techniques (statuts d'ADR compris) en anglais. Le contenu des docs et des ADR peut être en français.
