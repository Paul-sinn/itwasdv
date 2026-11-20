# Batch 5 — ground colour transition pieces for entering/leaving the seaside village

Problem: `v1_mid.png` (green meadow, used behind village 1/2 and the gap pieces) and `v3_mid.png` (sandy grass with a beach strip) have different ground colours, so a vertical seam shows where village 3 starts.
Make two transition "mid" layers, same frame (1672x941, real alpha), same vertical position and same opaque area as `v1_mid.png` (opaque from the far baseline down to the road top):

- `src/gap_mid_to_sea.png`: the **left edge must look exactly like `v1_mid.png`'s ground** (same green meadow, same horizon height) and the **right edge exactly like `v3_mid.png`'s ground** (same sandy grass, beach strip, same height). In between, the meadow changes gradually to the right: grass gets drier and paler, patches of sand appear, beach grass tufts, a few low wind-bent pines near the right side. No houses, no walls.
- `src/gap_mid_from_sea.png`: the mirror idea — **left edge = `v3_mid.png`'s ground, right edge = `v1_mid.png`'s ground**, sand fading back into green meadow with wildflowers. (Do not simply flip the first one; draw different details.)

Check by placing them side by side yourself: `v1_mid | gap_mid_to_sea | v3_mid | gap_mid_from_sea | v1_mid` and confirm there is no visible vertical seam at the four joins (fix colours/heights at the edges if there is). Save that check as `src/_stack_mid_transition.png`. Append to `src/README.md`. No git, no text.
Also finish anything still missing from BRIEF_codex_4.md (caps, sign_green, posters).
