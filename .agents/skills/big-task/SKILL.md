---
name: big-task
description: "Découpe une grosse demande en issues, fait valider le tout une seule fois, puis confie chaque issue à un sous-agent jusqu'aux PR prêtes. À lancer sur une demande qui prendra plusieurs PR ; pour une seule issue, c'est `/task-start`."
argument-hint: "<demande | n° d'issues>"
disable-model-invocation: true
---

# /big-task <demande | n° d'issues>

**But** : l'utilisateur donne une grosse demande, répond une fois, et revient à des PR prêtes à merger. **Preuve** : le découpage et le plan montrés en un message, puis le point final : chaque PR avec l'état de ses vérifications, l'ordre de merge, ce qui est bloqué et pourquoi.

Une issue, une branche, une PR, avec les preuves de `/task-ship` : rien de cela ne change, et l'utilisateur merge. Seul change le feu vert : un pour toute la demande, à la place d'un par issue.

1. **Découper.** Lis la demande, ou les issues données, et les docs qu'elles touchent. Chaque issue donne une PR qui se merge seule et laisse `main` en état de marche. Deux morceaux qui changent les mêmes fichiers, ou dont l'un a besoin de l'autre, se suivent ou n'en font qu'un : coupe pour qu'un maximum d'issues soient indépendantes. S'il n'en reste qu'une, dis-le et suis `/task-start`. Un point `product` à trancher passe d'abord : arrête-toi et propose `/grilling`, parce que des agents bâtiraient sur une réponse inventée.
2. **Demander une seule fois.** En un message : un tableau (issue, ce qu'elle change, fichiers, dépend de), puis pour chacune le plan que demande `/task-start`, puis toutes les questions sur le « quoi », avec ta recommandation. Préviens que plusieurs agents consomment le quota de l'abonnement plus vite qu'une session. Attends le feu vert.
3. **Préparer.** Crée les issues qui manquent comme le dit `/issue`, et commente sur chacune son plan validé et les réponses qui la concernent. Pars d'un `origin/main` à jour.
4. **Répartir.** Un sous-agent par issue indépendante, en arrière-plan, chacun dans son worktree (`isolation: worktree`), trois à la fois au plus : au-delà, leurs tests et leurs serveurs se gênent sur la même machine. Donne à chacun la consigne de `references/brief.md`. Une issue qui touche les mêmes fichiers qu'une autre en cours attend sa fin.
5. **Suivre.** Un sous-agent ne peut pas parler à l'utilisateur : s'il s'arrête sur une question, pose-la, laisse avancer les autres, puis renvoie-lui la réponse. S'il attend une permission, préviens l'utilisateur tout de suite : lui seul peut y répondre, dans l'app. Quand il rend une PR, vérifie toi-même qu'elle existe, que ses preuves couvrent les critères et que la CI est verte ; un rouge, un conflit ou une preuve qui manque lui revient. Son compte rendu n'est pas une preuve.
6. **Faire le point** quand plus rien n'avance sans l'utilisateur : les PR dans l'ordre de merge conseillé, avec la raison de l'ordre ; les issues bloquées ; ce qui attend un merge.

**Une issue qui dépend d'une PR pas encore mergée attend le merge.** Pas de branche posée sur une autre : au squash, elle garderait les anciens commits et demanderait de réécrire l'historique poussé. Quand l'utilisateur annonce le merge, reprends à l'étape 4 avec les issues débloquées, sans redemander de feu vert, sauf si ce qui a été mergé change leur plan.

Lance ce skill depuis une session normale, locale ou cloud, où les hooks et les règles `deny` du dépôt valent aussi pour les sous-agents. Pas depuis un projet (« Projects ») de Claude Code : ses sessions cloud ne les chargent pas, et les gardes n'y tiendraient plus.
