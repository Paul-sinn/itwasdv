# Batch 4 — fixes after the user's review (user answer 13)

Same rules, frame (1672x941, real alpha), drawing scale and layer positions as before. Save into `src/`. No git. No text or letters.

1. **Redo `src/v2_row_2.png`**: the middle building is a black-tile Korean hanok shop — it sticks out. Replace it with an orange-roof European storybook shop like the others (e.g. a small toy shop or tea shop with a picture sign). Keep everything else in the piece (flower shop left, cafe right, cherry trees, brick planter ends at the same height).
2. **Redo `src/v3_mid.png`**: the grassy dunes are too tall and hide the harbor/lighthouse of `v3_far.png`. Make the dunes low and flat (a low grassy slope with a thin strip of beach and a few low pines), so the far harbor, breakwater and lighthouse stay clearly visible above it. Still opaque down to the road top. Then re-save `src/_stack_v3.png` and check the harbor is visible.
3. **New: in-between road pieces (no houses)** — shown for a few seconds between two villages. Layer 4 pieces, one screen wide, same sidewalk/grass strip at the bottom as the village rows:
   - `src/gap_row_1.png`: open meadow with wildflowers, two or three roadside trees, a wooden signpost-less fence
   - `src/gap_row_2.png`: a shady tree-lined stretch (forest edge: trunks, ferns, mushrooms, dappled light), a small stone marker
   - `src/gap_row_3.png`: fields — a vegetable field and a rice paddy with a scarecrow, a utility pole, a small shrine-like stone pile or a bench under one tree
   - **No houses, no doors, no walls.** Both ends of every gap piece = the same plain low grass verge with a few flowers at the same height (so any gap piece joins any other gap piece).
   - `src/gap_front_1.png`: Layer 5 foreground for the gap: plain grass, wildflowers, a few wooden roadside posts, small rocks (opaque grass from the road's bottom edge down, like the other fronts)
4. **New: wall end caps** so a village row can end cleanly into a gap piece (small sprites, real alpha, same scale, drawn to sit on the sidewalk line): `src/v1_cap.png` = end of the low stone wall with a round stone post and flowers; `src/v2_cap.png` = end of the brick planter wall with a corner post and a flower pot; `src/v3_cap.png` = end of the round-stone sea wall with a buoy and beach grass. Each must work on either side (symmetrical).
5. **New: `src/sign_green.png`**: a Korean-style green road sign on a single grey pole (rectangular green board with a thin white border, **completely blank**, the game writes the village name), about 1.3x the truck's height, real alpha.
6. **New: `src/poster_board_blank.png`** is NOT needed. But make two tiny blank poster sprites: `src/poster_small.png` and `src/poster_big.png` (plain cream paper pinned with a red pin, blank — the game puts a logo on it), sized to fit the noticeboard in `v2_row_4.png` (small ≈ a quarter of the board, big ≈ half).

Append to `src/README.md`, check each yourself, report.
