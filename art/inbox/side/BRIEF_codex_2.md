# Side-scroller art brief (Codex) — batch 2 = village 2 and village 3

Batch 1 (in `src/`) came out right. Follow EXACTLY the same rules, frame layout, drawing scale and file conventions as
`BRIEF_codex.md` and your own `src/v1_*.png` results (1672x941 frames with real alpha, each layer at the same vertical
position as its v1 counterpart, row pieces one screen wide whose two ends match, loopable far layers, no text or letters —
shop signs must be pictures/symbols only, no writing). Style reference: `itwasdv-merge/art/style/target_side_village1.png`
plus your `src/v1_row_1.png`. Save into `itwasdv-merge/art/inbox/side/src/`. No git.

## Village 2 — small-town shopping street (읍내 상점가)
| File | What |
|---|---|
| `v2_far.png` | Layer 3: far strip — a few more rooftops, a water tower or church spire, trees |
| `v2_row_1.png` … `v2_row_5.png` | Layer 4 pieces. Cozy old small-town shops packed close together: corner grocery with crates of fruit, bakery with bread in the window and a striped awning, flower shop with buckets of flowers outside, small cafe with two outdoor tables, bus stop shelter with a bench. Also: vending machine, street lamp, barber pole, parked scooter, potted plants, a noticeboard (blank). **Both ends of every piece = the same low brick planter wall with flowers** at the same height. Same sidewalk strip at the bottom as v1 |
| `v2_front_1.png`, `v2_front_2.png` | Layer 5 foreground: low hedge, street planters, a bench back, bollards, flowers |
| `v2_shopkeeper.png`, `v2_bird.png` | Small sprites: shopkeeper sweeping with a broom; a sparrow/pigeon standing |

## Village 3 — seaside fishing village (바닷가 어촌)
| File | What |
|---|---|
| `v3_sea.png` | Layer 2 replacement (instead of mountains): calm blue sea to the horizon with a low distant headland and a tiny island, a couple of far fishing boats. Same band position as `v1_mountain.png`, transparent above the horizon/headland line, loopable |
| `v3_far.png` | Layer 3: small harbor seen far away — breakwater, a white lighthouse with red top, moored boats, seagulls as tiny shapes |
| `v3_row_1.png` … `v3_row_5.png` | Layer 4 pieces. Low seaside cottages with blue or grey roofs and whitewashed walls close together, fishing nets hung to dry, stacked crab pots and buoys, a small boat pulled up on a slipway, dried fish racks, a tiny seafood stall, pine trees bent by wind, hydrangeas. **Both ends of every piece = the same low sea wall of round stones with a buoy** at the same height. Same sidewalk strip at the bottom |
| `v3_front_1.png`, `v3_front_2.png` | Layer 5 foreground: low rope-and-post fence, beach grass, shells, a coil of rope, small rocks |
| `v3_gull.png`, `v3_fisher.png` | Small sprites: seagull standing; old fisherman mending a net, sitting on a crate |

## Transition props (shared, real alpha, same scale)
| File | What |
|---|---|
| `sign_village.png` | A roadside village name sign on two posts, **blank board** (text added by the game), about 1.3x the truck's height |
| `tunnel.png` | A short stone tunnel/overpass portal seen from the side that can cover the whole screen height as it passes: grassy hill with a stone-arch tunnel the road goes through. One screen wide, opaque in the middle, both edges transparent irregular hill slopes |
| `bridge.png` | Alternative: a stone-arch railway bridge crossing over the road, pillars both sides, one screen wide |

Finish as before: append to `src/README.md`, check each image yourself, regenerate rule-breakers, report.
