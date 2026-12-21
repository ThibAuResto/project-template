---
name: recurring-bugs
description: Relit les PR mergées, relève les problèmes vus au moins deux fois et propose pour chacun un test, une vérification ou une règle, en issues. À lancer toutes les 4 semaines environ.
disable-model-invocation: true
---

# /recurring-bugs

**But** : un bug corrigé à la main revient tant que rien ne l'arrête ; un problème vu deux fois devient un test, une vérification ou une règle. Tu proposes, l'utilisateur choisit, tu ne codes rien. **Preuve** : le tableau des problèmes récurrents, puis le lien de chaque issue créée, ou la phrase qui dit pourquoi il n'y en a pas.

1. Trouve la dernière revue de ce dépôt : `search/issues` avec `repo:<owner>/<repo> is:issue "Trouvé par recurring-bugs"` (ouvertes et fermées), puis, parmi les résultats, l'issue la plus récente dont le `## Constat` se termine par la marque « Trouvé par `/recurring-bugs` sur les PR #<a> à #<b> » ; une issue qui cite seulement le skill ne compte pas. Prends les PR mergées après #<b>, sinon depuis le début, 50 au plus, les plus récentes. S'il y en a moins de 20, dis-le et arrête-toi : trop peu pour qu'une répétition soit autre chose qu'un hasard.
2. Pour chaque PR, lis le corps, les commits (`pulls/<n>/commits`), les commentaires de relecture (`pulls/<n>/comments` et `pulls/<n>/reviews`) et ceux de la conversation (`issues/<n>/comments`). Un problème, c'est un bug corrigé (PR `fix`, issue `bug` fermée), un constat de relecture corrigé (commit « fix the review findings », constat listé dans le corps), une CI rouge réparée dans la PR, ou une PR qui en reprend une précédente.
3. Regroupe les problèmes de même cause, pas de même fichier : « une variable du shell non quotée » revient dans des scripts différents. Garde ceux vus dans au moins deux PR, et écarte ceux qu'une garde arrête déjà (test, hook, vérification de `tools/ci/`, règle de `CLAUDE.md`, issue ouverte ou fermée qui la propose, ici ou à la source).
4. Pour chacun, propose la garde la moins chère qui l'aurait arrêté : un test, puis une vérification automatique (lint, `tools/ci/`, hook), puis une ligne de « Règles du projet » de `CLAUDE.md` (relue par `rules-reviewer`), puis une consigne de skill. Une machine qui vérifie vaut mieux qu'une phrase qu'un modèle peut oublier. Dans un projet, une cause qui vient d'un fichier du modèle (`managed` dans `template/manifest.yml` du modèle) ou d'un skill tiers (`.claude/skills/SOURCES.md`) va à sa source, comme dans `/model-review`.
5. Montre un seul tableau : problème, PR où il apparaît, garde proposée, raison en une phrase. Puis, pour chaque ligne que l'utilisateur retient, crée l'issue comme le dit `/issue`, avec dans `## Constat` les PR en cause. Une issue de ce dépôt finit son `## Constat` par la marque de l'étape 1 (PR la plus ancienne et la plus récente relues), qui borne la revue suivante ; une issue envoyée à la source n'a pas de marque, qui y fausserait la revue. Sans issue créée dans ce dépôt, la prochaine revue relira ces PR.
