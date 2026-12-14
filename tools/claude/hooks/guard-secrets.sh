#!/usr/bin/env bash
# PreToolUse hook (Bash, Write, Edit, MultiEdit, NotebookEdit): keeps secrets (the formats of
# tools/secrets/patterns.txt) out of files and commands.
# Runs in Git Bash on Windows and in Linux: plain bash, grep and sed only, no jq.
set -u
here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
patterns=$here/../../secrets/patterns.txt
[ -f "$patterns" ] || exit 0

# The text an Edit replaces (old_string) is left out, so that a secret already in a file can
# still be removed.
if sed -E 's/"old_string"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"//g' |
  grep -Eq -f <(grep -Ev '^[[:space:]]*(#|$)' "$patterns" | tr -d '\r'); then
  cat >&2 <<'MSG'
Bloqué : un secret (un des formats de tools/secrets/patterns.txt) apparaît dans ce que tu allais
écrire ou lancer. Les secrets ne vivent que dans .env (ignoré par git) : lis-les depuis une variable
d'environnement, ne les recopie jamais.
Pour retirer un secret déjà présent dans un fichier, utilise Edit (le texte remplacé n'est pas vérifié).
MSG
  exit 2
fi
exit 0
