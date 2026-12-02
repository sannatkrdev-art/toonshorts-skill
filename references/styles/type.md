# Kinetic typography — build guide

## What it looks like
Huge bold words fill the frame on a saturated blue background. Words slam in on the beat with a spring
overshoot and a screen shake, then get hit, split, stretched like rubber, bent and shoved off. Each letter is its
own sprite with a hard offset shadow. Behind: rows of outline words scrolling slowly, beat rings, confetti.
A small paper plane cuts through the words and leaves a yellow streak and small trailing words.

Suits: hooks, lists, "3 facts in 10 seconds", quotes, punchlines, song-like rhythm pieces, intros and outros.
No character needed. Weak for stories that need a person or a place.

## Engine and structure
Canvas 2D with a system font. Example: `<skill>/examples/type/` (a 4 s segment).

- `src/core.js` — maths, easing, `spring(t, w, z)` (damped 0→1 with overshoot), `hash`, colours `COL`,
  `FONT(px)` (a heavy sans with fallbacks), plane path (`pX`, `pY` with Hermite keys `YK`, `plane(t)`),
  letter sprites: `measure(str, px)` and `sprite(str, px, col, shadow, outline)` → `{c, ox, oy, w, h, adv}`.
- `src/film.js` — beat list `SLAMS = [0.5, 1.5, 2.5, 3.5]` (120 bpm), word builders `fitPx`, `lineOf`, the word
  sets `READY`, `WH`, `FLY`, `GO`, `ZOOM`, `ZSMALL`, the `GHOST` background rows, helpers `slamShake`, `blit`,
  `slamScale`, `background(t)`, one function per word act: `ready(t)`, `whoosh(t)`, `fly(t)` (+ `flyCy`, `hook`),
  `go(t)`, `zoom(t)`, plane extras `pathBack`, `streak`, `trail`, `drawPlane`, and `frame(t)`.

All sprites are built once at load. `frame(t)`: background → shake translate → word acts → plane streak, trail,
plane → `whoosh` pieces in front after the punch. Pure function of t; `hash` only.

Beat layout (comment at top of `film.js`): 0 READY/STEADY? bounce | 0.5 WHOO/OSH slams | 1.0 plane punches it
apart | 1.5 FLY slams, plane drags it like a rubber band, snaps at 2.5 | 2.5 GO drops in, gets bent and shoved
off | 3.5 ZOOM! slides in.

## Helpers to reuse as-is
- `sprite(str, px, col, sh, outline)` — bake a word or letter with hard shadow into a canvas.
- `lineOf(str, width, colFn, cx)` — one line, auto-fit to `width`, one sprite per letter with its centre x.
- `fitPx(str, width)` — largest font size that fits.
- `blit(sprite, x, y, rot, sx, sy, alpha)` — draw a sprite centred.
- `spring(t, w, z)` and `slamScale(k, from)` — the slam: starts big (2.2–2.6x), overshoots, settles to 1.
- `slamShake(t)` — screen shake that decays after each slam.
- Split letter: the clip trick inside `whoosh` (two halves, each clipped by a slanted line, flying apart).
- Rubber band: `fly` draws the word sprite in 640 thin vertical slices remapped by `mapX` (stretch one side,
  squash the other, thinner where stretched).
- `pathBack(t, dist)` — point an arc-length `dist` behind the plane (for trails that keep even spacing).

## New piece
1. Copy the folder. Keep `core.js`.
2. Write the words first, 1–3 words per beat. Put beat times in `SLAMS`. 120 bpm = 0.5 s per beat; a new big word
   every 2 beats reads well.
3. For each act write a function `act(t)` that returns early before its start time, builds its look from
   `spring`/`slamScale`, and has one "hit" (split, stretch, bend, knock away). Keep acts separate functions.
4. Size: the main word fills 900–990 px of width (`lineOf(..., 960)`), stretched tall (`sy` 1.15–1.45). Two lines
   max at once inside y 450–1450.
5. If there is a "hero" object (the plane), give it a path function like `plane(t)` and let words react to its
   distance (`near` in `whoosh`).
6. Palette: one strong background (`COL.bg` blue), white and yellow words, one hot accent (`COL.coral`) for a
   single letter or punctuation, a dark navy for shadows. Ghost rows in a slightly lighter blue.

## Make it a full 10–15 s piece
- Set `window.DUR` and change the `seek` clamp `clamp(+t, 0, 4)`.
- `pX` uses `clamp(t / 4)` and `YK` ends at 4: rewrite the plane path for the new length, or drop the plane.
- Extend `SLAMS` and the beat ring loop in `background` (`for (let b = 0; b <= 8; b++)` = 8 half-second beats).
- Plan: hook word at 0 s (first frame must already show big words), 3–5 acts, last act holds 1.5 s and loops
  back to the first word.
- Add a `score.js` whose hits land on `SLAMS`. The beat is the style.

## What must stay true
1. Very big heavy words that fill the width; per-letter sprites with hard shadows.
2. Slams with spring overshoot + shake, exactly on the beat.
3. Words are physical: they split, stretch, bend, get pushed.
4. A busy but low-contrast moving background (ghost rows, rings, confetti).

## Pitfalls
- Fonts differ per machine. `FONT` lists fallbacks; widths change, `fitPx` adapts, but the look changes. Check
  stills on the machine that renders. Never load a web font (no network).
- `sprite` is built at load; if a font is not ready yet the sprite is drawn with a fallback. System fonts are fine.
- `measure()` uses `actualBoundingBox*`; glyphs with descenders or punctuation shift the centre. Check `?` and `!`.
- Too many overlapping words = noise at 360 px (2.7–3.0 s in the example has FLY + GO + trail words). Remove the
  previous word before the next slams.
- `pathBack` walks back in 0.01 s steps from t to 0 — fine at 4 s, slower at 15 s. Cap the walk.
- The 640-slice rubber band is 640 `drawImage` calls; fine for one word, slow for many.
- Shake must be a pure function of t (it is) — no accumulated offsets.

## Review checklist
- 360 px: can you read every main word in the frame it is meant to be read? Is the accent colour on one thing?
- Each slam lands on a beat (check against `score.wav` timing).
- Full size: no clipped letter edges in sprites (pad is 8 px + outline), shadows offset the same way everywhere.
- Top 430 px and bottom 420 px: only ghost rows and confetti, no main words.
- First frame is already full of big words.
