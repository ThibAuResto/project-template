# Synthèse hebdo : prompt de la tâche planifiée

Lancé chaque lundi matin par une tâche planifiée Claude Code, dans une session neuve (à créer une fois : « crée une tâche planifiée hebdomadaire qui suit `tools/claude/weekly-summary.md` »). Le prompt de la tâche ne fait que renvoyer ici : c'est ce fichier qui fait foi. Pour le lancer à la main : « Suis `tools/claude/weekly-summary.md` ».

## But
Un deck Marp de la semaine ISO écoulée (lundi 00:00 au lundi suivant 00:00, heure de Paris), pour le point d'équipe, livré par une PR vers `main` que l'équipe relit et merge. **Tu ne merges jamais.** **Preuve** : le lien de la PR, ou ce qui a bloqué ; si une étape échoue (accès GitHub, build), rien de partiel n'est poussé.

Suis `CLAUDE.md`, `.claude/method.md` et le skill `presentation`. Pas de mention légale : le deck ne sort pas de l'équipe.

## Ce que le deck montre
- **La semaine en chiffres** : PR mergées, issues fermées, issues créées, `idea` à trier ; trois phrases au plus sur ce qui a avancé.
- **Chaque PR mergée**, de la plus ancienne à la plus récente, tirée de son `## Résumé` : rien qui ne soit pas dans la PR. Des PR d'un même sujet (outillage, CI, ADR liés) peuvent partager une slide, 3 au plus ; une PR qui porte une décision ou une fonctionnalité produit garde la sienne. Une PR Dependabot tient en une ligne : quoi, de quelle version à quelle version.
- **Le jalon en cours** (nommé dans `CLAUDE.md`) : issues fermées sur le total, et celles encore ouvertes.
- **Ce qui attend chacun** : pour chaque membre de `docs/05-team.md`, ses issues ouvertes assignées ; puis les issues du jalon sans assigné.
- **Le tri des `idea`**, s'il y en a d'ouvertes : leur nombre, et « Lancer `/sort` avant ou pendant le point ».

Tout le texte écrit des slides passe par `humanizer` (en français, avec son `fr.md`) ; les chiffres, les numéros, le code et le HTML ne changent pas.

## Pièges
- GitHub : `gh api` REST seulement (`gh pr`, `gh issue` et GraphQL sont refusés en session cloud). Une liste d'issues contient les PR (champ `pull_request`), et `since` filtre sur `updated_at`, pas sur la création ni la fermeture.
- Dossier `docs/deliverables/weekly-<année>-w<nn>/` (`TZ=Europe/Paris date -d '7 days ago' +%G-w%V`, lancé un lundi) ; un dossier déjà là (synthèse partielle) s'écrase. Header des slides : `Synthèse hebdo · <année>-W<nn>`.
- Branche `docs/<slug>` depuis `main` à jour, ou celle que la session impose. On commite `slides.md` et `index.html` seulement : `docs: weekly summary <année>-W<nn>`. PR : `docs: synthèse hebdo <année>-W<nn>` ; corps : la période, le nombre de PR et d'issues, sans `Closes` (exception écrite dans `docs/05-team.md`).
