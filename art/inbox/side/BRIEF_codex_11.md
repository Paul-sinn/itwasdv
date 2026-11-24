# Batch 11 — three new long-haul regions (use your best image generation model)

Our truck sometimes takes a long-haul job. The 1-hour job uses the existing highway map (`h1_*`). We need three more regions, each its own map, same side-view composition as the highway (`src/target_side_highway_a.png` is the layout reference: same camera, same road position and width, same truck size, daytime, cozy detailed pixel-art-ready painting, no letters anywhere).

## Step 1 — goal pictures first (1672x941, full scene with our truck on the road), stop and save them before doing layers
| File | Region | Mood |
|---|---|---|
| `src/target_side_coast.png` | **Coastal road** (2-hour job) | road along a sea cliff: turquoise sea with small boats and a lighthouse far away, white guard stones / low sea wall right behind the road, palm or pine trees, seagulls, small fishing village on the far headland, bright summer noon |
| `src/target_side_desert.png` | **Desert** (3-hour job) | straight road through red-orange desert: mesas and buttes far away, cacti, tumbleweed, wooden telegraph poles, a lonely diner / gas pump shack, wind turbines far away, warm late-afternoon light, big sky |
| `src/target_side_snow.png` | **Snowy mountain pass** (4-hour job) | road over a high pass: snow-covered peaks, dark pine forest with snow, snow poles and a metal avalanche barrier behind the road, a wooden lodge with smoking chimney, frozen lake far below, crisp blue winter light |

## Step 2 — layers for each region, exactly the same list and rules as the highway in `BRIEF_codex_8.md` section B (frame 1672x941, real alpha, loopable where said, ends of row pieces match, nothing from another layer)
Prefixes: coast `c1`, desert `x1`, snow `n1`. For each: `<p>_sky`, `<p>_mountain`, `<p>_far`, `<p>_mid`, `<p>_row_1` … `<p>_row_4` (the continuous element right behind the road: coast = low sea wall, desert = telegraph poles + wire fence, snow = avalanche barrier + snow poles; same height across the width so pieces join), `<p>_stop_1` and `<p>_stop_2` (a place where the truck stops to unload: coast = harbour fish market / seaside motel, desert = diner with gas pump / roadside trading post, snow = mountain lodge / ski-rental cabin), `<p>_front_1`, `<p>_front_2`, `<p>_road` (same position as `v1_road.png`; coast = light asphalt, desert = sun-bleached asphalt with sand at the edges, snow = dark wet asphalt with snow banks).
No depot / gas pieces needed (jobs start and end at the home depot).

## Finish
Per region one stack check (`src/_stack_c1.png` …: sky, mountain, far, mid, row_1, road, front_1) and one join check (`src/_join_c1.png`: row_1|row_2|stop_1|row_3|stop_2|row_4). Then write `src/DONE_11.txt` listing the files.
