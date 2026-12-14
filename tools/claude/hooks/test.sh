#!/usr/bin/env bash
# shellcheck disable=SC2016 # sample commands hold a literal $(…) or $VAR on purpose
# Tests for the Claude Code hooks: feeds hook JSON to each script and checks its exit code
# (2 = blocked, 0 = allowed). Run: bash tools/claude/hooks/test.sh (local-checks.sh and the
# « Supports » CI job run it too).
set -u
dir=$(dirname "$0")
fails=0
# Built at runtime so this file holds no key-shaped string (gitleaks, guard-secrets).
key="AKIA""IOSFODNN7EXAMPLE"
pem="-----BEGIN ""RSA PRIVATE KEY-----"

check() { # check <script> <expected exit> <label> <json>
  local got
  printf '%s' "$4" | bash "$dir/$1" 2>/dev/null
  got=$?
  if [ "$got" -ne "$2" ]; then
    echo "FAIL $1: $3 (exit $got, expected $2)"
    fails=$((fails + 1))
  fi
}
# bash_json <command>: already JSON-escaped (\" for a quote, \n for a newline).
bash_json() { printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$1"; }

# --- guard-secrets.sh: blocked ------------------------------------------------------
check guard-secrets.sh 2 "key in a Write" "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"/p/a.py\",\"content\":\"KEY='$key'\"}}"
check guard-secrets.sh 2 "key in an Edit new_string" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"/p/a.py\",\"old_string\":\"x\",\"new_string\":\"$key\"}}"
check guard-secrets.sh 2 "private key in a Write" "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"/p/id_rsa\",\"content\":\"$pem\"}}"
check guard-secrets.sh 2 "key in a command" "$(bash_json "curl -H 'X-Api-Key: $key' https://api.example.com")"
# --- guard-secrets.sh: allowed ------------------------------------------------------
check guard-secrets.sh 0 "Edit removing a key (old_string)" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"/p/a.py\",\"old_string\":\"KEY='$key'\",\"new_string\":\"KEY=os.environ[\\\"API_KEY\\\"]\"}}"
check guard-secrets.sh 0 "AKIA mention without a key" '{"tool_name":"Write","tool_input":{"file_path":"/p/doc.md","content":"keys start with AKIA…"}}'
check guard-secrets.sh 0 "command reading the key from the env" "$(bash_json 'curl -H \"X-Api-Key: $API_KEY\" https://api.example.com')"

# Only in a project with a web front (template option HAS_WEB_FRONT).
if [ -f "$dir/allow-web-guidance.sh" ]; then
# --- allow-web-guidance.sh: approves (prints an "allow" decision) or stays silent ---------
# A fake wsl.exe whose whoami answers $WSL_USER (me by default).
wslme=$(mktemp -d)
printf '#!/usr/bin/env bash\necho "${WSL_USER-me}"\n' >"$wslme/wsl.exe"
chmod +x "$wslme/wsl.exe"
approves() { # approves <yes|no> <label> <command, JSON-escaped>
  local out got=no json
  json=$(bash_json "$3")
  # cwd, when set: the hook JSON's working directory (JSON-escaped)
  [ -z "${cwd-}" ] || json='{"cwd":"'$cwd'",'${json#\{}
  out=$(printf '%s' "$json" | PATH="$wslme:$PATH" CLAUDE_PROJECT_DIR=${proj-'\\wsl.localhost\ubuntu-22.04\home\me\projects\my-app'} bash "$dir/allow-web-guidance.sh" 2>/dev/null)
  case $out in *'"permissionDecision":"allow"'*) got=yes ;; esac
  if [ "$got" != "$1" ]; then
    echo "FAIL allow-web-guidance.sh: $2 (approved: $got, expected $1)"
    fails=$((fails + 1))
  fi
}
w="wsl.exe -d ubuntu-22.04 -- zsh -lic 'cd ~/projects/my-app && bunx modern-web-guidance@1.0.2"
approves yes "search via WSL" "$w search \\\"light dismiss dialog\\\"'"
approves yes "search with --skill-version" "$w search \\\"responsive data table\\\" --skill-version 2026_11_16-268fb9ea'"
approves yes "retrieve several ids" "$w retrieve \\\"dialog,accessibility\\\"'"
approves yes "list" "$w list'"
approves yes "legacy-scan --json" "$w legacy-scan apps/web/src --json'"
proj=/home/me/app cwd=/home/me/app approves yes "search, direct, from the project folder" 'bunx modern-web-guidance@1.0.2 search \"date picker input\"'
proj=/home/me/app cwd=/home/me/other approves no "direct, from another folder" 'bunx modern-web-guidance@1.0.2 list'
proj=/home/me/app approves no "direct, no cwd in the JSON" 'bunx modern-web-guidance@1.0.2 list'
proj='\\wsl.localhost\Ubuntu\home\me\app' cwd='\\\\wsl.localhost\\Ubuntu\\home\\me\\app' approves yes "direct, Windows path with backslashes" 'bunx modern-web-guidance@1.0.2 list'
approves no "@latest, WSL" "${w/@1.0.2/@latest} list'"
proj=/home/me/app cwd=/home/me/app approves no "@latest, direct" 'bunx modern-web-guidance@latest list'
approves no "other version" "${w/@1.0.2/@1.0.3} list'"
approves no "regex dot is literal in the version" "${w/@1.0.2/@1x0x2} list'"
approves no "chained command" "$w search \\\"x\\\" && rm -rf ~'"
approves no "command substitution in the query" "$w search \\\"\$(rm -rf ~)\\\"'"
approves no "semicolon in the query" "$w search \\\"x; rm -rf ~\\\"'"
approves no "backtick in the query" "$w search \\\"\`id\`\\\"'"
approves no "quote break-out" "$w search \\\"x\\\"' ; rm -rf ~ ; echo '"
approves no "second line" "$w list'\nrm -rf ~"
approves no "other subcommand" "$w install'"
approves no "legacy-scan /" "$w legacy-scan / --json'"
approves no "legacy-scan with .." "$w legacy-scan apps/../../.. --json'"
approves no "legacy-scan outside apps/ and packages/" "$w legacy-scan docs'"
approves no "other package" "wsl.exe -d ubuntu-22.04 -- zsh -lic 'cd ~/projects/my-app && bunx evil@latest list'"
approves yes "full folder path" "wsl.exe -d ubuntu-22.04 -- zsh -lic 'cd /home/me/projects/my-app && bunx modern-web-guidance@1.0.2 list'"
approves no "other folder" "wsl.exe -d ubuntu-22.04 -- zsh -lic 'cd ~/evil && bunx modern-web-guidance@1.0.2 list'"
approves no "other distribution" "wsl.exe -d Debian -- zsh -lic 'cd ~/projects/my-app && bunx modern-web-guidance@1.0.2 list'"
approves no "regex dot is literal" "wsl.exe -d ubuntu-22x04 -- zsh -lic 'cd ~/projects/my-app && bunx modern-web-guidance@1.0.2 list'"
proj='//wsl$/Debian/home/ana/code/cc'
WSL_USER=ana approves yes "other machine: its own distribution and folder" "wsl.exe -d Debian -- zsh -lic 'cd ~/code/cc && bunx modern-web-guidance@1.0.2 list'"
approves no "other machine: a teammate's folder" "$w list'"
proj=''
approves no "no project path: no WSL form" "$w list'"
approves no "no project path: no direct form either" 'bunx modern-web-guidance@1.0.2 list'
proj='\\wsl.localhost\Ubuntu-22.04\home\me\projects\my-app'
approves yes "distribution in another case" "$w list'"
proj='\\wsl.localhost\Debian\home\ana\cc'
approves no "~ of another login user" "wsl.exe -d Debian -- zsh -lic 'cd ~/cc && bunx modern-web-guidance@1.0.2 list'"
WSL_USER=ana approves yes "~ of the login user" "wsl.exe -d Debian -- zsh -lic 'cd ~/cc && bunx modern-web-guidance@1.0.2 list'"
unset proj
rm -rf "$wslme"
# The pinned version agrees with the vendored skill, which holds no @latest.
skill="$dir/../../../.claude/skills/modern-web-guidance"
if [ -f "$skill/SKILL.md" ]; then
  pinned=$(sed -n 's/^version=//p' "$dir/allow-web-guidance.sh" | head -n 1)
  if [ -z "$pinned" ] || ! grep -qF "modern-web-guidance@$pinned " "$skill/SKILL.md"; then
    echo "FAIL allow-web-guidance.sh: version $pinned is not the one in the modern-web-guidance skill"
    fails=$((fails + 1))
  fi
  if grep -rq "modern-web-guidance@latest" "$skill"; then
    echo "FAIL modern-web-guidance skill: @latest remains (pin it, see SOURCES.md)"
    fails=$((fails + 1))
  fi
fi

fi

# --- Vendored CLI skills: pinned, no @latest
root="$dir/../../.."
for s in find-docs playwright-cli; do
  if [ -d "$root/.claude/skills/$s" ] && grep -rq -e "ctx7@latest" -e "@playwright/cli@latest" "$root/.claude/skills/$s"; then
    echo "FAIL $s skill: @latest remains (pin it, see SOURCES.md)"
    fails=$((fails + 1))
  fi
done
if [ -f "$root/.claude/skills/find-docs/SKILL.md" ]; then
  if grep -q "npx ctx7" "$root/.claude/skills/find-docs/SKILL.md" \
    || [ "$(grep -o 'ctx7@[0-9.]*[0-9]' "$root/.claude/skills/find-docs/SKILL.md" | sort -u | wc -l)" -ne 1 ]; then
    echo "FAIL find-docs skill: npx ctx7 left, or more than one ctx7 version (see SOURCES.md)"
    fails=$((fails + 1))
  fi
fi
if [ -f "$root/.claude/skills/playwright-cli/SKILL.md" ]; then
  if [ "$(cat "$root/.claude/skills/playwright-cli/SKILL.md" "$root/.claude/web.md" "$root/.claude/skills/SOURCES.md" \
    | grep -o '@playwright/cli@[0-9.]*[0-9]' | sort -u | wc -l)" -ne 1 ]; then
    echo "FAIL playwright-cli: the version differs between the skill, .claude/web.md and SOURCES.md"
    fails=$((fails + 1))
  fi
fi

# --- .claude/settings.json: Claude's file tools may not write .env; the ! carve-out must come last
rules=$(grep -oE '"Edit\(!?\.env[^"]*\)"' "$root/.claude/settings.json" | tr -d '"' | paste -sd ' ' -)
if [ "$rules" != 'Edit(.env) Edit(.env.*) Edit(!.env.example)' ]; then
  echo "FAIL .claude/settings.json: .env deny rules missing or out of order ($rules)"
  fails=$((fails + 1))
fi

# --- session-start.sh: on Windows, reruns itself in the WSL distribution and folder of the project
fake=$(mktemp -d)
printf '#!/usr/bin/env bash\necho "##session-start## $*"\n' >"$fake/wsl.exe"
chmod +x "$fake/wsl.exe"
starts() { # starts <label> <CLAUDE_PROJECT_DIR> <expected output>
  local got
  got=$(PATH="$fake:$PATH" WSL_DISTRO_NAME='' CLAUDE_PROJECT_DIR=$2 bash "$dir/session-start.sh")
  if [ "$got" != "$3" ]; then
    echo "FAIL session-start.sh: $1 (got: $got)"
    fails=$((fails + 1))
  fi
}
starts "wsl.localhost path" '\\wsl.localhost\Debian\home\ana\code\cc' "-d Debian -- zsh -lic cd '/home/ana/code/cc' && bash tools/claude/hooks/session-start.sh --marked"
starts "wsl\$ path, forward slashes" '//wsl$/Ubuntu-22.04/home/x/my dir' "-d Ubuntu-22.04 -- zsh -lic cd '/home/x/my dir' && bash tools/claude/hooks/session-start.sh --marked"
starts "quote in the folder" "//wsl.localhost/Debian/home/x/it's" "Hook session-start : chemin du projet hors WSL (//wsl.localhost/Debian/home/x/it's), branche et issues non lues."
starts "Windows folder" 'C:\code\cc' 'Hook session-start : chemin du projet hors WSL (C:\code\cc), branche et issues non lues.'
rm -rf "$fake"

# --- session-start.sh: on a cloud branch (claude/…), the issue comes from `Closes #n` in its commits
repo=$(mktemp -d)
hooks=$(cd "$dir" && pwd)
g() { git -C "$repo" -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1; }
g init -b main && g commit --allow-empty -m "chore: base" && g update-ref refs/remotes/origin/main HEAD
g switch -c claude/x && g commit --allow-empty -m "chore: a" -m "Closes #42"
issue_line() { (cd "$repo" && WSL_DISTRO_NAME=test CLAUDE_PROJECT_DIR=$repo bash "$hooks/session-start.sh" | head -n 1); }
case $(issue_line) in *"issue #42."*) ;; *) echo "FAIL session-start.sh: Closes #n on a cloud branch ($(issue_line))"; fails=$((fails + 1)) ;; esac
g switch -c claude/z main && g commit --allow-empty -m "chore: b" -m "Discloses #3, fixes #7"
case $(issue_line) in *"issue #7."*) ;; *) echo "FAIL session-start.sh: Fixes #n, not inside a word ($(issue_line))"; fails=$((fails + 1)) ;; esac
g switch -c claude/y main
case $(issue_line) in *"aucune issue rattachée"*) ;; *) echo "FAIL session-start.sh: cloud branch without commits ($(issue_line))"; fails=$((fails + 1)) ;; esac
rm -rf "$repo"

if [ "$fails" -eq 0 ]; then echo "hooks: all checks pass"; else echo "hooks: $fails failure(s)"; exit 1; fi
