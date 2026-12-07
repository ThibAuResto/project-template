#!/usr/bin/env bash
# Présentation Marp → HTML (dans le thème de la DA courante)
#
# Usage : packages/design/kits/slides/build-slides.sh <slides.md> [--png] [--pdf]
#   Écrit <dossier>/index.html à côté du Markdown : un seul fichier HTML
#   autonome (thème, JS des règles graduées), à envoyer tel quel.
#   --png : aperçu de toutes les slides empilées (<dossier>/preview.png).
#   --pdf : export PDF de test uniquement (<dossier>/slides.pdf, non versionné). Une présentation se livre en HTML.
#
# Le thème est assemblé à chaque génération :
#   1. les polices et le fichier de tokens déclarés dans packages/design/current.css,
#      la classe racine de la DA (ex. `.neutral`) étant remplacée par `section` ;
#   2. packages/design/kits/slides/slides.css (mise en page, sans couleur en dur).
set -euo pipefail

md="${1:?Usage: build-slides.sh <slides.md> [--png] [--pdf]}"
shift
want_png=0; want_pdf=0
for opt in "$@"; do
  case "$opt" in
    --png) want_png=1 ;;
    --pdf) want_pdf=1 ;;
    *) echo "Option inconnue : $opt" >&2; exit 1 ;;
  esac
done
[ -f "$md" ] || { echo "Fichier introuvable : $md" >&2; exit 1; }

root="$(cd "$(dirname "$0")/../../../.." && pwd)"
md_abs="$(cd "$(dirname "$md")" && pwd)/$(basename "$md")"
out_dir="$(dirname "$md_abs")"
html_out="$out_dir/index.html"
# Un dossier de docs/deliverables/ contient un document OU une présentation : on n'écrase
# jamais un index.html qui n'est pas une sortie Marp (le source d'un document).
if [ -f "$html_out" ] && ! grep -q 'data-marpit-svg' "$html_out"; then
  echo "ERREUR : $html_out existe et n'est pas une présentation Marp (c'est sans doute le source d'un document). Mets la présentation dans son propre dossier." >&2
  exit 1
fi
marp=(bunx @marp-team/marp-cli@4.5.1 --html --allow-local-files)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# --- Thème -------------------------------------------------------------------
current="$root/packages/design/current.css"
da_file="$(grep -oE '@import url\("[^":]+\.css"\)' "$current" | head -1 | sed -E 's/@import url\("([^"]+)"\)/\1/')"
[ -n "$da_file" ] || { echo "Aucun fichier de DA dans $current" >&2; exit 1; }
case "$da_file" in
  directions/*/*.css) ;;
  *) echo "ERREUR : la DA importée par $current doit être dans packages/design/directions/<nom>/ (reçu : $da_file)." >&2; exit 1 ;;
esac
da_class="$(basename "$(dirname "$da_file")")"   # le nom du dossier de la DA
theme="$tmp/project.css"
{
  echo "/* @theme project */"
  grep -oE '@import url\("https?://[^"]+"\)' "$current" | sed 's/$/;/'
  perl -pe "s/\\.\\Q${da_class}\\E(?![\\w-])/section/g" "$root/packages/design/$da_file"
  cat "$root/packages/design/kits/slides/slides.css"
} > "$theme"

# --- HTML --------------------------------------------------------------------
# stdin fermé : marp lit stdin s'il n'est pas un terminal, et attendrait sans fin (dev container, CI)
run() { "$@" </dev/null >/dev/null 2>&1 || { echo "ERREUR : la commande a échoué : $*" >&2; exit 1; }; }
run "${marp[@]}" --theme "$theme" "$md_abs" -o "$html_out"

# Inline le JS du kit (règles graduées) pour garder un seul fichier autonome
python3 - "$html_out" "$root/packages/design/kits/document/doc-kit.js" <<'PY'
import sys
html_path, js_path = sys.argv[1], sys.argv[2]
html = open(html_path, encoding="utf-8").read()
js = open(js_path, encoding="utf-8").read()
i = html.rfind("</body>")
html = html[:i] + "<script>\n" + js + "\n</script>\n" + html[i:]
open(html_path, "w", encoding="utf-8").write(html)
PY
slides=$(grep -o '<svg data-marpit-svg' "$html_out" | wc -l || true)
echo "HTML : $html_out"

# --- Navigateur (aperçu et PDF de test) ---------------------------------------
find_browser() {
  local b="${CHROME_BIN:-${BROWSER:-}}"   # CHROME_BIN d'abord : les terminaux VS Code écrasent BROWSER
  if [ -n "$b" ]; then echo "$b"; return; fi
  for c in chromium chromium-browser google-chrome google-chrome-stable \
           "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
           "/mnt/c/Program Files/Microsoft/Edge/Application/msedge.exe" \
           "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"; do
    if command -v "$c" >/dev/null 2>&1 || [ -x "$c" ]; then echo "$c"; return; fi
  done
}
to_url() { if [[ "$browser" == /mnt/* ]]; then echo "file:$(wslpath -w "$1" | sed 's#\\#/#g')"; else echo "file://$1"; fi; }
to_out() { if [[ "$browser" == /mnt/* ]]; then wslpath -w "$1"; else echo "$1"; fi; }

if [ "$want_png" = 1 ] || [ "$want_pdf" = 1 ]; then
  browser="$(find_browser)"
  [ -n "$browser" ] || { echo "Aucun navigateur Chromium trouvé (définis \$CHROME_BIN)." >&2; exit 1; }
  # Version « bare » : toutes les slides empilées, sans navigation, pour l'aperçu et l'impression
  bare="$tmp/bare.html"
  run "${marp[@]}" --template bare --theme "$theme" "$md_abs" -o "$bare"
  python3 - "$bare" "$root/packages/design/kits/document/doc-kit.js" <<'PY'
import sys
p, js_path = sys.argv[1], sys.argv[2]
h = open(p, encoding="utf-8").read()
css = "<style>@page{size:1280px 720px;margin:0}html,body{margin:0;background:#8f948d}" \
      "svg[data-marpit-svg]{display:block;width:1280px;height:720px;margin:0 0 16px;break-after:page}" \
      "@media print{body{background:none}svg[data-marpit-svg]{margin:0}}</style>"
h = h.replace("</head>", css + "</head>", 1)
i = h.rfind("</body>")
h = h[:i] + "<script>\n" + open(js_path, encoding="utf-8").read() + "\n</script>\n" + h[i:]
open(p, "w", encoding="utf-8").write(h)
PY
  flags=(--headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=10000)
  if [ "$want_png" = 1 ]; then
    run "$browser" "${flags[@]}" --window-size=1280,$(( slides * 736 )) --screenshot="$(to_out "$out_dir/preview.png")" "$(to_url "$bare")"
    echo "Aperçu : $out_dir/preview.png ($slides slides)"
  fi
  if [ "$want_pdf" = 1 ]; then
    rm -f "$out_dir/slides.pdf"
    run "$browser" "${flags[@]}" --no-pdf-header-footer --print-to-pdf="$(to_out "$out_dir/slides.pdf")" "$(to_url "$bare")"
    [ -s "$out_dir/slides.pdf" ] || { echo "ERREUR : le PDF n'a pas été écrit." >&2; exit 1; }
    pages=$(grep -a -o '/Type */Page\b' "$out_dir/slides.pdf" | wc -l || true)
    echo "PDF (test) : $out_dir/slides.pdf ($pages page(s) pour $slides slides)"
    [ "$pages" -eq "$slides" ] || { echo "ERREUR : le PDF n'a pas une page par slide." >&2; exit 2; }
  fi
fi
