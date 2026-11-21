# Batch 8 — layers for two new maps (use your best image generation model, attach the goal picture of that map as style reference)

Rules, frame size (1672x941, real alpha), drawing scale, layer positions, road position and "nothing from another layer" rule: exactly as in `BRIEF_codex.md` and as you did for village 1 (look at `src/v1_sky.png`, `v1_mountain.png`, `v1_far.png`, `v1_mid.png`, `v1_row_1.png`, `v1_front_1.png`, `v1_road.png`, `gap_row_1.png`, `depot_row.png`, `gas_row.png` first and match their sizes, baselines and transparent areas). No truck, no vehicles on the road, no text (symbols only). Save into `itwasdv-merge/art/inbox/side/src/`. No git.

## A. Suburb (goal picture `src/target_side_suburb_a.png`) — prefix `s1`
| File | What |
|---|---|
| `s1_sky.png` | sky + clouds only, loopable |
| `s1_mountain.png` | far hills with water tower, loopable, transparent above |
| `s1_far.png` | far stacked rooftops + trees strip, loopable |
| `s1_mid.png` | ground between far layer and house row: lawns / back-yard hedges, opaque from far baseline to road top, loopable |
| `s1_row_1.png` … `s1_row_5.png` | house row pieces, one screen wide each: 3 American single-family houses side by side (clapboard, porches, garages + driveways, picket fences, mailboxes, lawns, street trees). Piece 1 = the goal picture's row. Both ends of every piece = the same plain lawn + sidewalk (no half house, no half tree) so any piece follows any other. Each house has a clear front door reachable from the sidewalk. Variety: basketball hoop, parked SUV, hydrant, trash bins, flag-less porch swing, kids' bike, lemonade stand, garden gnome |
| `s1_front_1.png`, `s1_front_2.png` | foreground under the road: sidewalk + lawn strip + hedges + flowers, bicycle / sign post (no letters). Must stay below the road bottom edge. Ends match |
| `s1_road.png` | road alone, same position and lanes as `v1_road.png`, concrete curb instead of grass edge, loopable |
| `sgap_row_1.png`, `sgap_row_2.png` | between-neighbourhood pieces without houses: a small park with trees and a bench / a row of street trees with a bus stop shelter. Ends = plain lawn + sidewalk |
| `s_depot_row.png` | suburban parcel depot: low brick warehouse with ONE open roller shutter in the middle showing boxes and a hand truck, loading dock, box-symbol sign. Ends = lawn + sidewalk |
| `s_gas_row.png` | small suburban gas station: canopy, two pumps close to the road, small shop, tyre stack, drop-symbol sign. Ends = lawn + sidewalk |

## B. Highway (goal picture `src/target_side_highway_a.png`; rest stop from `target_side_highway_b.png` but in DAYTIME light) — prefix `h1`
| File | What |
|---|---|
| `h1_sky.png`, `h1_mountain.png`, `h1_far.png` | sky / layered blue-green mountains with pylons / far villages + river strip. Loopable |
| `h1_mid.png` | rice fields, greenhouses, river bank; opaque from far baseline to road top, loopable |
| `h1_row_1.png` … `h1_row_4.png` | the layer right behind the road: continuous metal guardrail at the same height across the whole width (so pieces join), with shrubs/flowers behind it. Variety behind the rail: green sign gantry (arrows only), a small bridge railing over a stream, noise-barrier panels, a row of poplars. No buildings, no doors |
| `h1_stop_1.png` | rest stop (service area building with terrace, vending machines, parked trucks further back), guardrail opens into an entry lane; a clear spot next to the road where our truck stops. Ends = guardrail as in the row pieces |
| `h1_stop_2.png` | roadside logistics warehouse with open dock doors and stacked pallets. Ends = guardrail |
| `h1_front_1.png`, `h1_front_2.png` | grass verge with reflector posts and low shrubs, below the road bottom edge, ends match |
| `h1_road.png` | road alone, same position as `v1_road.png`, slightly lighter expressway asphalt, solid white edge lines, loopable |
| `h_depot_row.png` | logistics hub next to a toll gate: big warehouse with ONE open shutter in the middle, ends = guardrail |
| `h_gas_row.png` | highway fuel canopy with two pumps near the road, ends = guardrail |

## Finish
For each map, paste the layers into one check picture in game order (`src/_stack_s1.png`, `src/_stack_h1.png`: sky, mountain, far, mid, row_1, road, front_1) and one join check (`src/_join_s1.png`: row_1|row_2|sgap_row_1|s_depot_row|s_gas_row|row_3; `src/_join_h1.png`: row_1|stop_1|row_2|h_depot_row|h_gas_row|stop_2). Look at them yourself: fix vertical seams, things cut in half, anything covering the road, text. Append one line per file to `src/README.md`, then say DONE.
