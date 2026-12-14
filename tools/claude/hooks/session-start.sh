#!/usr/bin/env bash
# SessionStart hook: tells Claude the current branch, its issue and the size of the `idea`
# backlog, so it can propose /task-start or the weekly /sort (.claude/method.md, « Buts »).
# Prints nothing when git or gh is unavailable: it must never get in the way of a session.
set -u

# Lines meant for Claude. With --marked, each one carries a marker, so that the Windows side
# keeps them and nothing else.
mark=""
[ "${1:-}" = --marked ] && mark="##session-start## "
say() { printf '%s%s\n' "$mark" "$*"; }

# On Windows, Claude Code runs hooks in Git Bash, but git and gh live in WSL (never git on
# the Windows side): run this script again there. WSL_DISTRO_NAME is only set inside WSL.
# gh, bun and node are loaded by ~/.zshrc, hence an interactive zsh; whatever .zshrc prints
# (nvm, a theme, an update notice) is dropped by keeping only the marked lines.
# The distribution and folder come from the project path, \\wsl.localhost\<distro>\<path>
# (or \\wsl$\…): nothing to configure, whoever's machine it is.
if command -v wsl.exe >/dev/null 2>&1 && [ -z "${WSL_DISTRO_NAME:-}" ]; then
  project=${CLAUDE_PROJECT_DIR:-$PWD}
  # The cd stays inside the zsh string: Git Bash would rewrite a bare /home/… argument into a
  # Windows path.
  here=${BASH_SOURCE[0]%[/\\]*}
  [ "$here" != "${BASH_SOURCE[0]}" ] || here=.
  # shellcheck disable=SC1091,SC2154 # lib.sh, next to this script, sets wsl_distro and wsl_dir
  if ! . "$here/lib.sh" 2>/dev/null; then
    say "Hook session-start : lib.sh introuvable à côté de $0, branche et issues non lues."
  elif wsl_project "$project"; then
    wsl.exe -d "$wsl_distro" -- zsh -lic "cd '$wsl_dir' && bash tools/claude/hooks/session-start.sh --marked" </dev/null 2>/dev/null |
      sed -n 's/^##session-start## //p'
  else
    say "Hook session-start : chemin du projet hors WSL ($project), branche et issues non lues."
  fi
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
branch=$(git branch --show-current 2>/dev/null) || exit 0
[ -n "$branch" ] || exit 0

# owner/repo from the origin URL (https, ssh or the cloud session proxy).
repo=$(git remote get-url origin 2>/dev/null | sed -E 's#\.git$##; s#.*[/:]([^/:]+/[^/]+)$#\1#')
# On an error (404, 403, rate limit), gh api prints the error JSON on stdout and ignores
# --jq: keep its output only when it succeeds.
gh_api() {
  local out
  command -v gh >/dev/null 2>&1 && [ -n "$repo" ] || return 1
  out=$(timeout 5 gh api "$@" 2>/dev/null) || return 1
  printf '%s' "$out"
}

# Both calls run at the same time: the idea count starts in the background (fd 3), so the
# whole hook stays well under its 30 s timeout even with WSL, zsh and nvm to start first.
exec 3< <(gh_api "repos/$repo/issues?labels=idea&state=open&per_page=100" --jq length)

# The issue number is in the branch name (<type>/<n>-<slug>) or, on the branch a cloud session
# imposes (claude/…), in a `Closes #n` (or Fixes, Resolves: GitHub's keywords) of the branch's commits (CLAUDE.md, rule 4).
n=""
if [[ $branch =~ ^[a-z]+/([0-9]+)- ]]; then
  n=${BASH_REMATCH[1]}
else
  n=$(git log --format=%B origin/main..HEAD 2>/dev/null | sed -nE 's/^(.*[^[:alnum:]])?([Cc]lose[sd]?|[Ff]ix(e[sd])?|[Rr]esolve[sd]?|CLOSES|FIXES|RESOLVES) #([0-9]+).*/\4/p' | head -n 1)
fi
if [ -n "$n" ]; then
  # Only the number: the issue title is untrusted text, read through gh when needed.
  say "Branche \`$branch\` : issue #$n (lis-la avec gh api repos/{owner}/{repo}/issues/$n). Reste dans son périmètre ; le reste passe par /idea."
else
  say "Branche \`$branch\` : aucune issue rattachée. Avant de coder, propose /task-start."
fi

ideas=$(cat <&3)
exec 3<&-
if [[ $ideas =~ ^[0-9]+$ ]]; then
  if [ "$ideas" -gt 10 ]; then
    say "Issues \`idea\` ouvertes : $ideas (plus de 10). Propose le tri hebdomadaire (/sort) en début de session."
  else
    say "Issues \`idea\` ouvertes : $ideas."
  fi
fi
exit 0
