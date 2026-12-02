#!/bin/bash
# toonshorts setup: checks ffmpeg, node 18+ and Chrome/Chromium, installs the kit's node packages
# (three + puppeteer-core) once, and links them into the examples. Safe to run again.
#   scripts/setup.sh
# Override paths with env vars if needed: CHROME=/path/to/chrome FFMPEG=/path/to/ffmpeg FFPROBE=...
SKILL="$(cd "$(dirname "$0")/.." && pwd)"
OK=1
say() { printf '%-10s %s\n' "$1" "$2"; }
mac() { [ "$(uname)" = "Darwin" ]; }

# --- ffmpeg / ffprobe
FF="${FFMPEG:-$(command -v ffmpeg || true)}"
FP="${FFPROBE:-$(command -v ffprobe || true)}"
if [ -n "$FF" ] && [ -x "$FF" ] && [ -n "$FP" ] && [ -x "$FP" ]; then
  say ffmpeg "ok ($("$FF" -version | head -1 | awk '{print $3}'))"
  "$FF" -hide_banner -filters 2>/dev/null | grep -q " drawtext " || say "" "note: this ffmpeg has no drawtext filter; contact sheets will have no time labels"
  "$FF" -hide_banner -encoders 2>/dev/null | grep -q libx264 || { OK=0; say "" "this ffmpeg has no libx264 encoder; install a full ffmpeg build"; }
else
  OK=0; say ffmpeg "MISSING (need ffmpeg and ffprobe)"
  if mac; then echo "           install: brew install ffmpeg"; else echo "           install: sudo apt install ffmpeg"; fi
fi

# --- node 18+
if command -v node >/dev/null && [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 18 ]; then
  say node "ok ($(node -v))"
else
  OK=0; say node "MISSING or older than 18"
  if mac; then echo "           install: brew install node"; else echo "           install: https://nodejs.org (version 18 or newer)"; fi
fi

# --- Chrome / Chromium (headless; draws every frame)
CH=""
if [ -n "$CHROME" ]; then
  if [ -x "$CHROME" ]; then CH="$CHROME"; else say chrome "CHROME is set but not runnable: $CHROME"; fi
fi
for p in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "/Applications/Chromium.app/Contents/MacOS/Chromium" \
         /usr/bin/google-chrome /usr/bin/google-chrome-stable /usr/bin/chromium /usr/bin/chromium-browser /snap/bin/chromium; do
  [ -z "$CH" ] && [ -x "$p" ] && CH="$p"
done
[ -z "$CH" ] && CH="$(command -v google-chrome || command -v google-chrome-stable || command -v chromium || command -v chromium-browser || true)"
if [ -n "$CH" ]; then say chrome "ok ($CH)"; else
  OK=0; say chrome "MISSING"
  if mac; then echo "           install: brew install --cask google-chrome   (or set CHROME=/path/to/chrome)"
  else echo "           install: sudo apt install chromium   (or set CHROME=/path/to/chrome)"; fi
fi

# --- node packages, installed once in kits/base and shared by every project through a link
if command -v npm >/dev/null; then
  if [ -f "$SKILL/kits/base/node_modules/three/package.json" ] && [ -f "$SKILL/kits/base/node_modules/puppeteer-core/package.json" ]; then
    say npm "ok (kit packages present)"
  else
    echo "npm        installing three + puppeteer-core into kits/base (about 55 MB) ..."
    if [ -f "$SKILL/kits/base/package-lock.json" ]; then CMD="ci"; else CMD="install"; fi
    (cd "$SKILL/kits/base" && npm $CMD --no-audit --no-fund --loglevel=error) && say npm "ok" || { OK=0; say npm "install FAILED"; }
  fi
  # every example gets a node_modules link, so each one renders in place and new_project.sh can copy it
  for d in "$SKILL"/examples/*/; do
    [ -f "$d/film.html" ] || continue
    [ -e "$d/node_modules" ] || [ -L "$d/node_modules" ] || ln -s ../../kits/base/node_modules "$d/node_modules"
  done
  # and a tools link, so examples can be rendered in place: node tools/still.js film.html 1 out/a.jpg
  for d in "$SKILL"/examples/*/; do
    [ -f "$d/film.html" ] || continue
    [ -e "$d/tools" ] || [ -L "$d/tools" ] || ln -s ../../kits/base/tools "$d/tools"
  done
else
  OK=0; say npm "MISSING (comes with node)"
fi

echo
if [ $OK = 1 ]; then
  echo "READY. Start a film with: scripts/new_project.sh <style-slug> <project dir>"
  echo "       style slugs: $(ls "$SKILL/examples" | grep -v '^music$' | tr '\n' ' ')blank"
else
  echo "NOT READY: install what is MISSING above, then run scripts/setup.sh again."; exit 1
fi
