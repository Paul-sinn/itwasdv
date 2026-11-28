# Batch A7, round 2: bolder road surface strips (use your best image generation model)

Round 1 (`codex/`) followed the layout well, but the strips get shrunk 3.5 times in the game (1672 x 101 becomes 480 x 29). At that size almost every detail disappeared: hairline cracks, small gravel and soft stains blend into the asphalt. Some features also had a faint rectangular tone box around them, which turned into stripes after conversion.

Please paint all 9 again with the same file names, sizes, base colours, layout rules and town themes as `BRIEF_codex_a7.md`, but write them to **`codex2/`**. These changes apply:

## Make every feature read at 1/3.5 size
- **Thickness:** every line is at least 7 px thick (cracks 5–7 px dark lines, tyre/skid marks 7–10 px).
- **Contrast:** dark detail about 35% darker than the base, light detail about 25% lighter, same hue. Each feature gets a crisp darker edge, like the game's pixel art outlines.
- **Edges:** flat colours with hard edges, 3–5 shades per feature. No blur, no soft gradients, no noise.
- **Clean base:** the base around every feature must be exactly the hex colour. No tone boxes around pasted features. Compositing each feature onto a perfectly flat base is fine.
- **Sizes (source px):**

| feature | size |
| --- | --- |
| manhole | 70 x 22 |
| patch rectangles | 120–260 x 25–34 |
| oil stain | 60–120 x 14–22 |
| tyre or skid marks | 150–400 long |
| cracks | 80–220 long, may branch |
| edge grass tufts | 25–45 wide x 14–24 tall |
| leaves | about 14 x 9 |
| gravel stones | 8–10 px |
| storm drain grate | about 110 x 20, touching the bottom edge |

## A little more of it
- 6 to 9 features per strip, spread along the whole length: no stretch longer than about 350 px with nothing in it (the side margins and the middle band still stay plain).
- At least 55% of each strip stays plain base.
- `a`, `b` and `c` should each have at least one feature that is easy to spot while scrolling: a patch, a manhole, a mud smear or a stain.

## Finish
- `codex2/_check.png`: same stack as before.
- `codex2/DONE.txt`: same as before.
