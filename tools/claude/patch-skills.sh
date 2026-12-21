#!/usr/bin/env bash
# Local touch-ups of the third-party skills installed by the `skills` CLI (see .claude/skills/SOURCES.md).
# Run after every `skills add`, `install` or `update`; safe to run again. Usage: patch-skills.sh [project root]
set -euo pipefail
root=${1:-$(cd "$(dirname "$0")/../.." && pwd)}
skills="$root/.agents/skills"
patches="$root/tools/claude/skill-patches"
[ -d "$skills" ] || exit 0

# `agents/` is OpenAI-specific: no third-party skill keeps it. Ours use it to stay user-only under Codex.
for s in $(jq -r '.skills | keys[]' "$root/skills-lock.json"); do rm -rf "${skills:?}/$s/agents"; done

# humanizer: the CLI copies the whole repository; keep the skill, its licence and the French addition.
h="$skills/humanizer"
if [ -f "$h/SKILL.md" ]; then
  find "$h" -mindepth 1 -maxdepth 1 ! -name SKILL.md ! -name LICENSE ! -name fr.md -exec rm -rf {} +
  cp "$patches/humanizer-fr.md" "$h/fr.md"
  if ! grep -q 'fr\.md' "$h/SKILL.md"; then
    awk '{ print } /^## How to work$/ { getline; print; print "**French text (local addition, project template):** also read `fr.md` in this folder. Its grammar and typography rules override §8, §10, §11, §20 and §21.\n" }' \
      "$h/SKILL.md" > "$h/SKILL.md.new"
    mv "$h/SKILL.md.new" "$h/SKILL.md"
  fi
fi

# Licences: MIT and Apache-2.0 ask to keep the notice with the copy, and the CLI copies only the skill folder.
# Each source's LICENSE (read from its repository at the pinned commit) lives in skill-patches/licenses/.
add_license() { # <licence file> <skill>...
  local s
  for s in "${@:2}"; do
    if [ -d "$skills/$s" ]; then cp "$patches/licenses/$1" "$skills/$s/LICENSE"; fi
  done
}
add_license mattpocock-skills.LICENSE grilling tdd domain-modeling diagnosing-bugs
add_license emilkowalski-skills.LICENSE emil-design-eng
add_license wshobson-agents.LICENSE gdpr-data-handling
