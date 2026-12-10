#!/usr/bin/env bash
set -euo pipefail

# Genereert de downloadbare CV-PDF uit de printpagina /cv/.
#
# Verwacht een bestaande Hugo-build in public/. Wordt aangeroepen door release.sh,
# maar is ook los te draaien:
#
#   hugo --quiet && ./pdf.sh
#   ./pdf.sh --output /tmp/cv.pdf
#
# De printpagina is zelfstandig (CSS, fonts en foto inline), dus Chromium leest
# hem rechtstreeks van schijf. Dat maakt de uitkomst onafhankelijk van netwerk,
# webserver en laadtiming van webfonts.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$ROOT_DIR/public/cv/index.html"
OUTPUT="$ROOT_DIR/public/uploads/cv-jolijn-van-der-toorren.pdf"

while [ $# -gt 0 ]; do
  case "$1" in
    --output|-o)
      [ $# -ge 2 ] || { echo "pdf.sh: --output verwacht een pad" >&2; exit 2; }
      OUTPUT="$2"
      shift 2
      ;;
    --help|-h)
      sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "pdf.sh: onbekende optie '$1' (gebruik --output <pad>)" >&2
      exit 2
      ;;
  esac
done

if [ ! -f "$SOURCE" ]; then
  echo "pdf.sh: '$SOURCE' ontbreekt. Draai eerst een Hugo-build." >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT")"
rm -f "$OUTPUT"

PROFILE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/cv-pdf.XXXXXX")"
trap 'rm -rf "$PROFILE_DIR"' EXIT

# Zoek een browser die headless kan printen. Niet elke gevonden binary werkt
# (denk aan een kapotte Nix-store of een wrapper); daarom proberen we ze langs
# elkaar tot er één daadwerkelijk een PDF schrijft.
BROWSER=""
TRIED=""
for candidate in chromium chromium-browser google-chrome google-chrome-stable; do
  BIN="$(command -v "$candidate" 2>/dev/null)" || continue
  TRIED="${TRIED}${TRIED:+, }$candidate"

  rm -f "$OUTPUT"
  if "$BIN" \
    --headless=new \
    --disable-gpu \
    --no-first-run \
    --no-default-browser-check \
    --user-data-dir="$PROFILE_DIR" \
    --no-pdf-header-footer \
    --virtual-time-budget=10000 \
    --print-to-pdf="$OUTPUT" \
    "file://$SOURCE" >/dev/null 2>&1 && [ -s "$OUTPUT" ]; then
    BROWSER="$BIN"
    break
  fi
done

if [ -z "$BROWSER" ]; then
  if [ -z "$TRIED" ]; then
    echo "pdf.sh: geen Chromium of Chrome gevonden; kan de PDF niet genereren." >&2
  else
    echo "pdf.sh: geen van de gevonden browsers ($TRIED) kon de PDF schrijven." >&2
  fi
  exit 1
fi

# Controleer het paginaformaat als pdfinfo beschikbaar is (poppler-utils).
if command -v pdfinfo >/dev/null 2>&1; then
  if ! pdfinfo "$OUTPUT" 2>/dev/null | grep -q "Page size:.*594.*841\|Page size:.*595.*842"; then
    echo "pdf.sh: '$OUTPUT' is geen A4-document." >&2
    exit 1
  fi
fi

SIZE="$(du -h "$OUTPUT" | cut -f1)"
PAGES="$(command -v pdfinfo >/dev/null 2>&1 && pdfinfo "$OUTPUT" | awk '/^Pages:/ {print $2}' || echo '?')"
echo "PDF: $OUTPUT ($SIZE, $PAGES pagina's)"
