#!/usr/bin/env bash
# PreToolUse hook (Bash, Write, Edit, MultiEdit, NotebookEdit): keeps secrets (the formats of
# tools/secrets/patterns.txt) out of files and commands. Writing .env is denied by
# permissions.deny in .claude/settings.json.
# Runs in Git Bash on Windows and in Linux: plain bash, grep and sed only, no jq.
set -u
# The script's own folder, whatever the separator: on Windows the path can hold backslashes.
here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
# shellcheck disable=SC1091 # lib.sh sits next to this script; shellcheck checks it on its own
. "$here/lib.sh" || {
  echo "Hook : lib.sh introuvable à côté de $0, garde des secrets inactif." >&2
  exit 1 # visible error, but not a block: a broken hook must not stop every command
}

input=$(cat)

# The text an Edit replaces (old_string) is left out, so that a secret already in a file can
# still be removed.
regex=$(secret_regex "$here/../../secrets/patterns.txt")
written=$(printf '%s' "$input" | sed -E 's/"old_string"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"//g')
if [ -n "$regex" ] && printf '%s' "$written" | grep -Eq -e "$regex"; then
  cat >&2 <<'MSG'
Bloqué : un secret (un des formats de tools/secrets/patterns.txt) apparaît dans ce que tu allais
écrire ou lancer. Les secrets ne vivent que dans .env (ignoré par git) : lis-les depuis une variable
d'environnement, ne les recopie jamais.
Pour retirer un secret déjà présent dans un fichier, utilise Edit (le texte remplacé n'est pas vérifié).
MSG
  exit 2
fi

exit 0
