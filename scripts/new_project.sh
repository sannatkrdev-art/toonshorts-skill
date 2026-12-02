#!/bin/bash
# Start a film project from one of the 16 style examples (or a blank starter).
#   scripts/new_project.sh <style-slug|blank> <project dir>
# Copies kits/base (tools, package.json, sample cues.json), then the style's example on top (film.html,
# src/, score.js), links the shared node packages, writes BIBLE.md with the story table, and makes the
# folder a git repo so the code can be committed before each long render.
set -e
SKILL="$(cd "$(dirname "$0")/.." && pwd)"
USAGE="usage: new_project.sh <style-slug|blank> <project dir>   (slugs: $(ls "$SKILL/examples" | grep -v '^music$' | tr '\n' ' ')blank)"
STYLE=${1:?$USAGE}
DIR=${2:?$USAGE}
if [ "$STYLE" != blank ] && [ ! -f "$SKILL/examples/$STYLE/film.html" ]; then echo "unknown style: $STYLE"; echo "$USAGE"; exit 1; fi
if [ -e "$DIR" ] && [ -n "$(ls -A "$DIR" 2>/dev/null)" ]; then echo "$DIR exists and is not empty; pick a new folder"; exit 1; fi
mkdir -p "$DIR"
DIR="$(cd "$DIR" && pwd)"

# 1. the kit (no installed packages, no renders)
( cd "$SKILL/kits/base" && tar --exclude node_modules --exclude out --exclude BIBLE.template.md -cf - . ) | ( cd "$DIR" && tar -xf - )
# 2. the style example on top (replaces the starter film.html and src/)
if [ "$STYLE" != blank ]; then
  rm -rf "$DIR/src" "$DIR/film.html"
  ( cd "$SKILL/examples/$STYLE" && tar --exclude node_modules --exclude tools --exclude out --exclude '*.wav' --exclude '*.mp4' --exclude README.md -cf - . ) | ( cd "$DIR" && tar -xf - )
  cp "$SKILL/examples/$STYLE/README.md" "$DIR/STYLE_NOTES.md" 2>/dev/null || true
fi
# 3. shared node packages through a link (installed once by setup.sh)
if [ -d "$SKILL/kits/base/node_modules" ]; then ln -s "$SKILL/kits/base/node_modules" "$DIR/node_modules"
else echo "note: node packages are missing; run $SKILL/scripts/setup.sh, then: ln -s $SKILL/kits/base/node_modules $DIR/node_modules"; fi
# 4. BIBLE.md with the story table
DUR=$(grep -ho 'DUR *= *[0-9.]*' "$DIR"/src/*.js 2>/dev/null | head -1 | grep -o '[0-9.]*$' || true)
[ -z "$DUR" ] && DUR=10
B1=$(awk -v d="$DUR" 'BEGIN{printf "%g", d*0.2}'); B2=$(awk -v d="$DUR" 'BEGIN{printf "%g", d*0.6}'); B3=$(awk -v d="$DUR" 'BEGIN{printf "%g", d*0.85}')
sed -e "s/__STYLE__/$STYLE/g" -e "s/__TITLE__/$(basename "$DIR")/g" -e "s/__DUR__/$DUR/g" \
    -e "s/__B1__/$B1/g" -e "s/__B2__/$B2/g" -e "s/__B3__/$B3/g" "$SKILL/kits/base/BIBLE.template.md" > "$DIR/BIBLE.md"
mkdir -p "$DIR/out"
printf 'out/\nnode_modules\n*.wav\n*.mp4\n.DS_Store\n' > "$DIR/.gitignore"
if command -v git >/dev/null; then (cd "$DIR" && git init -q 2>/dev/null && echo "git repo made (commit before every long render)"); fi
echo "project ready: $DIR  (style: $STYLE, film length now ${DUR} s)"
echo "  one frame:      node tools/still.js film.html 1.5 out/still.jpg 0.5"
echo "  review sheets:  node tools/shoot.js film.html out/review.jpg auto"
echo "  speed check:    node tools/bench.js film.html"
echo "  1 s test:       node tools/render.js film.html out/test.mp4 --to 1"
[ -f "$DIR/score.js" ] && echo "  sound:          node score.js out/score.wav" || echo "  sound:          node tools/score.js cues.json out/score.wav"
echo "  final:          node tools/render.js film.html out/film.mp4 out/score.wav"
echo "  check:          python3 $SKILL/scripts/review.py out/film.mp4"
