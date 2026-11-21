# Batch 9 — suburb is too empty: redo the house rows (use your best image generation model, attach `src/target_side_suburb_a.png`)

Problem seen in `src/_join_s1.png`: in every `s1_row_*` piece the three houses fill only the middle third; the rest is empty lawn, so the street looks like countryside. The goal is a DENSE American suburb: houses wall to wall.

1. Redo `src/s1_row_1.png` … `s1_row_5.png` (move the old ones to `unused/`): same frame, baseline, sidewalk height and drawing scale as now (house size must NOT shrink), but **5–6 houses per piece spanning the whole width**, only a narrow side yard / driveway / fence / tree between houses. Left and right ends: a narrow strip (about 3% of the width) of plain lawn + sidewalk so pieces still join; no half house. Every house keeps a clear front door on the sidewalk. Vary house colours, roof shapes, porches, garages, cars, hoops, mailboxes, hydrants, bins, trees between pieces.
2. Redo `src/s1_mid.png`: instead of an empty meadow, the area behind the row shows back yards, hedges, fences and the next street's rooftops and trees (smaller, slightly hazier), opaque from the far baseline to the road top, loopable.
3. Rebuild `src/_stack_s1.png` and `src/_join_s1.png` (row_1|row_2|sgap_row_1|s_depot_row|s_gas_row|row_3) and check seams yourself. Append to `src/README.md`, then say DONE.
