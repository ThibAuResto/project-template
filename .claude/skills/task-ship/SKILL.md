---
name: task-ship
description: Termine l'issue en cours du projet, de bout en bout — critères, vérifications locales identiques à la CI, commit et push, PR vers main créée ou mise à jour, revue code-review en high avec correction des findings validés, Auto-fix, lien et état de la CI. Ne merge jamais. Ne le lancer que si l'utilisateur le tape ou le demande dans son message, ou depuis `/task-start <n°> auto` ; sinon, le proposer.
---

# /task-ship [auto]

Le point d'entrée **unique** de fin de tâche. L'utilisateur le tape ou le demande dans son message (voir « Skills » de `method.md`), ou `/task-start <n°> auto` le lance avec l'argument `auto` ; ne le lance jamais de toi-même en dehors de ce cas. Tu enchaînes les étapes ci-dessous dans l'ordre, sans lancer d'autre skill réservé à l'utilisateur (`/task-start`, `/ship`).

**Mode `auto`** : seule la revue change (étape e, constats corrigés sans demander, et sa trace dans le corps de la PR, étape d). Tout le reste tient : un critère non rempli ou une vérification en échec arrête la chaîne, jamais de `--no-verify` ni de vérification contournée, jamais de merge. **Une question, et tu t'arrêtes** : une information manque ou un point est ambigu → tu la poses à l'utilisateur, avec ta recommandation, au lieu de deviner.

Lance les commandes comme le dit `CLAUDE.md` (« Environnement ») : sur le poste local, git et gh dans WSL, les vérifications et la génération des supports dans le dev container. Le numéro d'issue est dans le nom de la branche (`<type>/<n°>-<slug>`) ; en session cloud (branche `claude/…`), dans le `Closes #n` des commits ou de la PR.

## a. Critères de l'issue

1. Relis l'issue (`gh api repos/{owner}/{repo}/issues/<n°>`). Pour chaque critère d'acceptation, dis s'il est rempli et comment tu l'as vérifié. **Un critère non rempli arrête la chaîne** : on en parle.
2. Vérifie au passage :
   - **Doc** : si une décision a changé, le doc de `docs/` ou un ADR (`docs/adr/`) est mis à jour dans cette PR ; si une commande a changé, `CLAUDE.md` aussi.
   - **Idées croisées en route** : parquées avec `/idea`, pas codées.
   - **App** (dès qu'elle existe) : tests, typecheck, lint et build de la section « Commandes » de `CLAUDE.md`, puis l'app lancée dans le navigateur sans erreur console (`/run`).

## b. Vérifications locales, identiques à la CI

1. **Supports modifiés** : si la branche change le source d'un document ou d'une présentation de `docs/deliverables/` (ou le cas de test du kit), régénère-le avec son script (`packages/design/kits/document/build-pdf.sh … --png`, `packages/design/kits/slides/build-slides.sh … --png`), regarde l'aperçu, et prépare la sortie (PDF ou HTML) pour le commit. Même chose pour `packages/design/kits/document/da.css` si `packages/design/current.css` ou une direction change.
2. **Choisis le titre de la PR** maintenant : conventionnel, type en anglais (`feat`, `fix`, `chore`, `docs`, `ci`, `test`, `refactor`…), sujet en français, sans majuscule obligatoire. Exemple : `ci: aligner les skills de workflow sur la CI`. Il devient le commit de squash sur `main`.
3. `git fetch origin main`, puis lance **`tools/ci/local-checks.sh "<titre prévu>"`** (sur le poste local : fetch dans WSL, script dans le dev container). Il rejoue ce que vérifie la CI :
   - commitlint sur `origin/main..HEAD` et sur le titre (config `tools/commitlint/`) ;
   - shellcheck sur tous les scripts suivis, dans la version épinglée en CI ;
   - régénération des supports dont le dossier change sur la branche (tous si le kit, la DA ou le script change, ou avec `--all` ; la CI, elle, régénère toujours tout), et `da.css` à jour (il remet ensuite les sorties dans leur état d'avant, sauf un `da.css` qui n'était pas à jour : celui-là est à commiter) ;
   - si `.github/` change : validation des workflows ;
   - aucun `.env` suivi (gitleaks, lui, ne tourne qu'en CI) ;
   - aucun lockfile npm, yarn ou pnpm suivi ou nouveau (bun seulement).
4. **Un échec arrête la chaîne** : corrige, puis relance le script. Un commit déjà poussé et hors format se corrige par un nouveau commit, pas en réécrivant l'historique poussé.

## c. Commit et push

- Commits conventionnels, en anglais, sans signature Claude (voir `method.md`). Pas de `.env`, pas de clé, pas d'aperçu `*.png` ni de `slides.pdf` (ignorés par git).
- En session cloud (branche `claude/…`), au moins un commit porte `Closes #<n°>` : sinon, ajoute-le au corps du prochain commit.
- `git push -u origin <branche>`.

## d. PR vers `main`

- **Pas de PR ouverte** pour la branche (`gh api "repos/{owner}/{repo}/pulls?head={owner}:<branche>&state=open" --jq ".[].number"` vide) : `gh api repos/{owner}/{repo}/pulls -f base=main -f head=<branche> -f title="<titre prévu>" -F body=@.git/gh-body.md`.
- **PR déjà ouverte** : mets-la à jour avec `gh api -X PATCH repos/{owner}/{repo}/pulls/<n°> -f title="…" -F body=@.git/gh-body.md`.
- Corps en français : résumé, critères de l'issue cochés (avec comment chacun a été vérifié), comment tester, `Closes #<n°>`, sans signature Claude. En mode `auto`, ajoute une section **Constats écartés** (étape e) : un par ligne, avec la raison. Écris-le dans `.git/gh-body.md` (voir `CLAUDE.md`), **relis le fichier** avant de créer ou de mettre à jour la PR, et si l'écriture a échoué, arrête-toi : jamais le texte de l'issue à la place.

## e. Revue

1. `git fetch origin main`, puis appelle le skill intégré **`code-review`** avec `args: "high origin/main...HEAD plus uncommitted changes"`. C'est lui, pas `engineering:code-review`, qui connaît `CLAUDE.md` et rapporte des findings.
   **En même temps**, si la section « Règles du projet » de `CLAUDE.md` contient des règles et que la branche touche le code de l'application, un texte vu par l'utilisateur ou un support marketing, lance le sous-agent **`rules-reviewer`** sur la même plage : il vérifie ces règles, que `code-review` ne couvre pas. Pour une branche qui ne touche que l'outillage, la CI ou des docs internes, saute-le et dis-le.
2. Montre les findings des deux revues (ceux de conformité marqués comme tels), un par ligne : fichier et ligne, le problème, ton degré de certitude. **Demande lesquels corriger** et attends la réponse.
   **En mode `auto`**, ne demande pas : corrige chaque constat pertinent et écarte les autres (faux positif, hors de l'issue, déjà traité), avec la raison, dans la section « Constats écartés » du corps de la PR. Un constat hors de l'issue mais réel devient une issue avec `/idea`. Un constat qui demande une décision de l'utilisateur (produit, design, comportement attendu) n'est ni corrigé ni écarté : tu t'arrêtes et tu poses la question.
3. Corrige ceux que l'utilisateur valide (en mode `auto`, ceux que tu as retenus), puis reprends **b** (vérifications) et **c** (commit et push) ; mets à jour le corps de la PR si besoin. En mode `auto`, cette mise à jour est obligatoire : la section « Constats écartés » y figure, avec « aucun » si rien n'a été écarté. Ne relance pas la revue sauf demande.
4. Rapporte l'issue de chaque finding (corrigé, inutile, laissé) comme le demande le skill `code-review`.

## f. Auto-fix

L'utilisateur l'autorise d'avance en tapant `/task-ship` (ou `/task-start <n°> auto`) : active la surveillance de la PR : sur le poste local, `set_monitor` avec `auto_fix` et `address_comments`, et l'URL de la PR ; en session cloud, `subscribe_pr_activity` avec le dépôt et le numéro de la PR. Si l'app demande encore son accord, c'est normal. Ensuite, un échec de CI ou un conflit se corrige sans redemander : corrige, vérifie (b), commite et pousse. **Après 3 échecs de suite sur la même vérification**, arrête-toi et fais le point avec l'utilisateur (cause supposée, ce qui a été essayé) au lieu de boucler.

## g. Fin

- Donne le lien de la PR et l'état des **vérifications obligatoires** de `protect-main` : Commits conventionnels, Titre de la PR, Outillage, Supports (documents et présentations), Secrets (gitleaks), plus celles des langages ajoutés. N'attends pas la CI en boucle : l'Auto-fix réveillera la session si besoin.
- **Ne merge jamais.** L'auteur merge en squash vers `main`, après relecture selon [docs/05-team.md](../../../docs/05-team.md).
- **En session cloud**, rappelle-lui qu'au « Squash and merge » il efface de la description les deux lignes que la plateforme impose : le pied `Generated by Claude Code` (ajouté au corps de la PR, il revient à chaque modification) et `Co-authored-by: Claude` (les commits y sont faits sous l'identité Claude). Le reste de la description se garde.
- Quand il annonce le merge : `git switch main && git pull --prune`, supprime la branche locale (en session cloud, la branche imposée reste : recale-la comme le dit l'étape 3 de `/task-start`), et propose l'issue suivante avec `/task-start` (assignée à l'utilisateur ou sans assigné, comme le choisit `/task-start`).
