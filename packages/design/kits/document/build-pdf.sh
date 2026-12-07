#!/usr/bin/env bash
# HTML → PDF A4
#
# Usage : packages/design/kits/document/build-pdf.sh <document.html> [--png]
#   Écrit <document>.pdf à côté du HTML (et <document>.png, aperçu de toutes
#   les pages, avec --png). Échoue si le PDF n'a pas une page par page HTML
#   (« .doc-page »), si une page déborde ou si une police de la DA manque.
#
# Avant tout, régénère packages/design/kits/document/da.css depuis packages/design/current.css :
# la DA courante, dont la classe racine (ex. `.neutral`) devient `.doc`.
# Changer de DA = changer current.css, puis relancer ce script.
#
# Navigateur : $CHROME_BIN, sinon $BROWSER si défini, sinon Chromium / Chrome de Linux, sinon
# Edge ou Chrome de Windows (depuis WSL). Aucune dépendance à installer.
set -euo pipefail

html="${1:?Usage: build-pdf.sh <document.html> [--png]}"
png="${2:-}"
[ -f "$html" ] || { echo "Fichier introuvable : $html" >&2; exit 1; }

root="$(cd "$(dirname "$0")/../../../.." && pwd)"
html_abs="$(cd "$(dirname "$html")" && pwd)/$(basename "$html")"
pdf_abs="${html_abs%.html}.pdf"
png_abs="${html_abs%.html}.png"

# --- DA courante → packages/design/kits/document/da.css ---------------------------------------
current="$root/packages/design/current.css"
da_file="$(grep -oE '@import url\("[^":]+\.css"\)' "$current" | head -1 | sed -E 's/@import url\("([^"]+)"\)/\1/')"
[ -n "$da_file" ] || { echo "Aucun fichier de DA dans $current" >&2; exit 1; }
case "$da_file" in
  directions/*/*.css) ;;
  *) echo "ERREUR : la DA importée par $current doit être dans packages/design/directions/<nom>/ (reçu : $da_file)." >&2; exit 1 ;;
esac
da_class="$(basename "$(dirname "$da_file")")"   # le nom du dossier de la DA
{
  echo "/* GÉNÉRÉ par build-pdf.sh depuis packages/design/current.css : ne pas modifier. */"
  grep -oE '@import url\("https?://[^"]+"\)' "$current" | sed 's/$/;/'
  perl -pe "s/\\.\\Q${da_class}\\E(?![\\w-])/.doc/g" "$root/packages/design/$da_file"
} > "$root/packages/design/kits/document/da.css"

# --- Navigateur ------------------------------------------------------------------
browser="${CHROME_BIN:-${BROWSER:-}}"   # CHROME_BIN d'abord : les terminaux VS Code écrasent BROWSER
if [ -z "$browser" ]; then
  for c in chromium chromium-browser google-chrome google-chrome-stable \
           "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
           "/mnt/c/Program Files/Microsoft/Edge/Application/msedge.exe" \
           "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"; do
    if command -v "$c" >/dev/null 2>&1 || [ -x "$c" ]; then browser="$c"; break; fi
  done
fi
[ -n "$browser" ] || { echo "Aucun navigateur Chromium trouvé (définis \$CHROME_BIN)." >&2; exit 1; }

# Un navigateur Windows lancé depuis WSL attend des chemins Windows.
if [[ "$browser" == /mnt/* ]] && command -v wslpath >/dev/null 2>&1; then
  url="file:$(wslpath -w "$html_abs" | sed 's#\\#/#g')"
  pdf_out="$(wslpath -w "$pdf_abs")"
  png_out="$(wslpath -w "$png_abs")"
else
  url="file://$html_abs"
  pdf_out="$pdf_abs"
  png_out="$png_abs"
fi

run_browser() {
  "$browser" "${flags[@]}" "$@" >/dev/null 2>&1 || { echo "ERREUR : le navigateur a échoué ($browser $*)." >&2; exit 1; }
}

flags=(--headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=10000)
rm -f "$pdf_abs"
run_browser --no-pdf-header-footer --print-to-pdf="$pdf_out" "$url"
[ -s "$pdf_abs" ] || { echo "ERREUR : le PDF n'a pas été écrit ($pdf_abs)." >&2; exit 1; }

# doc-kit.js écrit sur <body> le nombre de pages (data-pages) et les polices
# manquantes (data-fonts-missing), et sur chaque page data-overflow="true|false".
dom="$("$browser" "${flags[@]}" --dump-dom "$url" 2>/dev/null)" || { echo "ERREUR : le navigateur a échoué (--dump-dom)." >&2; exit 1; }
expected=$(printf '%s' "$dom" | grep -oE 'data-pages="[0-9]+"' | head -1 | grep -oE '[0-9]+' || echo 0)
overflow=$(printf '%s' "$dom" | grep -o 'data-overflow="true"' | wc -l || true)
fonts_missing=$(printf '%s' "$dom" | grep -oE 'data-fonts-missing="[^"]+"' | head -1 | sed -E 's/.*="([^"]+)"/\1/' || true)
actual=$(grep -a -o '/Type */Page\b' "$pdf_abs" | wc -l || true)
echo "PDF : $pdf_abs ($actual page(s), $expected attendue(s))"

if [ "$png" = "--png" ]; then
  # 1 page A4 = 794 × 1123 px à l'écran, plus l'espace entre les pages
  height=$(( expected * 1161 + 40 ))
  run_browser --window-size=820,"$height" --screenshot="$png_out" "$url"
  echo "Aperçu : $png_abs"
fi

status=0
if [ "$actual" -ne "$expected" ]; then
  echo "ERREUR : $actual pages au lieu de $expected." >&2
  status=2
fi
if [ "$overflow" -gt 0 ]; then
  echo "ERREUR : $overflow page(s) débordent et seraient coupées (entourées de rouge dans l'aperçu). Raccourcis le contenu ou ajoute une page." >&2
  status=2
fi
if [ -n "$fonts_missing" ]; then
  echo "ERREUR : police(s) de la DA non chargée(s) : $fonts_missing. Vérifie la connexion (Google Fonts), sinon la mise en page n'est pas fiable." >&2
  status=2
fi
exit $status
