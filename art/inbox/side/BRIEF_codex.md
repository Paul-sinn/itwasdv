# Side-scroller art brief (Codex) — rural map, batch 1 = village 1 + vehicles

Goal picture (style, colors, composition): `itwasdv-merge/art/style/target_side_village1.png` (1672x941).
The game canvas is 480x270, so 1 game pixel = about 3.48 px of the goal picture. Keep that same drawing scale in every image
(same house size, same line thickness as the goal picture) so everything can later be shrunk by the same factor.

Save everything under `itwasdv-merge/art/inbox/side/src/`. Do not touch any other folder. No git.
Use the goal picture as the attached style reference for every generation. Pixel art, same style and colors. No text, no letters.

Every layer must have a TRANSPARENT background outside its own content (real alpha if your image tool supports it;
otherwise fill the empty area with flat pure magenta #FF00FF and nothing else magenta in the picture).
Parallax layers scroll sideways, so NO layer may contain things that belong to another layer, and nothing may be cut off
by a big foreground object (no giant tree covering a corner, no truck, no road in the house-row pieces).

## A. Village 1 (cherry blossom lane) layers

| File | What | Notes |
|---|---|---|
| `v1_sky.png` | Layer 1: blue sky with soft pink-white clouds only | Opaque. Wide. Left and right edges must match so it can loop |
| `v1_mountain.png` | Layer 2: green mountains with a rocky cliff + pine forest line at the bottom | Transparent above the mountain line. Loopable left/right. Content = top ~35% band of a 16:9 frame in the goal picture's position |
| `v1_far.png` | Layer 3: far row of tiny houses, trees, meadow hills | Thin strip, transparent above. Loopable |
| `v1_row_1.png` … `v1_row_5.png` | Layer 4: the house row right behind the road, 5 different pieces, each exactly one screen wide | Flat side view. Each piece: 2–3 orange-roof cottages close together, cherry trees, flower pots, etc. **Both the left end and the right end of every piece must be the same low stone wall with flowers at the same height**, so any piece can follow any other. Bottom edge = a narrow sidewalk/grass strip like in the goal picture. Transparent above the roofs/trees. Piece 1 should be the goal picture's own row (same houses), pieces 2–5 new variations. Spread the "things to look at" across pieces: laundry line, bicycle, red mailbox, wisteria, well, bench, vegetable patch, dog house |
| `v1_front_1.png`, `v1_front_2.png` | Layer 5: foreground strip in front of the road: low wooden fence, stone wall pieces, wildflowers, grass | One screen wide each, transparent above. Left/right ends match (grass + flowers, no fence post cut in half) |
| `v1_road.png` | The road alone: two-lane asphalt, dashed center line, thin curb/sidewalk line on top, grass edge at the bottom | One screen wide, loopable, opaque. No vehicles |
| `v1_cat.png`, `v1_villager.png`, `v1_laundry.png` | Small separate sprites: sitting cat, villager with straw hat watering flowers, laundry on a line between two poles | Transparent background. Same drawing scale. Do NOT draw these inside the row pieces (they will be animated separately) — keep a free bit of stone wall top / garden path / empty gap in some pieces where they can be placed |

## B. Vehicles (flat side view, facing right, transparent background, same drawing scale: our truck is about 254x150 px here = 73x43 game px)

| File | What |
|---|---|
| `truck_a.png` … `truck_d.png` | 4 candidates for the player's small box delivery truck, side view, driving right. Cream/white cargo box with a **large empty flat area on the box side** (a company logo is added later — draw no logo, no text). Cozy, slightly cute proportions. Vary: cab shape (kei truck / small van-truck / rounded retro), box height, wheel size. Driver may be visible. No smoke, no shadow |
| `rival_truck.png` | A rival delivery truck, same size, clearly different color (e.g. teal or mustard box), empty box side |
| `bicycle.png` | Villager riding a bicycle, side view, facing right |
| `cultivator.png` | Korean farm cultivator (gyeong-un-gi: two-wheel walking tractor pulling a small cart, farmer sitting on the cart), facing right |

## Finish
Write `itwasdv-merge/art/inbox/side/src/README.md`: one line per file (size, transparent or magenta, anything that came out wrong).
Then look at each result yourself and regenerate the ones that break a rule above (wrong layer content, text, cut-off objects,
ends that do not match). Report the list when done.
