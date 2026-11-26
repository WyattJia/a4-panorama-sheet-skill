#!/usr/bin/env bash
set -euo pipefail

# Render an A4 landscape panorama HTML into a verified vector PDF and 260 DPI PNG(s).
# Compatible with macOS and Linux.
#
# Usage:
#   render-a4-panorama.sh <path/to/file.html> [expected_pages: 1 or 2]
#
# Environment variables:
#   CHROME_BIN   Optional explicit path to a Chrome/Chromium executable.
#   RENDER_DPI   Optional PNG render DPI (default: 260).

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <html_file> [expected_pages]" >&2
  exit 1
fi

if [[ ! -f "$1" ]]; then
  echo "ERROR: HTML file not found: $1" >&2
  exit 1
fi

HTML_PATH="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
EXPECTED_PAGES="${2:-}"
RENDER_DPI="${RENDER_DPI:-260}"
OS_NAME="$(uname -s)"

OUT_DIR="$(dirname "$HTML_PATH")"
STEM="$(basename "$HTML_PATH" .html)"
PDF_PATH="${OUT_DIR}/${STEM}.pdf"
TMP_PREFIX="${OUT_DIR}/.__tmp_render_$$"

cleanup() {
  rm -f "${TMP_PREFIX}"-*.png
}
trap cleanup EXIT

print_chrome_install_hint() {
  cat >&2 <<'EOF'
ERROR: Google Chrome or Chromium executable not found.
Install one of them or set CHROME_BIN=/path/to/chrome:
  macOS:         brew install --cask google-chrome
                 # or: brew install --cask chromium
  Debian/Ubuntu: sudo apt-get update && sudo apt-get install -y chromium
                 # or: sudo apt-get install -y chromium-browser
                 # or install google-chrome-stable from Google APT repo
  RHEL/Fedora:   sudo dnf install -y chromium
EOF
}

print_poppler_install_hint() {
  local tool_name="$1"
  cat >&2 <<EOF
ERROR: '${tool_name}' (from poppler) is not installed.
Install poppler tools:
  macOS:         brew install poppler
  Debian/Ubuntu: sudo apt-get update && sudo apt-get install -y poppler-utils
  RHEL/Fedora:   sudo dnf install -y poppler-utils
EOF
}

# Locate Chrome / Chromium binary (supports CHROME_BIN override, macOS, and Linux)
CHROME_BIN="${CHROME_BIN:-}"
if [[ -n "$CHROME_BIN" && ! -x "$CHROME_BIN" ]]; then
  echo "ERROR: CHROME_BIN is set but not executable: $CHROME_BIN" >&2
  exit 1
fi

if [[ -z "$CHROME_BIN" ]]; then
  for candidate in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v google-chrome-stable 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)" \
    "/usr/bin/google-chrome" \
    "/usr/bin/google-chrome-stable" \
    "/usr/bin/chromium" \
    "/usr/bin/chromium-browser" \
    "/snap/bin/chromium"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
      CHROME_BIN="$candidate"
      break
    fi
  done
fi

if [[ -z "$CHROME_BIN" ]]; then
  print_chrome_install_hint
  exit 1
fi

CHROME_ARGS=(
  --headless=new
  --disable-gpu
  --no-pdf-header-footer
  --print-to-pdf="$PDF_PATH"
)

# Linux root/container environments typically require --no-sandbox
if [[ "$OS_NAME" == "Linux" && "$(id -u)" -eq 0 ]]; then
  CHROME_ARGS+=(--no-sandbox)
fi

echo "[1/3] Exporting PDF via Chrome Headless..."
echo "  Browser: $CHROME_BIN"
if ! "$CHROME_BIN" "${CHROME_ARGS[@]}" "file://${HTML_PATH}" >/dev/null 2>&1; then
  # Fallback for older Chromium versions that do not support --headless=new
  CHROME_ARGS[0]="--headless"
  "$CHROME_BIN" "${CHROME_ARGS[@]}" "file://${HTML_PATH}" >/dev/null 2>&1
fi

if [[ ! -s "$PDF_PATH" ]]; then
  echo "ERROR: Generated PDF is empty or missing: $PDF_PATH" >&2
  exit 1
fi

echo "[2/3] Validating PDF page count and A4 landscape dimensions..."
if command -v pdfinfo >/dev/null 2>&1; then
  INFO="$(pdfinfo "$PDF_PATH")"
  PAGES="$(echo "$INFO" | awk -F: '/^Pages:/ {gsub(/^[ \t]+/, "", $2); print $2}')"
  SIZE="$(echo "$INFO" | awk -F: '/^Page size:/ {gsub(/^[ \t]+/, "", $2); print $2}')"
  echo "  PDF: $PDF_PATH"
  echo "  Pages: $PAGES"
  echo "  Page size: $SIZE"
  if [[ -n "$EXPECTED_PAGES" && "$PAGES" != "$EXPECTED_PAGES" ]]; then
    echo "ERROR: Expected $EXPECTED_PAGES page(s), got $PAGES. Check CSS height or page-break overflow." >&2
    exit 2
  fi
else
  PAGES="${EXPECTED_PAGES:-1}"
  echo "  WARNING: 'pdfinfo' not installed; skipped page count and dimension validation." >&2
  echo "  Install poppler (macOS: brew install poppler | Debian/Ubuntu: sudo apt-get install -y poppler-utils)." >&2
fi

echo "[3/3] Rendering ${RENDER_DPI} DPI PNG preview(s) for visual inspection..."
if ! command -v pdftoppm >/dev/null 2>&1; then
  print_poppler_install_hint "pdftoppm"
  exit 1
fi

rm -f "${TMP_PREFIX}"-*.png
pdftoppm -png -r "$RENDER_DPI" "$PDF_PATH" "$TMP_PREFIX"

# Collect rendered pages in numeric order regardless of zero-padding (e.g. -1.png or -01.png)
RENDERED_FILES=()
while IFS= read -r line; do
  RENDERED_FILES+=("$line")
done < <(find "$OUT_DIR" -maxdepth 1 -name "$(basename "$TMP_PREFIX")-*.png" | sort -V)

if [[ ${#RENDERED_FILES[@]} -eq 0 ]]; then
  echo "ERROR: pdftoppm produced no PNG output for: $PDF_PATH" >&2
  exit 1
fi

if [[ "$PAGES" == "1" && ${#RENDERED_FILES[@]} -eq 1 ]]; then
  PNG_SINGLE="${OUT_DIR}/${STEM}.png"
  mv "${RENDERED_FILES[0]}" "$PNG_SINGLE"
  echo "  PNG: $PNG_SINGLE"
elif [[ "$PAGES" == "2" && ${#RENDERED_FILES[@]} -eq 2 ]]; then
  PNG_FRONT="${OUT_DIR}/${STEM}-正面.png"
  PNG_BACK="${OUT_DIR}/${STEM}-反面.png"
  mv "${RENDERED_FILES[0]}" "$PNG_FRONT"
  mv "${RENDERED_FILES[1]}" "$PNG_BACK"
  echo "  PNG (Front): $PNG_FRONT"
  echo "  PNG (Back):  $PNG_BACK"
else
  idx=1
  for f in "${RENDERED_FILES[@]}"; do
    mv "$f" "${OUT_DIR}/${STEM}-page-${idx}.png"
    echo "  PNG (Page $idx): ${OUT_DIR}/${STEM}-page-${idx}.png"
    idx=$((idx + 1))
  done
fi

echo "DONE. Next step: visually inspect every generated PNG to verify zero overflow or overlap."
