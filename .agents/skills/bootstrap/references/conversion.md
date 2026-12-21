# Conversion
**Ne rien débrancher** : le projet garde ses fichiers, sa CI, ses règles ; le modèle s'ajoute à côté. Une issue et une branche, comme toute tâche (`/task-start`).
- Questions pré-remplies depuis le dépôt (README, `AGENTS.md` ou `CLAUDE.md`, `docs/`, GitHub).
- **À blanc d'abord** (`--dry-run --verbose`) : montre `add`, `keep` (seeds déjà là) et `conflict`, et attends le feu vert.
- **Doublons** : un `add` qui fait double emploi avec un fichier du projet (même rôle sous un autre nom, ADR du modèle déjà couvert ou au numéro déjà pris) va dans `exclude:`, avec l'accord de l'utilisateur ; sinon il reviendrait à chaque mise à jour. Relance à blanc après les exclusions, puis sans `--dry-run` : le script donne le dossier rendu (`rendered <dir>`).
- **Chaque conflit** : diff avec le fichier du dossier rendu, puis garder le projet, prendre le modèle ou fusionner (le cas normal : ajouter ce que le modèle apporte sans retirer ce qui est propre au projet). L'utilisateur décide. Sur `.claude/method.md`, `web.md` et `privacy.md`, qu'une règle `deny` interdit à Claude d'éditer dans un projet, l'utilisateur applique aussi la résolution : prendre le modèle est le cas normal, ce qui est propre au projet passant dans `AGENTS.md`. Ne contourne pas la règle par Bash (`cp`, `sed -i`).
- **Ce que le script ne fait pas**, à faire ou à laisser à l'utilisateur, dit explicitement :
  - les instructions du projet passent dans `AGENTS.md`, comme en mise à jour (`update.md`, « Instructions dans `AGENTS.md` ») ; elles n'importent pas la méthode : propose la section « Méthode » du modèle (`@.claude/method.md`, et `@.claude/web.md` / `@.claude/privacy.md` selon les options) et le retrait de ce qu'elle remplace, en gardant ce qui est propre au projet ;
  - un skill du projet resté dans `.claude/skills/<nom>/` va dans `.agents/skills/<nom>/`, avec un lien `.claude/skills/<nom>` vers `../../.agents/skills/<nom>` (`tools/claude/hooks/test.sh` le demande), pour que Codex le trouve aussi ;
  - les formats de clé propres au projet dans `tools/secrets/patterns.txt` et `.gitleaks.toml` ; des hooks ou une CI gardés en conflit qui ne lisent pas ce fichier le rendent inutile : fusionne ou dis-le ;
  - les langages déjà là gardent leur CI ; leurs vérifications locales vont dans `tools/ci/checks.d/` (skill `add-language`) ;
  - les vérifications obligatoires du ruleset dont le nom a changé, à ajouter ou retirer dans GitHub ;
  - au merge, `.github/dependabot.yml` arrive sur `main` : les PR Dependabot restent ouvertes jusqu'à ce que ces vérifications soient à jour.
