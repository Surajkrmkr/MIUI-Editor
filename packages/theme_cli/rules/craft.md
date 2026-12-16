# Craft notes shared by all profiles

Techniques only. Which ones a profile may use (fonts, widget families, effects, shortcuts) is in its guide and profile.json; where they differ, the profile wins.

## Giant digits

- The reference group (Evanc, Geometry, Anay, Brisk; about 85 lockscreens, see lockscreen-analysis.md) makes lockscreens with one idea: giant condensed digits, a tiny date line, one small gauge, little else, and often the subject cut out in front of the digits.
- Archetype A, one line: hourClock dx -64, minClock dx +64, scale 4.0, a tall condensed face, dy -150 to -108; digits fill 55 to 70 percent of the width. Archetype B, stacked: scale 3.3, dx -52 (or +52), dy -212 and -112, date as a vertical stack beside it with a thin line; 40 to 55 percent of the height. Archetype C, thin top-third one line, scale 2.4 to 3, for busy art. Archetype D, corner stack scale 1.6 to 2.0, cute art only. Archetype H, neon: add secClock and a thin progressBar, dark wallpapers only.
- Bold or thin is a per-wallpaper choice: bold two-tone (PP-CompactBlack, Tungsten, Anton) reads best by default; thin frosted digits only on dark calm art. Check hour and minute do not touch.
- Clocks are sized by `scale`, not fontSize. Without `useSeparateColors` the `color` field is ignored on clocks unless the glass effect is on; set colorDigit1/2 (and colorSecondary = color for gradients). rectangleShape and circleShape fill with `colorSecondary` (`color` is the outline). dotClock ignores clock colours: draw the colon as two small circleShapes. The colon is a per-wallpaper choice: preview with and without.
- Date: tiny (fontSize 9 to 14), one line at dy -250 or inside the info row, with dateTimeText1 and dateTimeText2 (for example "EEE" left and "d MMM" right), or a vertical stack beside stacked digits. At most one accent line with it. No weekday over a clock. `angle` leans each digit (-4 to -8 at most); it does not tilt the clock.
- Do not use the same clock layout and date placement in more than two of any ten themes. Seconds only for archetype H.

## Depth (the subject in front of the digits)

- Use it when the wallpaper has one subject with a clean outline that overlaps the digit band (animal, person, building, planet, tree). Skip crowded scenes, fur or hair that cuts badly, flat patterns, subjects that fill the width.
- Run `make_depth` (or `theme depth <wallpaper> -a <assetsDir> --preview <png>`) and look at the cutout on magenta. Skip when the verdict says too small (under 4 percent) or fills the picture (over 70 percent), when the edge is ragged, or when the subject does not overlap the digits.
- Build: copy the root folder's Sample2/lockscreen/advance to THEMES/specs/Week<N>/\_assets/<theme>, set `lockscreen.assetsDir` to it, and add `{"type":"depthLayer","width":1440,"height":3200,"path":"","isLocked":true}` after the clocks and date and before the gauge, shortcuts and unlock.
- Placement: the subject covers 10 to 40 percent of the digits (a small touch on the bottom of one digit can be the whole effect); at least 60 percent of every digit stays visible. Look digit by digit. No gauge, date or shortcut on the subject. If the cutout is ragged or small, put the clock above the subject with a clear gap.
- About one theme in three; never two in a row with the same subject type. Re-run check_uniqueness if depth changes the layout.

## Lockup: a widget never floats

- Every gauge, card or chip shares an edge, baseline or colour with the clock. A bare ring beside the digits is wrong.
- Info row (one option, never a template): directly above or below the digits, never beside them. Left: a battery label ("Battery 100%") with a thin progress bar (rectangleShape with progressSource battery set to the clock's width) starting on the digits' left edge. Right: one or two small round items (ring, weather chip, app button) ending on the digits' right edge. About a third of the digit height, in a digit colour, optionally in one glass panel. Colour white or one wallpaper accent, track at alpha 55 to 66.
- Other lockups: gauge under or beside the date styled like the wallpaper; a small ring level with the shortcuts at the bottom (Evanc); a dock pill with the shortcuts (Brisk); a card beside the clock card; built into the clock; a tile (rectangleShape radius 38 in a digit colour, edges on a digit row's top and baseline, gauge text white).
- A battery gauge: gaugeSet with item "battery" draws the ring and the percentage together; do not add a separate arc or batteryText beside it. 200 to 240 px for one item, 400 by 190 for two. Only suraj has gaugeSet looks; other profiles use their battery sets.
- Do not fake what the editor lacks: live to-do or notes cards, voice or search bar, steps counter, artwork-drawn frames.
- Containers (containerBG1 to 4) and calendarGrid draw as opaque boxes in the preview and may not show glass on a phone; build glass cards from a rectangleShape with an alpha fill and an outline, plus text.
- Pill or disc backing (ink or deep wallpaper colour) behind the date or ring makes text readable on busy art.

## Alignment pass (after the first preview of every theme)

- Date, gauge row and widgets line up with the digits' left or right edge or sit centred under them. Text is centred on its dx, so its left edge moves with its width; choose dx from the centre you want. Do not use text align values.
- Shape widths and heights run about 1.95 preview px per unit; text offsets about 2 px per unit. Size a card from its content.
- Check collisions with digits, the subject and the unlock icon. Digit heights vary by font: place the widget row after previewing the digits, not by formula.

## Fonts by subject (rendered sheet of "02:36", font-sheet.png)

Pick from the profile's own fonts only.
| Subject | Fonts that render well |
| --- | --- |
| Cute, toy, puffy, pastel | Happy-Dance, Modak, Rono, Planet-Joy, Rawkner, Qilkabold, SuperFunky-lgmWw, Bulbis, LilitaOne, MochiyPopOne, Moontok |
| Retro, sports, varsity, sticker | Atlanta, Komigo, Gord, TitanOne, RubikOne, Anton-Regular, Memesique-Regular |
| Sci-fi, tech, space, cars | Ethnocentric, Azonix, Orbitron, Fablab, Gilroy-BlackItalic or HeavyItalic for speed |
| Elegant, editorial, calm | Groillim, Aloevera, Raina, Violin, Matcha-EaLge, Monainn, Cartesian, Swansea, SF_Rounded, New_Heavy |
| Giant condensed digits | Tungsten, PP-CompactDark, Oswald-Light, Barber, Biscora, Crusher, Region |
Do not use: BronexBoldExpanded and Busby (boxes, no digits), RetroNew (no colon), ChubbyPiglets (odd zero), PowerDisplay (blobs). Date and widget text: one quiet sans, never the digits' face.

## Glass tuning

- On smooth sky, `glassBlur` (6 to 28), `glassTint` (0.10 to 0.40) and the shadow colour barely show; `glassRim` and `glassEdgeLight` change the look (0.55 with edge light is a crisp crystal edge, 0.35 a soft watery one). Blur and tint matter only over busy backgrounds; judge from the built picture.
- Set `glassRim` 0.35 to 0.5 on frosted clocks (the default 0.8 draws a heavy double outline).

## Clock effect recipes (only in the profile's lane)

- Texture: `surfaceTexture`, `textureOpacity` 0.85 (1.0 for glitter, dots, waves), `textureScale` 1.0 (1.8 for glitter, dots). Needs bold digits and a mid or dark fill. Textures render on clock digits and containers only. One texture or one effect per theme, not both.
- Frosted glass: `isWallpaperGlass` true, `glassEdgeLight` true, `glassRim` 0.45, `color` "#F5FFFFFF".
- Sticker finish: copy of both clocks listed first (`instanceId` "shadow", dx and dy +3, dark fill and stroke); real clocks cream with `strokeWidth` 2.5 and a dark `strokeColor` (strokeColorDigit1/2 the same). Optional coloured colon: two circleShapes (30 to 34) with `colorSecondary` accent and `color` ink, the second with `instanceId` "b"; optional date plate rectangleShape (radius about 22) behind the date. Only where the wallpaper clearly looks better with it (cute, cartoon, paper-craft, retro, toy art); never on photos, glass, dark or neon art.

## Icon packs and shortcuts

- App icon packs are allowed; choose a supported pack for `icons.pack`, never empty. Icon backgrounds from the wallpaper palette, glyph colour at 3:1. Use preview_icons.
- The corner shortcuts take their shape, colour, effect and texture from `icons`, so one block styles the home screen and the lockscreen corners. preview_lockscreen shows default icons; only build_theme with preview shows the real ones. Match the pack to the wallpaper (glass circles for glass and water art with a deep glyph colour, cookie or flower for cute art, clay plus grain or paper for felt and paper craft, hexagon or diamond for crystal and tech, chrome or neon for cars and night). Check contrast.icon in validate_spec; if it warns, change iconColor rather than the background.
- System apps only: camera, phone, messages, contacts, settings, gallery, calendar, weather, clock, notes, browser, calculator, compass, file manager, video, security, radio, recorder, downloads, flashlight, music, themes. Never WhatsApp, Telegram, Instagram or Spotify. The flashlight renders as a heavy dark glyph. Corner shortcuts take their look from the icon pack and carry no extra colour.

## Colour

- Colours come from the wallpaper (one or two). For pale or very busy backgrounds use `useSeparateColors` true with colorDigit1 and colorDigit2 in a dark ink at alpha F2.
- Date, weekday, battery and weather text and small widget text are white most of the time. Give them a colour only when white fails or the art asks for it: weak contrast on a light or busy band, a deliberate accent that ties the text to the digits, or a style (neon, folk, poster) that needs it. Then use one wallpaper colour, not several. Colour the clock digits freely; keep the small text white.
- Compose on a grid: one left and one right margin; put info in a calm band, never on busy waves or fur.
