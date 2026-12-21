#!/usr/bin/env bash
# PreToolUse hook (Write, Edit, MultiEdit, NotebookEdit): an acceptance test (a file under an
# `acceptance/` folder) is written before the code, then only the user changes it. Claude may
# create one, and edit it until it is committed; once it is in HEAD, Claude's file tools are refused.
# Same limit as the deny rules: a write through Bash (sed -i, >) is not seen here.
# Runs in Git Bash on Windows and in Linux: plain bash, grep and sed only, no jq.
set -u
here=${BASH_SOURCE[0]%[/\\]*}
[ "$here" != "${BASH_SOURCE[0]}" ] || here=.
# shellcheck disable=SC1091 # lib.sh, next to this script
. "$here/lib.sh" || exit 0

json=$(cat)
path=$(hook_string "$json" file_path)
[ -n "$path" ] || path=$(hook_string "$json" notebook_path)
path=${path//\\//}
[[ $path =~ (^|/)acceptance/ ]] || exit 0

root=${CLAUDE_PROJECT_DIR:-$PWD}
root=${root//\\//}
rel=${path#"$root"/}
# Committed = in HEAD. Where git cannot answer (Windows side, where git is never used), an
# existing file counts as committed.
if committed=$(git -C "$root" rev-parse -q --verify HEAD 2>/dev/null); then
  git -C "$root" cat-file -e "$committed:$rel" 2>/dev/null || exit 0
else
  [ -e "$path" ] || exit 0
fi
cat >&2 <<MSG
Bloqué : $rel est un test d'acceptation déjà commité. Il dit ce que l'utilisateur a validé : seul
l'utilisateur le modifie. Si le test est faux, ou si le « quoi » a changé, arrête-toi et demande
(method.md, « Buts »). Un nouveau test d'acceptation peut s'écrire dans un nouveau fichier.
MSG
exit 2
