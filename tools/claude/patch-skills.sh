#!/usr/bin/env bash
# Local touch-ups of the third-party skills installed by the `skills` CLI (see .claude/skills/SOURCES.md).
# Run after every `skills add`, `install` or `update`; safe to run again. Usage: patch-skills.sh [project root]
set -euo pipefail
root=${1:-$(cd "$(dirname "$0")/../.." && pwd)}
skills="$root/.agents/skills"
patches="$root/tools/claude/skill-patches"
[ -d "$skills" ] || exit 0

# `agents/` is OpenAI-specific: no skill keeps it.
for d in "$skills"/*/agents; do
  [ -d "$d" ] && rm -rf "$d"
done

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
