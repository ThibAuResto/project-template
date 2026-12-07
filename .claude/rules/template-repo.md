# Dépôt du modèle de projet

Ces instructions ne valent que pour le dépôt du modèle. Ce fichier ne figure pas dans `template/manifest.yml` et ne part donc dans aucun projet.

- **Projet** : le modèle de projet. C'est le point de départ des projets de l'équipe : méthode Claude Code, skills, hooks, CI, dev container, direction artistique et kits. Le skill `bootstrap` le rend dans chaque projet.
- **`CLAUDE.md` est un seed** : ses `{{…}}` restent tels quels ici, car le rendu les remplace dans chaque projet. Ne les remplis pas et n'y ajoute rien de propre au modèle : ça va dans ce fichier.
- **Décisions de création du modèle** : [template/DECISIONS.md](../../template/DECISIONS.md). Ne rediscute pas une décision qui y est prise : un changement passe par une issue `product`.
- **Jalon en cours** : **v1 — modèle utilisable**. Il remplace `{{CURRENT_MILESTONE}}` de `CLAUDE.md` : au changement de jalon, on modifie cette ligne-ci, jamais `CLAUDE.md`. Issues du jalon : `gh issue list --milestone "v1 — modèle utilisable"` en local ; en session cloud, `gh api 'repos/ThibAuResto/project-template/issues?milestone=<n°>&state=open'` (n° via `gh api repos/ThibAuResto/project-template/milestones`).

## Commandes
- Avant une PR : `tools/ci/local-checks.sh "<titre>"` après un `git fetch origin main`, puis `template/test/selftest.sh` (rendu toutes options puis aucune, hooks, commitlint ; workflow `Modèle` en CI).
- Un fichier ajouté au modèle n'arrive dans les projets que s'il est listé dans `template/manifest.yml`.

## Limites connues
- En session cloud, le proxy bloque les réglages du dépôt, les rulesets (`protect-main`) et la création de tags : ces étapes se font dans l'interface web de GitHub. GraphQL y est refusé aussi (`gh issue list`, `gh pr`) : passer par `gh api repos/ThibAuResto/project-template/…` (REST).
- En session cloud, `dockerd` se lance (`nohup dockerd &`), mais le proxy refuse `pkg-containers.githubusercontent.com` (fichiers des images GHCR) et `dl.google.com` (Chrome), et les `RUN` d'un build n'ont pas le proxy (apt échoue) : le dev container ne s'y construit pas en entier sans ajouter ces hôtes et passer le proxy au build.
