# Batch A7 — road surface strips (use your best image generation model)

Side-scrolling delivery game. The road is already drawn (curb, flat asphalt, centre dashes) and it scrolls, but it is so uniform that it looks like a treadmill. We need **asphalt detail strips** that scroll with the road: stains, cracks, patches, manholes, tyre marks and a little roadside grass.

Style: the same cozy, detailed, pixel-art-ready painting as the attached pictures (`ref/target_suburb.png`, `ref/target_city.png`, `ref/rural_road_now.png`). No letters, no numbers, no vehicles, no people, no lane lines, no centre dashes.

## Files to make (9), all in `codex/`, each exactly 1672 x 101 px, opaque RGB PNG

| town | base asphalt colour | files |
| --- | --- | --- |
| countryside | `#62557b` | `codex/rural_a.png`, `codex/rural_b.png`, `codex/rural_c.png` |
| suburb | `#735d7b` | `codex/suburb_a.png`, `codex/suburb_b.png`, `codex/suburb_c.png` |
| city | `#41445a` | `codex/city_a.png`, `codex/city_b.png`, `codex/city_c.png` |

Each strip is **only the asphalt band** of a two-lane road seen from the side-scroller camera (very shallow angle). The camera squashes the ground: a round manhole looks like a flat ellipse about 3 times wider than tall. A good way: paint the asphalt from above about 1672 x 320, then squash it vertically to 1672 x 101.

## Layout rules (the game needs these exactly)

- **Base:** the plain asphalt is one flat colour (the hex above), with almost no noise or grain. The detail sits on top of it. At least 60% of every strip stays plain base.
- **Keep plain:** y = 40 to 60 (the game draws its centre dashes there), and the left 40 px and right 40 px (so strips join in any order).
- **Upper lane:** y = 4 to 39. **Lower lane:** y = 61 to 96. Tyre marks run along the lanes.
- **Top edge y 0–3 and bottom edge y 97–100:** plain base, except small grass/weed tufts that sprout from the road edge (a few, 10–30 px wide).
- **Count:** 4 to 7 features per strip, of mixed sizes. Strip `a` is quiet (small things), `b` is medium, `c` has one bigger landmark. The three strips of a town must look like the same road.
- **Colours:** detail uses muted shades of the same base (a little darker or lighter, same hue). Grass uses soft greens like the reference. No bright colours, no pure black, no white.

## What to paint

- **countryside (`#62557b`):** hairline cracks, an old pothole filled with darker tar, a muddy dirt smear from a tractor tyre, a short tyre track, small gravel scatter, weeds and grass tufts at both edges (more grass than the other towns).
- **suburb (`#735d7b`):** one round manhole cover (about 40 x 13 px after squash), a rectangular patch of newer, slightly darker asphalt, an oil stain under a parking spot, cracks sealed with dark tar lines, a couple of fallen leaves, a little grass in the edge cracks.
- **city (`#41445a`):** manhole covers, a storm-drain grate touching the bottom edge, utility-cut patches (straight-edged rectangles of different asphalt), an oil stain, black skid marks, thin cracks, a tiny weed in an edge crack.

## Finish

- `codex/_check.png`: the 9 strips stacked (3 per town), 8 px magenta gaps between them.
- `codex/DONE.txt`: list each file with its size and one line on what is in it. Also say if any rule above could not be kept.
