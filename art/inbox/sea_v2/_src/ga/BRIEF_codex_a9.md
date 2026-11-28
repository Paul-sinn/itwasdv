# Batch A9 (path GA): seaside fishing village, side view (use your best image generation model)

We are remaking the seaside fishing-village scene of our side-scrolling delivery game. Use the same cozy, detailed, pixel-art-ready painting style, palette and drawing scale as the attached pictures:
- `ref/now_row_market.png`: today's seafood-stall house row, 1672 x 941 frame
- `ref/now_far.png`: today's breakwater/lighthouse layer
- `ref/target_coast.png`: the coast goal picture

Everything is later shrunk by 0.2871 (1672 → 480) and drawn as layers, so **keep the exact frame positions below**. No letters, no numbers, no text anywhere, no vehicles on land, no people.

## Files (all in `codex/`)

1. **`sea.png`** (1672 x 941, real alpha)
   - Open calm sea, seen from the side.
   - **Opaque from the horizon at y = 167 down to y = 383**, with a perfectly straight single horizon line at y = 167. Transparent above y = 167 and below y = 383.
   - Gentle wave highlight streaks, no boats, no birds, no islands.
   - The left and right edges must join seamlessly when the image is repeated sideways.
2. **`far.png`** (1672 x 941, real alpha)
   - A long harbour breakwater (grey stone wall with a few concrete tetrapods) running across the whole width along the far side of the village, its top at about y = 300 and its bottom at y = 383.
   - One red-and-white lighthouse standing on the breakwater around x = 1150. It is about 130 px tall and may rise above y = 300.
   - Transparent elsewhere. The left and right edges must join when repeated.
3. **`row_market.png`** (1672 x 941, real alpha) — the house row in front of the sea:
   - A small Korean harbour fish market (어판장) shed in the middle: open front with a blue-and-white awning, fish on ice in crates, stacked styrofoam ice boxes.
   - **The delivery spot must be obvious:** one clear wooden front door on the market with a big blue ice box right next to it, at about x = 830.
   - A whitewashed cottage with a blue tile roof on each side.
   - Low stone wall ends at the left and right edges, cut the same way as today's rows, so the rows join.
   - **The sidewalk baseline (bottom of walls and doors) is exactly y = 648.** The tallest roof top is no higher than y = 160.
   - Transparent sky everywhere above the buildings.
4. **`boat.png`** (about 150 x 90, real alpha): one small Korean fishing boat in side view, white hull with a blue stripe, small cabin, a flag. The waterline is a flat bottom edge, so it can bob on the sea.
5. **`gull_1.png`, `gull_2.png`** (about 45 x 40 each, real alpha): the same seagull flying sideways, wings up (`_1`) and wings down (`_2`).
6. **`_check.png`**: sea, far, row_market stacked in that order on a light blue sky, with the boat on the sea and both gulls in the sky.
7. **`DONE.txt`**: each file with its size and one line on what is in it. Say if any rule could not be kept.
