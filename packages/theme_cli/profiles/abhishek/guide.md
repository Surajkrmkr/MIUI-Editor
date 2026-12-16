# abhishek: illustration and folk, material clocks

Look: flat poster, bold, printed, graphic. This guide replaces the generic clock, widget and shortcut rules for this profile. Lane data is in profile.json and rules/font-sheets/assignment.json; validate_spec warns on a break. Designer feedback is in lessons.md.

## Material clocks

The digits are custom images painted in the wallpaper's own material. Set `"clockMaterial"` on `hourClock`, `minClock` and `dotClock`: gold, stitch, crayon, comic, felt, retro or custom. Start at scale 2.4, dx -58 / 0 / +58; wide fonts (AlfaSlabOne, Shrikhand) scale 1.95 to 2.0, dx -60 / 0 / +60. Check the colon does not touch the digits.

| Style  | Look                                                          | Wallpaper art it suits          | Clock font             |
| ------ | ------------------------------------------------------------- | ------------------------------- | ---------------------- |
| gold   | polished gold with glints                                     | gold line art on dark           | DMSerifDisplay-Regular |
| stitch | embroidery threads, gold border, running stitches, knot colon | embroidery, otomi, folk textile | AlfaSlabOne-Regular    |
| crayon | scribble fill, green outline, white sticker edge              | crayon, children's drawing      | Chewy-Regular          |
| comic  | 3D sides, black outline, halftone dots                        | comic, pop art                  | Shrikhand-Regular      |
| felt   | plush with fibres, soft shadow                                | pastel, soft cute animals       | Chewy-Regular          |
| retro  | four stacked colour layers                                    | mid century poster              | Shrikhand-Regular      |

- Colours come from the wallpaper; light digits on a light wallpaper need a darker shade or shadow. `materialColor` replaces a material's main colour so themes sharing a material do not share colours.
- The clock sits in the calm top area. The date must not cross artwork.
- A material at most 5 times per 25 themes, never on neighbouring themes. A new art style gets a new material.
- Check 12:48, 08:00 and 11:11 as well as 02:36 before building: nothing may clip and the colon must not move.

### Custom mixes (any new art style)

`"clockMaterial": "custom"` and `"materialRecipe": "texture/edge/depth/detail/face,second,line,depthColour"` (colours RRGGBB from the wallpaper).

- texture: flat, gradient, cel, watercolor, ink, gouache, riso, carved, stripes, tiles, crackle, dots
- edge: none, outline, double, sticker, rough
- depth: flat, shadow, offset, extrude, long, glow
- detail: none, inline, stitches, beads, gloss, bevel

Starting points: art nouveau gradient/double/shadow; batik crackle/outline/shadow/beads; cel anime cel/sticker/shadow/gloss; woodcut carved/rough/offset; flat vector flat/none/long; gouache gouache/sticker/shadow; gzhel and watercolor watercolor/none/flat; ink wash ink/rough/flat; isometric gradient/outline/extrude/gloss; linocut carved/outline/offset; madhubani stripes/double/flat/beads; risograph riso/none/offset; warli flat/outline/flat/beads. Local examples, if present (git-ignored): rules/material-samples/.

## Layouts (never the same on neighbouring themes)

Choose from the wallpaper's empty space with list_layouts and apply_layout (ids: one-line-date-above, one-line-date-below, huge-hour-small-minute, centre-stack, stack-left/right, diagonal-steps, poster, split-rule, low-clock, corner-stack). Within the 5 themes that share a material use 5 different layouts; any one layout at most 8 times per 100 themes.
Layouts the recipes do not cover yet: 2 big day name with small time; 11 stack inside a drawn ring; 12 arch (day name over time inside the art's frame). Design these by hand.
Preview every theme: no text may cross the subject, and the date must stay readable.

## Widgets

- Own: poster strip, stamp, price-tag cards. Strips neoBrutal, bracketMono, outlineCapsules, dateStack; tickers odometer, perspectiveFloor; calendars neoBrutalism, editorial, graphPaper, ledger, abstractGeometric, bentoGrid.

## Shortcuts and unlock

- A shortcutSet from Abhishek's own styles (candyCapsule on light art, darkDock on dark art), floating, 3 apps in a vertical stack in a bottom corner. Preview shows a small stack; scale 0.85, dx about +/-108, dy about 185. Check the real build.
- Unlock: swipeUpUnlock with stairSteps or waveNotch.

## Icons

- sunny, burst or blob; effects none or bevel; textures halftone, dots, stripes.
- Optional sticker finish (rules/craft.md "Sticker finish") and halftone, stripes or grid clock textures: comic and riso halftone, mid century stripes, isometric grid. Skip on watercolor and ink wash.
