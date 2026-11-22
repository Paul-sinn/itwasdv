# Batch 10 — downtown ("city") neighbourhood for the suburb route (use your best image generation model)

This is the second neighbourhood of the same route as the suburb (`s1`): the truck drives suburb → park gap → downtown → park gap → suburb. Same pixel-art style, drawing scale, frame (1672x941, real alpha), layer positions, road position and sidewalk height as the `s1_*` files (open `src/s1_sky.png`, `s1_mountain.png`, `s1_far.png`, `s1_mid.png`, `s1_row_1.png`, `s1_front_1.png`, `s1_road.png`, `sgap_row_1.png` first and match them; style reference to attach: `src/target_side_suburb_a.png`). No truck, no vehicles on the road, no text or letters (symbols and blank signs only). Save into `itwasdv-merge/art/inbox/side/src/`. No git. Do not stop to ask.

0. `target_side_city.png` — one finished goal scene first (with our cream box truck at the left third on the lower lane, like the suburb goal picture): a cozy American downtown main street. Then make the layers from it.
| File | What |
|---|---|
| `d1_sky.png` | sky + clouds, same blue as `s1_sky.png` (they cross-fade), loopable |
| `d1_mountain.png` | far skyline: glass office towers and mid-rise blocks in hazy blue, a few cranes, loopable, transparent above |
| `d1_far.png` | nearer rooftops: water tanks, billboards without text, fire escapes, trees; loopable strip |
| `d1_mid.png` | back of the block: brick walls, side alleys, parked delivery vans, opaque from the far baseline to the road top, loopable |
| `d1_row_1.png` … `d1_row_5.png` | street row, one screen wide, buildings wall to wall (4–5 per piece, 3–5 storeys, cut off by the frame top is NOT allowed — keep roofs inside the same height band as the suburb houses' roofs plus about 40%): brick shops with striped awnings, a diner, café with outdoor tables, bakery, bookstore, barber pole, flower shop, pharmacy (cross symbol), small apartment entrance with steps, corner bank with columns, cinema marquee without letters. Every building has a clear street door on the sidewalk. Street furniture: lamp posts, hydrants, mailboxes, bike racks, street trees in grates, bus stop, newspaper boxes. Both ends of every piece = a narrow plain sidewalk strip (same as the suburb row ends) so pieces join each other and the `sgap_row_*` pieces |
| `d1_front_1.png`, `d1_front_2.png` | foreground under the road: wide city sidewalk with planters, benches, bollards, parking meters, a manhole; must stay below the road bottom edge; ends match `s1_front_1.png` |
| `d1_road.png` | road alone, same position as `s1_road.png`, darker city asphalt, a crosswalk-free loopable piece with painted edge line |
| `sgap_mid_to_d1.png`, `sgap_mid_from_d1.png` | ground transition pair like the rural `gap_mid_to_v2` / `gap_mid_from_v2`: left edge exactly `s1_mid.png`, right edge exactly `d1_mid.png` (and the reverse, drawn differently, not a flip) |
| `d_depot_row.png` | city parcel hub: brick warehouse with ONE open roller shutter in the middle (boxes, pallet jack inside), loading bay, box-symbol sign; ends = plain sidewalk |
| `d_gas_row.png` | city gas station squeezed between buildings: canopy, two pumps close to the road, drop-symbol sign; ends = plain sidewalk |

Finish: `src/_stack_d1.png` (sky, mountain, far, mid, row_1, road, front_1) and `src/_join_d1.png` (s1_row_1|sgap_row_1|d1_row_1|d1_row_2|d_depot_row|d_gas_row|d1_row_3|sgap_row_2|s1_row_2). Look at them yourself: fix seams, half buildings, text, anything covering the road. Append one line per file to `src/README.md`, then say DONE.
