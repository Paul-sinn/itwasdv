# Batch 12 — world map (use your best image generation model)

A map screen where the player picks a district. Same cozy, detailed, pixel-art-ready painting style and palette as our side-view goal pictures (`src/target_side_suburb_a.png`, `src/target_side_city.png`, `src/target_side_coast.png`). No letters or numbers anywhere.

## Step 1 — the map: `src/target_world_map.png` (1672x941)
Bird's-eye illustrated map of one region, like a hand-drawn tourist map / RPG overworld:
- lower-left: **countryside** (rice fields, farmhouses, small village, dirt roads)
- centre: **residential suburb** (rows of houses with coloured roofs, small park, school)
- upper-right: **city downtown** (tall buildings, river with a bridge)
- one road winds from countryside through the suburb to the city
- edges: sea with a coast road on one side, desert mesa far corner, snowy mountains at the top — partly covered by soft clouds (unexplored)
- leave three calm, uncluttered round spots (about 150 px across) over countryside, suburb and city where a round seal will sit, plus one cloud-covered spot beyond the city
- daytime, bright, no UI, no text, no truck

## Step 2 — seals, each its own file, 512x512, real alpha, centred round stamp / wax-seal look with a thick rim, one simple icon inside, readable when shrunk to 32 px
`src/seal_rural.png` (farmhouse + rice stalk, green), `src/seal_suburb.png` (house with red roof, orange), `src/seal_downtown.png` (skyscrapers, blue), `src/seal_locked.png` (grey seal with a padlock), `src/seal_unknown.png` (dark seal with a cloud), `src/seal_here.png` (small delivery-truck pin marker to sit above a seal)

## Finish
`src/_map_check.png`: the map with the seals placed at ~150 px on their spots (suburb and city shown locked). Then write `src/DONE_12.txt` listing the files.
