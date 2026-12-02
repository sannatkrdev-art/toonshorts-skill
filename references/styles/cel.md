# Cel-shaded anime — build guide

Example: `<skill>/examples/cel/` (4 s segment: a girl on a rooftop at golden hour catches a paper plane).

## What it looks like

Clean anime cels: dark plum ink outlines (thicker on the lower right), flat colour fills, one hard-edged
shadow tone per part and a small highlight, big eyes with layered irises and catch-lights. A bright sky
gradient with huge cumulus clouds in three flat tones, a city in aerial perspective, a low sun with hard
glow rings and lens ghosts. Hair, ribbon and skirt blow on the wind. The character moves on 2s (15 fps),
with smears of speed lines, a catch "impact" frame, petals and sparkles.

Suits: character moments, small emotional beats, slice-of-life, a reaction or a catch, school and city
stories, "anime opening" style hooks, before/after reveals. Weak for crowds or long walks (each pose is
expensive to design).

## Engine and how the example is built

Plain canvas 2D, no libraries. The world is painted once; the character is redrawn every frame from a
jointed rig.

- `film.html` — one canvas; loads `src/core.js`, `src/bg.js`, `src/girl.js`, `src/film.js` (classic
  scripts, shared globals; `X` is the current drawing context).
- `src/core.js` — maths (`clamp lerp inv smooth eOut eIn eBack h2 n1 rng`), `kf(t, K)` keyframes with
  named easings (`'lin' 'out' 'in' 'back' 'hold' 'io'`), paths (`splinePts`, `poly`, `sp` = smooth
  closed path, `circleP`, `ellP`, `tubePts`/`tube(P, widths)` for limbs, hair locks and ribbons),
  and the cel tools:
  - `part(paths, fill, lw)` — outline stroked twice (second pass shifted down-right, so the line is
    heavier on the lower right), then flat fill.
  - `tone(p, q, col)` — fill shape `q` clipped to `p` (hard shadow or highlight area).
  - `crescent(p, col, dx, dy)` — the part of `p` not covered by `p` shifted by (dx, dy): the classic
    one-step cel shadow along an edge.
  - `inside(p, fn)` — clip and draw.
  - `pen(P, w, col, o)` — tapered ink line (`tin`, `tout`).
  - `ik(S, T, l1, l2, pref)` — two-bone IK, `pref` picks the elbow/knee side.
  - `star4(...)` — four-point sparkle.
- `src/bg.js` — painted once: `paintSky()` (gradient, warm spill, hard sun rings, stars),
  `cumulus(o)` (puffs stacked into a mound; lit, mid, shadow, deep tones by shifting the whole union
  away from the sun), `paintClouds()` (back layer `CLB`, front layer `CLA`), `paintCity()` (three
  skyline rows with haze, rooftop floor with perspective lines, railing shadows, curb, railing).
  Per frame: `drawWorld(t)` (clouds drift at two speeds) and `lensGlow(t)` (screen-blend glow, streak,
  ghosts along the line through the centre).
- `src/girl.js` — the character rig: `COL` palette, `HIP0`, toe points, and `girl(ps, heldPlane)`
  which draws, back to front: back hair (six wind locks as tubes with a travelling wave, plus fly-away
  strands), collar flap, far arm (`drawArm` + `hand`), legs (`leg` with IK knee, sock, `shoe`), pleated
  skirt (pleats move with `wa` wind), torso (blouse, sailor collar, ribbon with tails), the held plane,
  neck, head (face, blush, `eye()`, nose, `mouth()`, side locks, fringe `cap` with highlight ring, ahoge,
  brows), near arm. Eyes have open / closed / happy shapes; mouths have `neutral`, `o`, `ah`, `smile`,
  `happy`; hands have `rest`, `open`, `hold`.
- `src/film.js` — the segment: `planeFly(t)` (Hermite curve into the catch point), `planeHeld(tq)`,
  `pose(tq)` (one big object built from `kf` tracks: hip offset, lean, tip-toe, head look, eye
  openness and gaze, brows, mouth type, blush, both wrists and hand angles, wind amount `wa`, `gust`),
  `frame(t)`: world, her shadow, `girl()`, speed lines behind the flying plane, the catch burst (radial
  lines, ring, star flash, one white flash frame), petals, sparkles, `lensGlow`.
  `q15(t)` steps the character to 15 fps; the plane in flight, petals and glow stay at 30 fps.

Randomness: `rng(seed)` in the painted world, `h2` for speed lines and petals. Nothing reads the clock.

## Helpers to reuse as-is

`core.js` whole (`part`, `tone`, `crescent`, `inside`, `pen`, `tube`, `sp`, `ik`, `kf`, `star4`).
`bg.js`: `cumulus`, `paintSky`, `lensGlow`, the city rows. `girl.js`: `eye`, `mouth`, `hand`, `drawArm`,
`leg`, `shoe`, the wind-lock hair loop, the pleated skirt. `film.js`: the catch burst block and petals.

## Making a full 10-15 s story film from it

1. Set `window.DUR` to your length and change the clamp in `window.seek` to `clamp(+t, 0, DUR)`.
2. Write beats as named times at the top of `film.js` (the example uses `CATCH = 2.6`). For 12 s:
   set-up 0-2 s, notice 2-3 s, build 3-7 s, surprise 7-9 s, held smile 9-12 s.
3. `pose(tq)` is the whole performance; extend every `kf` track with keys for the new beats. Always put
   an anticipation key before a big move and a `'back'` key after it.
4. Add new face states to `eye()` and `mouth()` rather than morphing; anime acting is pose-to-pose.
5. For cuts (close-up of the face, wide of the city), wrap `girl()` in `X.save(); X.translate(); X.scale()`
   per shot. Repaint `CITY` only if the background really changes.
6. Sound: none in the example; make a `score.js` with wind, a whoosh, a soft impact on the key beat.

## Designing a new character

1. Draw the turnaround on paper first: head about 1/6.5 of the height; big eyes at the middle of the head.
2. Build back to front like `girl()`: back hair, far limbs, body, near limbs, head last.
3. Each part = `part(shape, base)` + `crescent(shape, shadow, dx, dy)` away from the light + optional
   `tone` highlight. Light comes from one side for the whole frame (here the low sun on the left).
4. Palette per material: base, shadow, highlight (see `COL`). Shadows are cooler and a bit purple, not
   just darker.
5. Size: the girl is about 900 px from hair top to shoes (~47% of the frame). Keep the face and hands
   inside y 450-1450 in key beats; she reads at 360 px because the eyes are large and high-contrast.
6. Wind: give every loose part (hair locks, ribbon, skirt hem) a travelling sine wave scaled by `wa`.

## What must stay true to the look

1. Ink outline on every part, heavier on the lower right (`part`), plus tapered `pen` details.
2. Flat fills with exactly one hard shadow step (`crescent`/`tone`); no gradients on the character.
3. Big layered anime eyes with catch-lights (`eye`).
4. Character on 2s (15 fps) while effects stay smooth.
5. Big flat-toned cumulus, bright sky, impact frames (speed lines, burst, sparkles).

## Pitfalls

- Speed is good (no pixel loops per frame), but `girl()` builds many Path2D objects; very long hair
  chains or many characters add up.
- Pose design is the real cost: every new gesture needs new keys in many tracks. Plan beats first.
- Shapes that cross the outline of another part show a seam; draw in strict back-to-front order and
  keep fills overlapping a few px under outlines.
- `crescent` uses an even-odd fill over a huge rect; a shape with self-intersections gives holes.
- The example's feet sit at y ~1810, inside the bottom band that app UI covers. Frame new characters
  higher or tighter so nothing important is below y 1480.
- The white flash frame is one frame at 15 fps; more than that is uncomfortable to watch.

## Review checklist (360 px and full-size sheets)

- 360 px: face and expression read; the key action (hand, prop) is clear and inside the safe area.
- Full size: outlines continuous, no seams between parts, shadow steps hard-edged, no gradients on skin.
- Character steps on 2s; hair and cloth always moving; blinks present.
- One light direction for the whole frame (sun side has the rim, the other side the shadow).
- Impact frames last 1-2 poses, not longer.
- Top 430 px calm sky; feet and props not hidden in the bottom UI band.
