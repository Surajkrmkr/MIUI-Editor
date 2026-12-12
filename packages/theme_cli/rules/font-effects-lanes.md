# Clock textures and effects per profile

Applies to new batches; themes already built stay as they are.
A lane is exclusive: never use another profile's texture or effect on clock digits (time PNGs).
Samples: font-sheets/effects-lanes.jpg

## When to use
- Optional. Most themes keep plain solid or two-tone digits, which every profile may use.
- Use an item only when the wallpaper calls for it and the preview looks clearly better with it.
- At most 1 theme in 4 per batch, never two in a row. A profile may use none in a batch.
- One per theme: a texture OR the effect, not both.

## Lanes

| Profile | Signature effect | Textures (`surfaceTexture`) | Suits these wallpapers | Skip on |
|---|---|---|---|---|
| piyush | Frosted glass | grain, marble, concrete, brushedMetal | Glass: dark calm photos, water, snow. Marble: still life, food. Concrete: architecture, street. Brushed: night city, vehicles. Grain: film, desert | Busy art behind the digits |
| risecraft | Soft lift shadow | paper, linen, wood, terrazzo | Paper cut and origami: paper. Wool and embroidery: linen. Wood craft: wood. Clay, mosaic, candy: terrazzo | Glass and porcelain art (stay plain) |
| abhishek | Sticker outline with offset shadow | halftone, stripes, grid | Comic and riso: halftone. Mid century poster: stripes. Isometric: grid. Sticker: doodle, flat vector | Watercolor, ink wash |
| rajat | Glossy gradient | glitter | Gradient: plush, sporty, dreamy 3D. Glitter: festive and glowing 3D | Pale scenes |
| suraj | Lean | dots | Bold pop and street art | Calm scenes |
| subhangi | Hollow outline | waves | Elegant, floral, open sky | Busy or dark backgrounds |
| annapurna | Warm glow | none | Festival lights, night, candles | Daylight art |

Not assigned: carbonFiber, topographic (tech look), leather. Leave them unused until the designer assigns them.
suraj, subhangi and annapurna are provisional, like their fonts.

## Recipes (theme-cli element fields, on hourClock and minClock)

- Texture: `surfaceTexture`, `textureOpacity` 0.85 (1.0 for glitter, dots, waves), `textureScale` 1.0 (1.8 for glitter, dots). Needs bold digits and a mid or dark fill; it vanishes on thin or pale digits. grain and concrete are subtle.
- Frosted glass: `isWallpaperGlass` true, `glassEdgeLight` true, `glassRim` 0.45, `color` "#F5FFFFFF".
- Soft lift shadow: a copy of both clocks listed first (`instanceId` "shadow", dy +5, `blurRadius` 3, dark colour at alpha 8C), then the real clocks in cream.
- Sticker: copy listed first (`instanceId` "shadow", dx and dy +3, dark fill and stroke); real clocks cream with `strokeWidth` 2.5, dark `strokeColor`.
- Glossy gradient: `useSeparateColors` false, `color` light, `colorSecondary` deep, `gradStartAlign` "Alignment.topCenter", `gradEndAlign` "Alignment.bottomCenter", `strokeWidth` 0.8 white.
- Lean: `angle` -8.
- Hollow outline: digit colours "#00FFFFFF", `strokeWidth` 0.45, `strokeColor` and `strokeColorDigit1/2` a deep wallpaper colour.
- Warm glow: clocks in amber with `blurRadius` 7, then a second pair (`instanceId` "top") in cream on top.

Textures render on clock digits and containers only, not on date or widget text.
