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

# Front matter of skills, agents and rules: strict YAML, 50-300 characters for a home-made skill description.
bun "$root/template/test/check-headers.ts" "$root"
mkdir -p "$work/hdr/.claude/skills/bad" "$work/hdr/.claude/skills/short" "$work/hdr/.claude/agents" "$work/hdr/.claude/rules"
echo '{"skills": {}}' > "$work/hdr/skills-lock.json"
printf -- '---\nname: bad\ndescription: Does a thing: badly\n---\n' > "$work/hdr/.claude/skills/bad/SKILL.md"
printf -- '---\nname: short\ndescription: "Too short."\n---\n' > "$work/hdr/.claude/skills/short/SKILL.md"
printf -- '---\nname: a\ndescription: Does a thing: badly\n---\n' > "$work/hdr/.claude/agents/a.md"
printf -- '---\npaths: [\n---\n' > "$work/hdr/.claude/rules/r.md"
if bun "$root/template/test/check-headers.ts" "$work/hdr" 2> "$work/hdr.err"; then echo "FAIL check-headers: invalid headers must fail"; exit 1; fi
for f in skills/bad/SKILL.md skills/short/SKILL.md agents/a.md rules/r.md; do
  grep -q "$f" "$work/hdr.err" || { echo "FAIL check-headers: $f not reported"; exit 1; }
done

# The lock variants are the root lock minus the conditional skills (emil-design-eng: web, gdpr-data-handling: data).
for v in "web:gdpr-data-handling" "data:emil-design-eng" "base:gdpr-data-handling,emil-design-eng"; do
  jq -S --arg d "${v#*:}" 'del(.skills[($d | split(",")[])])' "$root/skills-lock.json" > "$work/lock.expected"
  jq -S . "$root/template/variants/skills-lock.${v%%:*}.json" | diff -q - "$work/lock.expected" > /dev/null \
    || { echo "FAIL skills-lock.${v%%:*}.json: differs from skills-lock.json minus ${v#*:}"; exit 1; }
done

# require-check.sh against a fake gh: protect-main.json as the live ruleset, next to decoys.
mkdir -p "$work/bin" && jq '. + {id: 7, source: "o/r"}' "$root/tools/template/protect-main.json" > "$work/ruleset.json"
echo '[{"id": 9, "name": "protect-main", "source_type": "Organization"}, {"id": 8, "name": "other", "source_type": "Repository"}]' > "$work/decoys.json"
jq '. + [{id: 7, name: "protect-main", source_type: "Repository"}]' "$work/decoys.json" > "$work/list.json"
cat > "$work/bin/gh" <<'GH'
#!/usr/bin/env bash
case "$1 $2 $3" in
  "api repos/o/r/rulesets?includes_parents=false&per_page=100 --jq") jq -r "$4" "$LIST" ;;
  "api repos/o/r/rulesets/7 ") cat "$RULESET" ;;
  "api -X PUT") [ -z "${REFUSE:-}" ] || { echo "HTTP 403" >&2; exit 1; }; cat > "$RULESET" ;;
  *) echo "fake gh: unexpected $*" >&2; exit 2 ;;
esac
GH
chmod +x "$work/bin/gh"
rc() { PATH="$work/bin:$PATH" RULESET="$work/ruleset.json" LIST="${LIST:-$work/list.json}" "$root/tools/template/require-check.sh" o/r "Go (go)"; }
if LIST="$work/decoys.json" rc 2> "$work/rc.err"; then echo "FAIL require-check: no protect-main must exit 1"; exit 1; fi
grep -q 'Import' "$work/rc.err" || { echo "FAIL require-check: no import step when protect-main is missing"; exit 1; }
if REFUSE=1 rc 2> "$work/rc.err"; then echo "FAIL require-check: a refusal must exit 1"; exit 1; fi
grep -q 'Add checks : « Go (go) »' "$work/rc.err" || { echo "FAIL require-check: no manual step on refusal"; exit 1; }
rc > /dev/null || { echo "FAIL require-check: first run failed"; exit 1; }
grep -q '^déjà là' <<< "$(rc)" || { echo "FAIL require-check: not idempotent"; exit 1; }
if [ "$(jq '[.rules[].parameters.required_status_checks[]? | select(.context == "Go (go)")] | length' "$work/ruleset.json")" != 1 ] \
  || jq -e 'has("id") or has("bypass_actors")' "$work/ruleset.json" > /dev/null; then
  echo "FAIL require-check: wrong ruleset sent"; exit 1
fi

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
    for t in bun uv shellcheck actionlint trivy; do
      grep -qxE '[0-9]+(\.[0-9]+)+' <<<"$(tools/ci/pinned-version.sh "$t")" || { echo "FAIL $answers: $t version not read from the Dockerfile"; exit 1; }
    done
    [ -f .claude/rules/dockerfile.md ] || { echo "FAIL $answers: Dockerfile rules missing"; exit 1; }
    bun test tools/template/ > /dev/null 2>&1 || { echo "FAIL: render.ts tests in the rendered project"; exit 1; }
    git add -A && git commit -qm "chore: start from project template"
    if git commit -q --allow-empty -m "bad message" 2> /dev/null; then echo "FAIL $answers: commit-msg hook let a bad message through"; exit 1; fi
    if command -v actionlint > /dev/null; then actionlint; fi
  )
  echo "ok: $answers"
done
# setup-repo.sh against a fake gh: code owners' review required with .github/CODEOWNERS (HAS_TEAM) only.
mkdir -p "$work/sr" && jq '. + {id: 7, source: "o/r"}' "$root/tools/template/protect-main.json" > "$work/sr/live.json"
cat > "$work/sr/gh" <<'GH'
#!/usr/bin/env bash
prev=
for a in "$@"; do [ "$prev" = --input ] && cat "$a" > "$OUT"; prev=$a; done
case "$2" in
  repos/o/r/rulesets) [ -z "${EXISTING:-}" ] || echo protect-main ;;
  "repos/o/r/rulesets?"*) echo 7 ;;
  repos/o/r/rulesets/7) cat "$LIVE" ;;
esac
GH
chmod +x "$work/sr/gh"
sr() { # sr <project> [EXISTING=1] : the ruleset sent, in $work/sr/out.json
  rm -f "$work/sr/out.json"
  (cd "$work/$1" && PATH="$work/sr:$PATH" OUT="$work/sr/out.json" LIVE="$work/sr/live.json" EXISTING="${2:-}" \
    tools/template/setup-repo.sh o/r M > "$work/sr/log" 2>&1) || { cat "$work/sr/log"; echo "FAIL setup-repo: $1 failed"; exit 1; }
}
owners() { jq -r '.rules[] | select(.type == "pull_request") | .parameters.require_code_owner_review' "$work/sr/out.json"; }
if [ ! -f "$work/all-on/.github/CODEOWNERS" ] || [ -e "$work/all-off/.github/CODEOWNERS" ]; then echo "FAIL: CODEOWNERS only with HAS_TEAM"; exit 1; fi
grep -qE '^/\.github/ +@alice @bob$' "$work/all-on/.github/CODEOWNERS" || { echo "FAIL: CODEOWNERS without REVIEWERS"; exit 1; }
sr all-on; [ "$(owners)" = true ] || { echo "FAIL setup-repo: new ruleset without code owners' review"; exit 1; }
sr all-off; [ "$(owners)" = false ] || { echo "FAIL setup-repo: code owners' review without CODEOWNERS"; exit 1; }
sr all-on 1
if [ "$(owners)" != true ] || jq -e 'has("id")' "$work/sr/out.json" > /dev/null; then echo "FAIL setup-repo: existing ruleset not updated"; exit 1; fi
cp "$work/sr/out.json" "$work/sr/live.json"; sr all-on 1
if [ -e "$work/sr/out.json" ] || ! grep -q '^déjà là : relecture' "$work/sr/log"; then echo "FAIL setup-repo: code owners' review not idempotent"; exit 1; fi
sr all-off 1; [ ! -e "$work/sr/out.json" ] || { echo "FAIL setup-repo: ruleset changed without CODEOWNERS"; exit 1; }

# Second sync with the same version: nothing to do.
bun "$root/tools/template/render.ts" sync --template "$work/tpl" --project "$work/all-on" --base "$work/tpl" | grep -v '^rendered ' && { echo "FAIL: second sync is not a no-op"; exit 1; }
echo "template self-test ok"
