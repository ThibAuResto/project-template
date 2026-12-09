#!/usr/bin/env bash
# Self-test of the project template (not copied into projects): renders it with every option on,
# then every option off, and runs the checks a new project would run. Used by template.yml and
# by hand: template/test/selftest.sh
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

bun test "$root/tools/template/"
bun "$root/tools/template/render.ts" check --template "$root"

# A clean export: what a project gets, without ignored files (node_modules, previews).
git -C "$root" ls-files -z --cached --others --exclude-standard | (cd "$root" && xargs -0 tar -cf -) | (mkdir -p "$work/tpl" && tar -xf - -C "$work/tpl")

for answers in all-on all-off; do
  p="$work/$answers"
  mkdir -p "$p"
  cp "$root/template/test/$answers.yml" "$p/.template-answers.yml"
  bun "$root/tools/template/render.ts" sync --template "$work/tpl" --project "$p" > "$p.log"
  if grep -v '^add \|^rendered ' "$p.log"; then echo "FAIL $answers: a new project must only get additions"; exit 1; fi
  if grep -rnE '\{\{[A-Z][A-Z0-9_]*\}\}' --exclude-dir=node_modules "$p" | grep -v "^$p/tools/template/"; then
    echo "FAIL $answers: placeholders left"; exit 1
  fi
  while IFS= read -r f; do
    [ -e "$p/$f" ] || { echo "FAIL $answers: CLAUDE.md imports $f, which is missing"; exit 1; }
  done < <(sed -n 's/^@\([^ ~][^ ]*\)$/\1/p' "$p/CLAUDE.md")  # imports: one path, no home ones
  if [ "$answers" = all-on ]; then
    for f in .claude/web.md .claude/privacy.md; do
      grep -Fqx "@$f" "$p/CLAUDE.md" || { echo "FAIL all-on: CLAUDE.md lost the import of $f"; exit 1; }
    done
  fi
  if [ -e "$p/.claude/rules/template-repo.md" ]; then echo "FAIL $answers: template-only instructions leaked"; exit 1; fi
  (
    cd "$p"
    git init -q -b main && git config user.email t@example.com && git config user.name t
    git config core.hooksPath .githooks
    (cd tools/commitlint && bun install --frozen-lockfile > /dev/null)
    bash .githooks/test.sh
    bash tools/claude/hooks/test.sh
    bash tools/ci/check-versions.sh > /dev/null || { echo "FAIL $answers: tool versions"; exit 1; }
    bash tools/ci/test.sh > /dev/null || { echo "FAIL $answers: check-versions tests"; exit 1; }
    [ -f .claude/rules/dockerfile.md ] || { echo "FAIL $answers: Dockerfile rules missing"; exit 1; }
    bun test tools/template/ > /dev/null 2>&1 || { echo "FAIL: render.ts tests in the rendered project"; exit 1; }
    git add -A && git commit -qm "chore: start from project template"
    if git commit -q --allow-empty -m "bad message" 2> /dev/null; then echo "FAIL $answers: commit-msg hook let a bad message through"; exit 1; fi
    if command -v actionlint > /dev/null; then actionlint; fi
  )
  echo "ok: $answers"
done
# Second sync with the same version: nothing to do.
bun "$root/tools/template/render.ts" sync --template "$work/tpl" --project "$work/all-on" --base "$work/tpl" | grep -v '^rendered ' && { echo "FAIL: second sync is not a no-op"; exit 1; }
echo "template self-test ok"
