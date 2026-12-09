---
name: sort
description: Tri hebdomadaire des issues `idea` du projet (10 minutes) — pour chacune, propose de la transformer en vraie issue, de la garder ou de la fermer, attend les choix, puis les applique. Ne code rien.
disable-model-invocation: true
---

# /sort

Le tri de 10 minutes par semaine que prévoit `CLAUDE.md` (« Garde-fou », règle 2). Le tri des `idea` revient à {{TRIAGE_OWNER}} ([docs/05-team.md](../../../docs/05-team.md)) : tu proposes, il décide. **Tu ne codes rien** pendant un tri, même une idée « rapide ».

Lance les commandes comme le dit `CLAUDE.md` (« Environnement »). Le jalon en cours est nommé dans `CLAUDE.md` (« Le quoi faire maintenant »).

1. **Lister** les issues ouvertes avec le label `idea`, les plus anciennes d'abord :
   `gh api "repos/{owner}/{repo}/issues?labels=idea&state=open&per_page=100&sort=created&direction=asc" --paginate`.
   Lis le corps et les commentaires de chacune. S'il y en a plus de 10, prends les 10 plus anciennes : le reste attendra le prochain tri. Dis-le.
2. **Proposer**, en un seul tableau (une ligne par issue : n°, titre, proposition, raison en une phrase) :
   - **Transformer** : l'idée sert le jalon en cours, ou en débloque une issue. Propose le nouveau titre, le label (`enhancement`, `bug`, `product` ou `documentation`), les critères d'acceptation et le jalon (en cours, ou aucun si elle attend).
   - **Garder** : l'idée vaut quelque chose, mais pas maintenant (hors MVP, après un jalon). Elle reste `idea`.
   - **Fermer** : déjà faite, en doublon (cite l'issue), contraire à une décision des docs ou d'un ADR (cite où), ou hors du périmètre du produit.

   Appuie chaque proposition sur la référence produit (`README.md`, `docs/`, ADR) et sur les règles non négociables de `CLAUDE.md`. Une idée qui les remettrait en cause devient une issue `product`, pas une modification en passant.
3. **Attendre** les choix de l'utilisateur. Il peut tout valider d'un mot ou changer ligne par ligne.
4. **Appliquer**, seulement ce qui a été validé. Corps et commentaires passent par `.git/gh-body.md`, comme le dit `CLAUDE.md` (« Environnement », texte d'une issue) :
   - transformer : `gh api -X PATCH repos/{owner}/{repo}/issues/<n°> -f title="…" -F body=@.git/gh-body.md`, plus `-F milestone=<n° du jalon>` si l'issue entre dans le jalon, puis `gh api -X DELETE repos/{owner}/{repo}/issues/<n°>/labels/idea` et `gh api repos/{owner}/{repo}/issues/<n°>/labels -f "labels[]=<label>"` (les autres labels restent) ;
   - garder : rien à faire ;
   - fermer : `gh api repos/{owner}/{repo}/issues/<n°>/comments -F body=@.git/gh-body.md` (la raison en une phrase), puis `gh api -X PATCH repos/{owner}/{repo}/issues/<n°> -f state=closed -f state_reason=not_planned` (`state_reason=completed` si elle est déjà faite, avec le lien vers la PR).
5. **Bilan** en 3 lignes : combien d'issues transformées, gardées et fermées, et l'issue à prendre ensuite (celle du jalon en cours qui débloque le plus). Propose `/task-start <n°>`.
