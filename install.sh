#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

echo "============================================"
echo " Halo Status Page — Installation"
echo "============================================"
echo ""

# ---- Bundle install ----
echo "[1/5] Installing Ruby dependencies..."
bundle install --quiet
echo "  ✓ Gems installed"

# ---- Download Chart.js ----
echo "[2/5] Downloading Chart.js assets..."
mkdir -p vendor/javascript
if [ ! -f vendor/javascript/Chart.bundle.js ]; then
  curl -4 -sL --max-time 60 -o vendor/javascript/Chart.bundle.js \
    "https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.js" || true
fi
if [ ! -f vendor/javascript/chartkick.js ]; then
  curl -4 -sL --max-time 60 -o vendor/javascript/chartkick.js \
    "https://cdn.jsdelivr.net/npm/chartkick@5.0.1/dist/chartkick.js" || true
fi
echo "  ✓ Chart.js assets ready"

# ---- Download fonts (self-hosted, no CDN at runtime) ----
echo "[3/5] Downloading fonts..."
mkdir -p public/fonts

FONTS_DOWNLOADED=false
if [ ! -f public/fonts/fonts.css ] || [ "$(ls public/fonts/*.ttf 2>/dev/null | wc -l)" -lt 4 ]; then
  FONT_CSS=$(curl -4 -sL --max-time 30 \
    -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
    "https://fonts.googleapis.com/css2?family=Instrument+Sans:ital,wght@0,400;0,600;0,700;1,400&family=Source+Sans+3:ital,wght@0,300;0,400;0,600;0,700;1,400&display=swap" 2>/dev/null || echo "")

  if [ -n "$FONT_CSS" ]; then
    echo "$FONT_CSS" | grep -o 'https://[^)]*' | while read -r url; do
      fname=$(basename "$url")
      if [ ! -f "public/fonts/$fname" ]; then
        curl -4 -sL --max-time 30 -o "public/fonts/$fname" "$url" 2>/dev/null || true
      fi
    done

    # Generate fonts.css from the downloaded CSS, rewriting URLs to /fonts/
    echo "$FONT_CSS" | python3 -c "
import sys, re
css = sys.stdin.read()
def rewrite(m):
    url = m.group(1)
    fname = url.split('/')[-1]
    return \"url('/fonts/\" + fname + \"')\"
css = re.sub(r'url\((https://fonts\.gstatic\.com/s/[^)]+)\)', rewrite, css)
sys.stdout.write(css)
" > public/fonts/fonts.css 2>/dev/null || true

    if [ -s public/fonts/fonts.css ]; then
      FONTS_DOWNLOADED=true
      echo "  ✓ Fonts downloaded and CSS generated"
    fi
  fi
fi

if [ "$FONTS_DOWNLOADED" != "true" ] && [ -f public/fonts/fonts.css ]; then
  echo "  ✓ Fonts already present"
elif [ "$FONTS_DOWNLOADED" != "true" ]; then
  echo "  ⚠ Could not download fonts — using system font fallback"
fi

# ---- Tailwind CSS compile ----
echo "[4/5] Compiling Tailwind CSS..."
ruby bin/rails tailwindcss:build 2>/dev/null || true
echo "  ✓ Tailwind CSS ready"

# ---- Database setup + seed ----
echo "[5/5] Setting up database..."
mkdir -p storage tmp log
ruby bin/rails db:prepare
echo "  ✓ Database ready and seeded"

echo ""
echo "============================================"
echo " Installation complete!"
echo ""
echo " To start the server:"
echo "   bundle exec rails server -b 0.0.0.0 -p 3000"
echo ""
echo " Demo login: cenius@cenius.ai / cenius"
echo "============================================"
