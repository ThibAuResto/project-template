# Synthèse hebdo : prompt de la tâche planifiée

Lancé chaque lundi matin par une tâche planifiée Claude Code, dans une session neuve (à créer une fois : « crée une tâche planifiée hebdomadaire qui suit `tools/claude/weekly-summary.md` »). Le prompt de la tâche ne fait que renvoyer ici : c'est ce fichier qui fait foi. Pour le lancer à la main : « Suis `tools/claude/weekly-summary.md` ».

## But

Un deck Marp de la semaine écoulée, pour le point d'équipe : ce qui a été fait (une slide par PR ou par sujet), où en est le jalon, ce qui attend chacun. Livré par une PR vers `main`, que l'équipe relit et merge. Tu ne merges jamais.

## Étapes

Suis `CLAUDE.md` et `.claude/method.md` (langue, corps de PR dans `.git/gh-body.md`) et le skill `presentation`. GitHub : `gh api` REST seulement, avec `per_page=100` et `--paginate` sur chaque liste ; `gh pr`, `gh issue` et GraphQL échouent en session cloud (403).

1. **Semaine** : la semaine ISO précédente, du lundi 00:00 au lundi suivant 00:00, heure de Paris. Slug `weekly-<année>-w<semaine sur 2 chiffres>` (ex. `weekly-2026-w49`), avec `TZ=Europe/Paris date -d '7 days ago' +%G-w%V` (lancé un lundi). Si le dossier existe déjà (synthèse partielle faite en cours de semaine), écrase-le.
2. **Données** (`gh api repos/{{GITHUB_OWNER}}/{{GITHUB_REPO}}/…`, REST seulement) :
   - PR fusionnées dans la semaine (`pulls?state=closed&base=main&per_page=100&sort=updated&direction=desc`, filtrées sur `merged_at`) : numéro, titre, auteur, date, et le **Résumé** de leur corps (le premier paragraphe ou la section « Résumé » écrite par `/task-ship`) ;
   - issues créées et fermées dans la semaine : `issues?state=all&since=<lundi>&per_page=100` avec `--paginate`, sans les PR (`pull_request` présent), puis filtre `created_at` ou `closed_at` dans la semaine (`since` filtre sur `updated_at`) ;
   - jalon en cours : son nom est dans `CLAUDE.md` (« Le quoi faire maintenant ») ; trouve son numéro avec `milestones?state=open`, prends `open_issues` et `closed_issues` pour le total, puis liste ses issues ouvertes avec `issues?milestone=<numéro>&state=open&per_page=100` ;
   - par membre de `docs/05-team.md` : ses issues ouvertes assignées, et le nombre d'issues ouvertes du jalon sans assigné ;
   - issues `idea` ouvertes : leur nombre.
3. **Deck** : `mkdir -p docs/deliverables/<slug> && cp packages/design/kits/slides/template.md docs/deliverables/<slug>/slides.md`, puis remplace tout le contenu d'exemple. Header : `Synthèse hebdo · <année>-W<semaine>`. Slides, dans cet ordre :
   1. **Couverture** : `Synthèse hebdo · <année>-W<semaine>`, titre qui dit la semaine en une idée, dates du lundi au dimanche.
   2. **Résumé de la semaine** : chiffres clés (`kpis` : PR fusionnées, issues fermées, issues créées dans la semaine, `idea` à trier), puis trois phrases au plus sur ce qui a avancé.
   3. **Une slide par PR fusionnée**, de la plus ancienne à la plus récente : titre = le titre de la PR sans son préfixe de type ; ligne `<span class="label">` avec `#n · type · auteur · date` ; 2 à 4 puces tirées du Résumé de la PR, en phrases courtes. Une PR Dependabot : une seule puce (quoi, de quelle version à quelle version). N'invente rien qui ne soit pas dans la PR.
      **Regroupe** sur une même slide les PR d'un même sujet (ex. outillage Claude, CI, ADR liés), 3 au plus : titre qui dit le sujet, label avec tous les numéros (`#n, #m · type`), une ou deux puces par PR, chacune commençant par son numéro. Une PR qui porte une décision ou une fonctionnalité produit garde sa slide.
   4. **Jalon** : nom, issues fermées / total, issues encore ouvertes (numéro et titre, 6 au plus, puis « et n autres »).
   5. **Ce qui attend chacun** : une colonne par membre (`cols-3`), ses issues ouvertes assignées ; puis les issues du jalon sans assigné.
   6. **Tri des `idea`** : seulement s'il y en a d'ouvertes. Leur nombre et le rappel : « Lancer `/sort` avant ou pendant le point ».
   Pas de mention légale : le deck ne sort pas de l'équipe.
   **Passe tout le texte écrit des slides par le skill `humanizer`** (mode fichier sur `slides.md`) : titres, phrases du résumé, puces. Il ne change ni la valeur des chiffres (seulement leur typographie, comme `49 %`), ni les numéros, ni au code, ni au HTML. Texte en français : le skill lit aussi son `fr.md` (grammaire et typographie françaises).
4. **Générer et regarder** : `packages/design/kits/slides/build-slides.sh docs/deliverables/<slug>/slides.md --png`, puis lis `preview.png`. Rien ne déborde : si une slide de PR déborde, raccourcis ses puces.
5. **Livrer** :
   - branche `docs/<slug>` depuis `main` à jour (si la session impose un nom de branche, prends-le) ;
   - commite `slides.md` et `index.html` seulement, message en anglais : `docs: weekly summary <année>-W<semaine>` ;
   - pousse, puis ouvre la PR vers `main` : `gh api repos/{{GITHUB_OWNER}}/{{GITHUB_REPO}}/pulls -f title='docs: synthèse hebdo <année>-W<semaine>' -f head=<branche> -f base=main -F body=@.git/gh-body.md` (titre en français, comme les autres PR de `main`). Corps : période couverte, nombre de PR et d'issues (pas de `Closes` : exception écrite dans `docs/05-team.md`), puis la ligne « Generated with Claude Code ».
   - Si une étape échoue (accès GitHub, build), ne pousse rien de partiel : dis ce qui bloque dans la réponse finale.
