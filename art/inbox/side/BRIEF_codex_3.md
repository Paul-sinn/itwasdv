# Batch 3 — fill the gaps (found when the v1 layers were stacked into a game screen)

Stacking `v1_sky + v1_mountain + v1_far + v1_row_N + v1_road + truck + v1_front_N` leaves two empty holes where the sky shows through:
(1) behind and between the houses, from the bottom of the far strip down to the sidewalk; (2) between the bottom edge of the road and the foreground fence.
Make these, same rules/scale/frame (1672x941, real alpha, loopable left/right), for each village:

| File | What |
|---|---|
| `v1_mid.png`, `v2_mid.png`, `v3_mid.png` | A filler layer that sits between the far strip and the house row: v1 = rolling meadow with hedges, bushes and a few garden trees; v2 = back gardens, hedges and low rooftops/backs of buildings; v3 = grassy dune slope with low pines and a strip of beach. **Opaque from the far strip's baseline all the way down to the top of the road** (it is mostly hidden by the house row, visible only in the gaps between and above houses), transparent above. No houses with doors (so it never looks like a delivery target) |
| `v1_front_1.png`, `v1_front_2.png` (redo), and the same for v2/v3 fronts | Same content, but the grass must be **opaque from the very bottom edge of the road (same y as the bottom of `v1_road.png` placed with its top at y=645) down to the bottom of the frame**; fence/walls/flowers stand in that grass and may rise above it. Keep left/right ends matching |

Overwrite the old front files. Append to `src/README.md`. Check by stacking the layers yourself (sky, mountain/sea, far, mid, row, road at y=645, front) and confirm no sky is visible below the far strip's baseline; save those three stacked previews as `src/_stack_v1.png`, `_stack_v2.png`, `_stack_v3.png`.
