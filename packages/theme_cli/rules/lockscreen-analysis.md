# Second lockscreen analysis (mtzfile.pw), 2026-12-09 — evidence for Rules v2

## Correction to the first analysis
The first analysis said the first preview picture of every theme is its lockscreen. That is wrong for many authors.
- Entries named "... Icon Pack" and most Joy Song themes show the stock MIUI lockscreen (small "2:36" top-left, weather at right). They only change icons and the home screen.
- Real lockscreen designs sit in entries named "MTZ File & MTZ Theme" (4 previews: lockscreen, home, drawer, recents). Only those were counted below.

## What was looked at
About 85 theme lockscreens by: Evanc (26), Joy Song (1 real lockscreen), Oujian (6), Wuli (9), moscreen (5), Brisk (5), Geometry (15), Anay (8), Flies_SY (6), Desity (11), Popular machine (4). Shichuanghulian lists wallpapers, not themes, on its first page. Preview pictures only; no element or font names exist on the pages. The site started returning 522 after many fast requests, so the crawl was stopped there.

## The pattern of the best group (Evanc, Geometry, Anay, Brisk, Flies_SY, Desity)
About 50 of 85 share one recipe. This is the "level" to match:
1. **Giant condensed digits**, hairline to light weight, 55 to 70 percent of the screen height, filling the full width as one line (02:36 or 0236) or stacked (02 over 36) on one side. No cards behind them.
2. **Translucent or frosted digits** (white at 30 to 60 percent, glass edge, or a thin outline). Rarely solid. Contrast is deliberately low and still readable because the digits are huge.
3. **Depth**: the subject (animal, person, lighthouse, figure) is cut out and drawn over the digits in about one theme in three (Evanc Shiba, Cat Glow, Fawn, Snowjump, Drummer, Cat Paws, Santa; Anay Giant Stone, Chimney Santa; Geometry Selfie animals). 60 percent or more of every digit stays visible.
4. **Date is tiny**: one line at the very top, often spread to both edges ("Sunday ........ 23 Aug 2026") or a vertical stack beside stacked digits. Often with a small emoji or short phrase.
5. **Almost nothing else**: one small ring gauge showing battery percent (and sometimes one more reading: AQI, day percent), bottom right, plus two corner shortcuts at the bottom (camera right, phone or one app left) and a thin white swipe line.
6. **Optional glass cards** (notification, music) only on a few Evanc themes, low and translucent, never opaque.
7. **One or two colours** taken from the artwork. The digits are white, cream or one accent.

## The other groups
| Group | Seen | Verdict for us |
|---|---|---|
| Bento / sticker cartoon cards (moscreen Joyful Ease, Cat Couplet; Wuli Mimic Glass Wind, Geometric Color) | 6 of 85 | Cards are drawn artwork (to-do, steps, drink water). Not buildable; skip |
| Small clock in a corner with doodle art (Wuli, Oujian Pink Milk Bottle, Born in the sun) | 8 of 85 | Works for cute illustration only; keep as a minor archetype |
| Analog dial | 3 of 85 (Oujian Texture Recall from 2021, Brisk Simple dial clock as a tech ring, Luohong earlier) | Rare and dated. Do not use |
| Framed digits (Oujian Golden Season) | 2 of 85 | Dated. Do not use |
| Anime portrait with centred thin clock and chat-bubble cards (Flies_SY, Desity) | 10 of 85 | Needs artwork-drawn frames; skip |

## Why an early attempt looked amateur
- Small opaque digits with a card row under them (we filled the screen with widgets; they leave it empty).
- An analog dial (the best group never uses one).
- A gauge drawn next to a separate battery text (a gauge set already shows the percentage inside the ring).
- No depth, although the lighthouse and the skater were ideal subjects.

## Build facts learned (CLI)
- Clocks are sized with `scale` (4.0 gives a 120-unit-wide pair of digits), not `fontSize`. Text elements use `fontSize` in canvas units (9 to 14 for the tiny date). Shapes, gauges and icons use screen pixels (units times 3.9).
- Clock colour: set `useSeparateColors` with `colorDigit1` and `colorDigit2`. A frosted look comes from `isWallpaperGlass` with `glassEdgeLight` and an alpha colour in `color`.
- A gauge set with `gaugeItems: "battery"` draws the ring and the percentage together; 1 to 6 sources are allowed (battery, todayLeft, hoursLeft, weekLeft, monthLeft, yearLeft, temperature, aqi, humidity, alarm, notifications, seconds, steps).
- Depth: the CLI does not make the cutout. `scripts/make_depth.py <wallpaper> <out.png>` runs the editor's own isnet model through onnxruntime (a venv outside the project). The PNG goes to `<assetsDir>/depth/depthLayer.png`, where `assetsDir` is a copy of `Sample2/lockscreen/advance`; the element is `{"type":"depthLayer","width":W,"height":H,"path":""}` after the clocks.
