#!/usr/bin/env bash
# PreToolUse hook (Write, Edit, MultiEdit, NotebookEdit): an acceptance test (a file under an
# `acceptance/` folder of the repository) is written before the code, then only the user changes it.
# Claude may create one, and edit it until it is committed; once it is in HEAD, Claude's file tools
# are refused.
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
[[ $path =~ /acceptance/ ]] || exit 0   # cheap pre-filter; the real test is on the repo path below

root=${CLAUDE_PROJECT_DIR:-$PWD}
dir=${path%/*}
# The path inside the repository, as git sees it (whatever folder the project was opened in,
# whatever the spelling of the absolute path). Where git cannot answer (Windows side, where git
# is never used), the path from the project folder, and an existing file counts as committed.
if top=$(git -c core.fsmonitor=false -C "$dir" rev-parse --show-toplevel 2>/dev/null) || top=$(git -c core.fsmonitor=false -C "$root" rev-parse --show-toplevel 2>/dev/null); then
  # core.fsmonitor=false: the repository of the path could name a program there, which git would run.
  # core.quotePath=false: git would quote an accented path, and HEAD:$rel would not exist.
  rel=$(cd "$dir" 2>/dev/null && git -c core.fsmonitor=false -c core.quotePath=false ls-files --full-name --error-unmatch --with-tree=HEAD -- "${path##*/}" 2>/dev/null) \
    || rel=$(cd "$top" && git -c core.fsmonitor=false -c core.quotePath=false ls-files --full-name --error-unmatch --with-tree=HEAD -- "$path" 2>/dev/null) || exit 0
  [[ $rel =~ (^|/)acceptance/ ]] || exit 0
  git -c core.fsmonitor=false -C "$top" cat-file -e "HEAD:$rel" 2>/dev/null || exit 0
else
  root=${root//\\//}
  rel=${path#"$root"/}
  [[ $rel =~ (^|/)acceptance/ ]] && [ -e "$path" ] || exit 0
fi
cat >&2 <<MSG
Bloqué : $rel est un test d'acceptation déjà commité. Il dit ce que l'utilisateur a validé : seul
l'utilisateur le modifie. Si le test est faux, ou si le « quoi » a changé, arrête-toi et demande
(method.md, « Buts »). Un nouveau test d'acceptation peut s'écrire dans un nouveau fichier.
MSG
exit 2
