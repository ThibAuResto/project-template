---
name: issue
description: Crée une issue GitHub du projet prête à prendre (titre, constat, à faire, critères d'acceptation, label, jalon, assigné) à partir d'une description, sans la commencer. À utiliser quand l'utilisateur demande une tâche pour le backlog. Ce qui surgit en cours de session, hors de l'issue en cours, passe par `/idea`.
---

# /issue [type] <description>

But : une tâche décrite en une phrase devient une issue que n'importe qui peut prendre. On crée, on ne commence pas : ni branche, ni code.

Lance les commandes comme le dit `CLAUDE.md` (« Environnement »). Le jalon en cours est nommé dans `CLAUDE.md` (« Le quoi faire maintenant »).

Les étapes 1 à 3 sont la rédaction ; `/task-start` les reprend, puis montre l'issue et attend l'accord avant de la créer.

1. **Type et label** : si le premier mot est un type de la table, retire-le de la description ; sinon déduis le type de la description.

   | Type donné | Label |
   |---|---|
   | `enhancement`, `feat`, `chore`, `ci`, `test`, `refactor` | `enhancement` |
   | `bug`, `fix` | `bug` |
   | `documentation`, `docs` | `documentation` |
   | `product` (question produit ou de stack à trancher) | `product` |

   Garde le type de commit (`feat`, `fix`, `chore`, `ci`, `docs`, `test`, `refactor`) : il sert au préfixe de branche de `/task-start`. Une issue `product` prend `docs`.
2. **Rédiger**, en français, avec le vocabulaire de [docs/04-glossary.md](../../../docs/04-glossary.md) :
   - un titre d'une ligne ;
   - **Type** : le type de commit, sur une ligne ;
   - **Constat** : pourquoi, en 1 à 3 lignes (doc, ADR ou issue d'origine cités) ;
   - **À faire** : ce qu'on change, sans plan de code ;
   - **Critères d'acceptation** : cases à cocher vérifiables ; une dépendance s'écrit « Dépend de #n ».

   Une tâche qui contredit une décision des docs ou d'un ADR devient une issue `product`, pas un changement en passant. Si la description est trop vague pour écrire des critères, pose **une** question avant de continuer.
3. **Jalon et assigné** :
   - jalon en cours si la tâche le sert ou en débloque une issue, sinon aucun ;
   - assigné seulement si la description nomme un membre : son identifiant GitHub est dans [docs/05-team.md](../../../docs/05-team.md) (« Rôles »).
4. **Créer**, en passant le corps par un fichier comme le dit `CLAUDE.md` (« Environnement », texte d'une issue) :
   `gh api repos/{owner}/{repo}/issues -f title="<titre>" -f "labels[]=<label>" -F body=@.git/gh-body.md`, plus `-F milestone=<n° du jalon>` et `-f 'assignees[]=<login>'` si besoin.
   Si GitHub refuse la création à cause de l'assigné (erreur 422 : personne qui n'est pas collaborateur du dépôt, rien n'est créé), relance sans `assignees` et dis-le. S'il crée l'issue mais renvoie `assignees` vide, ne relance pas (ce serait un doublon) : dis-le.
5. Donne le lien, le label, le jalon et l'assigné en une ligne, puis reprends ce que tu faisais. Pour la commencer : `/task-start <n°>`.
