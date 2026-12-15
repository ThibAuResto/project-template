#!/usr/bin/env bash
# Télécharge le binaire officiel de shellcheck, actionlint ou Trivy à la version et à la somme SHA-256
# du Dockerfile du dev container (seule source : docs/adr/0002-devcontainer.md), le vérifie, le met
# en cache par version et affiche son chemin. Linux x86_64 ou aarch64. Utilisé par la CI et, en
# session cloud, par local-checks.sh.
# Usage : tools/ci/install-tool.sh <shellcheck|actionlint|trivy>
set -euo pipefail
t="$1"
root="$(dirname "$0")/../.."
[ "$(uname -s)" = Linux ] || { echo "$t : Linux seulement" >&2; exit 1; }
m="$(uname -m)"
case "$t-$m" in
  shellcheck-x86_64|shellcheck-aarch64) key="arch=$m sum" ;;
  actionlint-x86_64) key="al=amd64 alsum" ;;
  actionlint-aarch64) key="al=arm64 alsum" ;;
  trivy-x86_64) key="tv=64bit tvsum" ;;
  trivy-aarch64) key="tv=ARM64 tvsum" ;;
  *) echo "$t : outil ou architecture non prévu ($m)" >&2; exit 1 ;;
esac
a=${key%% *}; a=${a#*=}
v="$("$root/tools/ci/pinned-version.sh" "$t")"
sum="$(sed -nE "s/.* $key=([0-9a-f]{64}).*/\1/p" "$root/.devcontainer/Dockerfile")"
[ -n "$sum" ] || { echo "$t : somme SHA-256 introuvable dans .devcontainer/Dockerfile" >&2; exit 1; }
case "$t" in
  shellcheck) url="https://github.com/koalaman/shellcheck/releases/download/v$v/shellcheck-v$v.linux.$a.tar.xz" ;;
  actionlint) url="https://github.com/rhysd/actionlint/releases/download/v$v/actionlint_${v}_linux_$a.tar.gz" ;;
  trivy) url="https://github.com/aquasecurity/trivy/releases/download/v$v/trivy_${v}_Linux-$a.tar.gz" ;;
esac
dir="${XDG_CACHE_HOME:-$HOME/.cache}/project-template/$t-$v-${sum:0:12}"   # somme dans la clé : une somme corrigée retélécharge
[ -x "$dir/$t" ] && { echo "$dir/$t"; exit 0; }
rm -rf "$dir"; mkdir -p "$dir/x"
if ! { curl -fsSL --retry 3 --retry-all-errors --connect-timeout 15 --speed-limit 10000 --speed-time 30 -o "$dir/archive" "$url" \
  && echo "$sum  $dir/archive" | sha256sum -c - >/dev/null \
  && tar -xf "$dir/archive" -C "$dir/x" \
  && mv "$(find "$dir/x" -type f -name "$t" | head -1)" "$dir/$t"; }; then
  rm -rf "$dir"; echo "$t $v : téléchargement ou vérification impossible ($url)" >&2; exit 1
fi
rm -rf "$dir/x" "$dir/archive"
echo "$dir/$t"
