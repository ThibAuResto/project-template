---
name: model-review
description: Revoit les consignes (AGENTS.md, method.md, skills, hooks, règles deny) et retire celles qui ne servent plus. À lancer à chaque nouveau modèle.
disable-model-invocation: true
---

# /model-review

**But** : chaque consigne corrige un défaut d'un modèle ; le suivant ne l'a peut-être plus, et elle le gêne alors sans rien apporter. **Preuve** : le lien d'une issue de revue qui donne, pour chaque consigne essayée, son défaut corrigé, l'essai et la décision ; `/task-start` en fera la PR.

1. Demande à l'utilisateur de lancer `/doctor prompt-audit` dans cette session et lis son rapport. Si la commande n'existe pas dans sa version de Claude Code, fais l'audit toi-même : consignes datées, contradictoires, ou qui citent un fichier ou une commande disparus.
2. Fais l'inventaire : les règles de `AGENTS.md`, `.claude/method.md`, `.claude/web.md` et `.claude/privacy.md`, les skills, les hooks (`tools/claude/hooks/`) et les règles `deny` de `.claude/settings.json`. Est candidat ce dont le défaut corrigé, d'après sa raison et l'audit, ne se voit peut-être plus, ou ce qui n'a pas de raison retrouvée. Dans un projet, un candidat venu du modèle (fichier `managed` de `template/manifest.yml` du modèle : `method.md`, `web.md`, `privacy.md`, `.claude/settings.json`, hooks, `tools/ci/`, skills et agents du modèle) ou d'un skill tiers (`.claude/skills/SOURCES.md`) va à sa source par une issue : retiré sur place, il ferait un conflit à chaque mise à jour.
3. Essaie les autres sur une branche locale jetable, tirée de `main`, jamais poussée, sauf en session cloud, où une nouvelle session ne la lit que poussée : avec l'accord de l'utilisateur, pousse-la sous `trial/<modèle>` et supprime-la après. Retire ensemble ceux qui ne sont pas des gardes ; pour un hook ou une règle `deny`, prépare le retrait et montre-le, l'utilisateur l'applique. L'utilisateur ouvre une nouvelle session sur cette branche et y refait une ou deux tâches où les défauts se montraient (l'issue d'une PR récente, la demande qui a fait naître une règle), puis te dit le résultat. Aussi bon : les retraits sont confirmés. Sinon, remets les candidats un à un jusqu'à retrouver le bon résultat. Ensuite, reviens sur ta branche et supprime la branche jetable (`git branch -D`) : seul le verdict sert.
4. Crée avec `/issue` l'issue « Revoir les consignes pour <modèle> » : les retraits confirmés, et les raisons à préciser pour ceux qui restent. Puis donne à l'utilisateur la commande `/task-start <n°>`.

Une **garde** (règle des « Gardes » de `method.md`, ou la règle `deny`, le hook ou la CI qui la tient) ne se retire pas parce que l'essai s'en passe : elle protège d'une erreur rare, qu'un essai ne montre pas. On la retire seulement si un autre mécanisme la tient.
