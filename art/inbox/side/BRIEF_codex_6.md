# Batch 6 — three background fixes (use your best image generation model, attach the style reference)

Rules, frame (1672x941, real alpha), drawing scale and layer positions: `BRIEF_codex.md`. Style reference: `itwasdv-merge/art/style/target_side_village1.png`. Save into `itwasdv-merge/art/inbox/side/src/`. No git. No text.

1. `src/gap_mid_to_v2.png` and `src/gap_mid_from_v2.png` — ground transition pair for village 2, exactly like the sea pair in `BRIEF_codex_5.md` (look at `src/gap_mid_to_sea.png`, `src/v1_mid.png`, `src/v2_mid.png` first):
   - to_v2: left edge exactly like `v1_mid.png` (green meadow), right edge exactly like `v2_mid.png` (its hedge line, same height and colour); in between the hedge starts low and scattered and grows into the full hedge.
   - from_v2: left = `v2_mid.png`, right = `v1_mid.png`, drawn with different details (not a flip).
   - Same opaque area (from the far baseline down to the road top), no houses.
   - Check the joins `v1_mid | to_v2 | v2_mid | from_v2 | v1_mid` side by side for vertical seams; save the check as `src/_stack_mid_v2.png`.
2. Redo `src/v1_front_2.png` (keep the old one as `unused/v1_front_2_striped.png`): its grass is drawn as vertical stripes, unlike `src/v1_front_1.png` and `src/gap_front_1.png`. Redraw it with the same grass texture and colour as `v1_front_1.png` (soft tufts, no vertical stripes), keeping its content idea (wooden fence sections with mossy stone wall pieces and wildflowers), opaque grass from the road's bottom edge to the frame bottom, left/right ends matching the other fronts (grass + flowers, no post cut in half).

Append to `src/README.md`, look at each result yourself, regenerate rule-breakers, then say DONE.
