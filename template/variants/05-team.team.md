# Équipe

Qui fait quoi, à quel rythme, et comment on décide. À revoir à chaque changement de phase.

## Rôles

| Membre | Domaine |
|---|---|
{{TEAM_MEMBERS}}

Le tri des issues `idea` revient à `{{TRIAGE_OWNER}}`.

## Rythme

- Pas d'engagement horaire fixe : chacun annonce sa disponibilité de la semaine au point hebdo.
- Un point de synchro par semaine, un deuxième si besoin.
- Chaque semaine, une tâche planifiée Claude peut ouvrir une PR avec le deck de la semaine écoulée (`docs/deliverables/weekly-<année>-w<semaine>/`). Son prompt : [`tools/claude/weekly-summary.md`](../tools/claude/weekly-summary.md). Seule exception à « une PR = une issue » : cette PR n'a pas d'issue (pas de `Closes`).
- Le reste se fait en asynchrone : on ne travaille pas forcément au même moment.
- GitHub fait foi : issues pour les tâches et les discussions, PR pour les changements.

## Décisions

- **Technique, dans son domaine** : chacun décide seul, par un ADR (`docs/adr/`, modèle [`template.md`](adr/template.md)). Les autres le relisent ; une contestation renvoie la question au groupe (voir Cycle d'un ADR).
- **Ce qui touche plusieurs domaines** (langage, hébergement…) **et tout le reste** (produit, prix, périmètre…) : décision de groupe. On cherche le consensus : personne ne bloque, même si l'option retenue n'était pas la sienne au départ. Sans consensus, la majorité tranche.
- Toute décision est écrite dans son issue. Si elle change la référence, elle va aussi dans `docs/` (issue `product`) ou dans un ADR.

## Cycle d'un ADR

`Proposed` (en relecture) → `Accepted` ou `Rejected`. C'est l'auteur qui change le statut après relecture. Si un relecteur conteste, l'ADR reste `Proposed` et la question passe au groupe. Un ADR rejeté reste dans le dépôt : on en écrit un nouveau (nouveau numéro) plutôt que de réécrire l'ancien. Quand une décision acceptée change, l'ancien ADR passe à `Superseded by NNNN`.

Le code qui repose sur un ADR (le squelette d'une stack, par exemple) attend que l'ADR soit `Accepted` et sa PR mergée : il se fait dans une autre issue, pour qu'une contestation ne laisse pas de code à jeter. L'auteur passe l'ADR en `Accepted` (ou `Rejected`) dans sa PR, avant le merge.

## Workflow

Le minimum, pour tout le monde, est ce que GitHub et la CI imposent déjà :

- une issue, une branche `<type>/<n°>-<slug>` depuis `main` (en session cloud Claude Code, la branche imposée par la session), une PR vers `main` (squash) ;
- des commits et un titre de PR en Conventional Commits ;
- la CI verte avant le merge.

L'outillage Claude (`/task-start`, `/task-ship`, skills) est facultatif : chacun travaille avec ses outils.

**Relecture selon le risque**, décrite et appliquée par [`.github/CODEOWNERS`](../.github/CODEOWNERS) :

- textes sans décision (`README.md`, `docs/deliverables/`) : pas de relecture humaine une fois la CI verte ;
- changement ordinaire, `docs/` et ADR compris : un relecteur, de préférence le responsable du domaine touché ;
- chemins risqués (garde-fous de `.claude/` et `tools/`, hooks git, détection des secrets, CI, ruleset, dev container, données personnelles) : deux relecteurs dès trois membres, l'autre membre à deux.

GitHub refuse le merge sans l'approbation d'un propriétaire du fichier (« Require review from Code Owners » de `protect-main`) sur un dépôt public, ou privé avec un plan payant ; ailleurs, la règle tient par la relecture. C'est l'auteur qui fusionne sa PR.

**Langue** : code, noms de fichiers, branches, commits et valeurs techniques (statuts d'ADR compris) en anglais. Le contenu des docs et des ADR peut être en français.
