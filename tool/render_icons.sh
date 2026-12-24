#!/usr/bin/env bash
# Renders the vector sources in assets/icon/ to the PNG masters, and the website's vector/preview assets:
#
#   tool/render_icons.sh && dart run tool/generate_icons.dart
#
#   assets/icon/icon.svg        -> assets/icon/icon.png         (1024, transparent, master for Windows/Linux/website)
#   assets/icon/icon-macos.svg  -> assets/icon/icon-macos.png   (1024, dark tile on Apple's icon grid, macOS)
#   assets/icon/finanzgecko.svg -> assets/logo/finanzgecko-256.png (in-app gecko mark, transparent)
#   assets/icon/icon.svg        -> docs/assets/icon.svg         (favicon + website header/hero, copied as is)
#   tool/og_image.html          -> docs/assets/og-image.png     (1200x630 link preview)
#
# Headless Chrome is the rasterizer because the repo already needs it for the CORPORATE_DESIGN.pdf and it renders
# SVG exactly like the browsers that show the website. Details: dev/ai/platform.md (icon pipeline).

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CHROME=""
for candidate in \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "$(command -v chromium 2>/dev/null || true)" \
  "$(command -v chromium-browser 2>/dev/null || true)" \
  "$(command -v google-chrome 2>/dev/null || true)"; do
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    CHROME="$candidate"
    break
  fi
done
[[ -n "$CHROME" ]] || {
  echo "Chrome or Chromium is required for SVG->PNG rendering" >&2
  exit 1
}

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

# shot <html file> <width> <height> <out.png>
shot() {
  "$CHROME" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --default-background-color=00000000 --window-size="$2,$3" \
    --user-data-dir="$WORKDIR/profile" --screenshot="$4" "file://$1" >/dev/null 2>&1
  echo "Geschrieben: ${4#"$REPO"/}"
}

# svg <svg file> <width> <height> <out.png>
svg() {
  local html="$WORKDIR/$(basename "$4").html"
  printf '<!DOCTYPE html><html><body style="margin:0;background:transparent">%s</body></html>' \
    "<img src=\"file://$1\" width=\"$2\" height=\"$3\" style=\"display:block\">" >"$html"
  shot "$html" "$2" "$3" "$4"
}

svg "$REPO/assets/icon/icon.svg" 1024 1024 "$REPO/assets/icon/icon.png"
svg "$REPO/assets/icon/icon-macos.svg" 1024 1024 "$REPO/assets/icon/icon-macos.png"
# viewBox 798.29x840.64 -> 243x256 keeps the aspect ratio within half a pixel.
svg "$REPO/assets/icon/finanzgecko.svg" 243 256 "$REPO/assets/logo/finanzgecko-256.png"
cp "$REPO/assets/icon/icon.svg" "$REPO/docs/assets/icon.svg"
echo "Geschrieben: docs/assets/icon.svg"
shot "$REPO/tool/og_image.html" 1200 630 "$REPO/docs/assets/og-image.png"
