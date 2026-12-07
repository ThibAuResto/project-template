#!/usr/bin/env bash
# PreToolUse hook (Bash, Write, Edit, MultiEdit, NotebookEdit): keeps secrets (the formats of
# tools/secrets/patterns.txt) out of files and commands, and keeps Claude from writing .env
# (CLAUDE.md, « Secrets »).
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

env_msg() {
  cat >&2 <<'MSG'
Bloqué : Claude ne modifie pas .env (secrets, ignoré par git). Demande à l'utilisateur de le faire,
ou modifie .env.example (sans valeur réelle).
MSG
  exit 2
}

# Write, Edit, NotebookEdit: .env and .env.* (but not .env.example), separator / or an escaped \.
path=$(hook_path "$input")
if printf '%s\n' "$path" | grep -Eq '(^|[/\\])\.env(\.[^/\\]*)?$' \
  && ! printf '%s\n' "$path" | grep -Eq '(^|[/\\])\.env\.example$'; then
  env_msg
fi

# Bash: a write to .env (redirection, tee, truncate, sed -i, mv, cp/install/ln onto it, dd of=).
# Only the code counts: a commit message or a heredoc that mentions .env is not a write.
command=$(hook_command "$input")
code=$(printf '%s\n' "$command" | code_only)
if [ -n "$command" ] && bash_writes_to "${code//.env.example/ENV_EXAMPLE}" '\.env(\.[A-Za-z0-9_-]+)?'; then
  env_msg
fi
exit 0
