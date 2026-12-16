# 0. The standard (read first)

The reference group (Evanc, Geometry, Anay, Brisk and similar; about 85 lockscreens studied, see rules/lockscreen-analysis.md) makes lockscreens with ONE strong idea: **giant condensed translucent digits**, a tiny date line, one small battery gauge, two corner shortcuts, and often the wallpaper subject cut out in front of the digits (depth). Everything else is empty space. Our themes must reach that level. **Reading order:** sections 15 to 21 are later additions and win where they differ from sections 0 to 14 (bold digits allowed, finishes, gauge placement and the info row are per-wallpaper choices). A theme that is a small opaque clock with a row of cards, an analog dial, or many widgets is below the standard and must be redone.

**Companion files.** Every path below that starts with `rules/` is relative to this file's folder (packages/theme_cli/rules), so any machine with the project can read them: lane tables (widget-lanes.md, font-lanes.md, font-effects-lanes.md), font sheets (font-sheet.png, font-sheets/), the reference study (lockscreen-analysis.md) and the spacing helper (spacing.py). Paths starting with THEMES/, Preset/ or Sample2/ are in the root folder the CLI is configured with.

Before building, state the brief (section 1). After previewing, run the self-check (section 14). If any answer is "no", change the design and preview again; do not build.

# 1. Process (for every theme, in this order)

0. **Know the user.** Call list_users. If the request names no user, ask and wait. Pass the user to get_base_spec, list_widget_styles, get_widget_style, list_clock_sets and get_clock_set. Use only that user's own sets. If the user has none for a widget, keep its default look. **[guide]**
1. **Brief, before any JSON, in two lines:** mood; archetype (section 2); clock layout and font; the depth decision (yes or no, and why); gauge or widget; two or three colours from the wallpaper; what makes it different from the last five themes.
2. **References.** From the AI preset folder only: list_references, then get_reference on at least two that suit the wallpaper. Never use the Preset folder. If the AI preset folder is empty, stop and tell the user. **[guide]**
3. **Wallpaper.** list_wallpapers, then view_wallpaper. Find the subject, its outline, and the calm bands. Decide the depth effect now (section 3a). **[guide]**
4. **Start** from get_base_spec for the guide only. Do not keep its layout, its card, or its slide unlock.
5. **Build the one idea** (sections 2 to 6). Add at most the gauge (section 4) and the two shortcuts (section 5). No cards unless the archetype says so.
6. **Preview** with preview_lockscreen after every change that moves or adds an element. Look at the picture, then run the self-check (section 14).
7. **Validate** with validate_spec; fix every warning that is real. These warnings are known false alarms for this style and may stay: "hour and minute far apart" (giant digits are wide), text contrast on translucent digits when the preview reads well, text contrast on text that sits on a drawn shape. **[checked]**
8. **Uniqueness** with check_uniqueness: it must say distinct, and no two themes of the batch may share clock layout, date placement, gauge style and unlock skin. **[checked]**
9. **Build once** with build_batch or build_theme (week, folder, previews on); look at the lockscreen and home pictures.
10. **Save** the spec as THEMES/specs/Week<N>/<theme name>.json (and its depth assets in THEMES/specs/Week<N>/\_assets/<theme>). Never write themes into the repository.

# 2. Archetypes (pick one; the first two are the default)

| #   | Archetype                                                                                                    | Recipe                                                                                                                                                                                                                                                                                                                                 | Use                                                                              |
| --- | ------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| A   | **Giant one-line digits**                                                                                    | hourClock at dx -64 and minClock at dx +64, scale 4.0, colon optional (decide per wallpaper), font a tall condensed light face (Oswald-Light, Tungsten, PP-CompactDark), dy -150 to -108. Frosted: isWallpaperGlass true, glassEdgeLight true, color white at alpha F5 (or cream from the wallpaper). Date line at the top (section 3) | At least 40 percent of a batch. Wallpaper needs a calm band across the top third |
| B   | **Giant stacked digits on one side**                                                                         | hourClock and minClock stacked, scale 3.3, dx -52 (or +52), dy -212 and -112, same fonts. Date as a vertical stack beside the digits with a thin vertical line                                                                                                                                                                         | Up to 25 percent. Use when the subject is on the other side or low               |
| I   | **Depth** (A or B with the subject in front of the digits)                                                   | A or B plus depthLayer after the clocks (section 3a)                                                                                                                                                                                                                                                                                   | Whenever the wallpaper has a clean subject; target 30 percent of a batch         |
| C   | **Top-third thin clock** (one line, light weight, medium size, date underneath)                              | hourClock, dotClock, minClock scale 2.4 to 3, centred                                                                                                                                                                                                                                                                                  | For busy art where giant digits would hide the subject; up to 15 percent         |
| D   | **Corner stack with doodle art** (small two-line digits in a corner, tiny date, for cute illustrations only) | hourClock, minClock stacked scale 1.6 to 2.0 in a corner                                                                                                                                                                                                                                                                               | Cute or cartoon wallpapers only; up to 10 percent                                |
| H   | **Neon or tech** (glowing digits, seconds, thin progress bar)                                                | hourClock, minClock, secClock, progressBar                                                                                                                                                                                                                                                                                             | Dark wallpapers only; up to 5 percent                                            |

**Do not use:** analog dials (3 of 85 reference lockscreens, all dated), digits inside a frame, containerBG card rows under the clock, bento layouts, drawn-artwork frames. The editor can build them; the standard does not use them. **Allowed, one per theme and locked to the clock:** a single date plate, info-row panel or glass panel behind the clock and its info row (sections 4, 17, 21).

# 3. Clock, date and colour

- **Giant digits are the design.** Digits fill 55 to 70 percent of the screen width for archetype A and 40 to 55 percent of the height for B. Condensed for archetypes A and B; hairline to light on dark calm art, bold where section 15 or 18 applies. Check that hour and minute do not touch.
- **Units:** clocks are sized by `scale`, not fontSize. Text uses fontSize in canvas units. Shapes, gauges and icons use screen pixels (units x 3.9). **[guide]**
- **Colour of the digits:** frosted (isWallpaperGlass plus glassEdgeLight plus an alpha colour) on photos, scenery and dark art; for pale or very busy backgrounds use `useSeparateColors` true with colorDigit1 and colorDigit2 in a dark ink from the wallpaper at alpha F2. Without useSeparateColors the `color` field is ignored on clocks unless the glass effect is on. One colour for both pairs by default; two tones (section 15) when the wallpaper has two clear accents or the bold two-tone look suits it.
- **Date:** tiny (fontSize 9 to 14), one line at dy -250 (or inside the info row, section 4) using dateTimeText1 and dateTimeText2 (for example "EEE" at the left and "d MMM" at the right, or one centred "EEE · d MMM"), or a vertical weekday and day stack beside stacked digits. At most one short accent line or shape with it. No weekday over a clock.
- **No second clock idea.** One clock per theme.
- Do not use the same clock layout and date placement in more than two of any ten themes. **[guide]**
- Seconds only for archetype H.

# 3a. Depth effect (the subject in front of the digits)

- **Use it when** the wallpaper has one subject with a clean outline that overlaps the digit band: animal, person, building, tower, planet, tree. Skip it for crowded scenes, fur or hair that cuts badly, flat patterns, and subjects that fill the whole width. **[guide]**
- **How it is built (the CLI does not make the cutout):**
  1. Make the cutout with the `make_depth` tool (section 16); it uses the editor's own isnet model, whose file is in the root folder.
  2. Use a copy of the root folder's Sample2/lockscreen/advance as THEMES/specs/Week<N>/\_assets/<theme>, put the PNG in its `depth` folder, and set `lockscreen.assetsDir` to that folder.
  3. Add `{"type":"depthLayer","width":<wallpaper width>,"height":<wallpaper height>,"path":"","isLocked":true}` **after** the clock and date elements and **before** the gauge, shortcuts and unlock.
- **Placement:** place the digits so the subject covers 20 to 40 percent of them; at least 60 percent of every digit must stay visible. Look at the preview digit by digit. **[guide]**
- **Keep clear:** no gauge, date or shortcut on top of the subject.
- Up to 3 depth themes in 10 per account; never two in a row with the same subject type.

# 4. The widget: the battery gauge (one by default, more by choice)

- **One small gauge set by default**, `gaugeSet` with `gaugeItems` "battery" (the ring and the percentage are drawn together; do not add a separate arc or batteryText next to a ring). The info row (sixth pattern below) is the exception: a battery label (batteryText) with a rectangleShape progress bar, plus rings, is allowed. Optionally a second source in the same set (todayLeft, temperature, humidity, monthLeft). Reduce or increase items to fit; 1 or 2 is the norm.
- Size 200 to 240 px square for one item (400 by 190 for two). Decide its place per wallpaper; there is no fixed spot. What the references do: (a) in the clock's own column under or beside the date, styled like the wallpaper (the lemon-slice ring in "Bold clock top right"); (b) joined to the clock card by a connector (the weather card in "Glass cards"); (c) a small ring in a free bottom corner, level with the shortcuts, on photo themes (Evanc group); (d) none at all, when the art is busy or the clock is the whole idea (Joy Song). Choose the spot where the widget reads best, has clear space around it, shares an edge or colour with the clock, and never sits on the subject or in the swipe area. Judge the preview, not the habit.

  Seen on the reference group's published lockscreens: **Evanc** puts two small thin white rings (humidity, battery) at the bottom, level with the camera and flashlight, with AQI as a text beside them. **Brisk** (Color intrigue) puts a mini calendar and a small ring in one row directly under the giant digits, ending on the digit edges; (INS Girl Heart) puts the battery in a bottom pill that also holds the two shortcuts; (Simple dial clock) builds the ring into the dial itself. **Oujian** uses a thin battery bar under the date inside the clock column, or a bar with "Remaining capacity" text at the bottom centre. **Wuli** and **Zoo Design** use bento cards, with the ring in a card next to the clock card; Wuli also shows time left as plain text at the bottom centre between the shortcuts. So the five real patterns are: under the clock on its edges, in a dock pill with the shortcuts, a bottom row level with the shortcuts, a card beside the clock card, and built into the clock. Pick the one that fits the wallpaper's free space and the clock lockup. References saved in the AI preset folder (filenames start with the designer): Brisk Color intrigue, Brisk INS Girl Heart, Brisk Simple dial clock, Evanc Christmas Vale, Oujian Texture Recall, Oujian Golden Season, Zoo Design Oil painting, Zoo Design Float shadow.

  **Sixth pattern, shown by the designer (seven references saved in the AI preset folder, "Info row ..."): the iOS-style info row.** One compact row directly under the clock: on the left a battery label ("Battery 100%" or the phone name) with a thin progress bar under it, starting on the digits' left edge; on the right one or two small round items (a ring gauge, a weather chip, an app button) ending on the digits' right edge. The row is about a third of the digit height, in the digits' colour, and the whole clock plus row can sit in one glass panel. Where the date shares the row it goes in the left half; a date plate can itself be the row, with a battery ring at its right end. The row goes directly above or directly below the digits, never to their left or right (none of the seven references does that). Use more than one gauge when the wallpaper and the widget design call for it (for example a battery bar plus temperature and humidity rings in a row above stacked digits, when the subject blocks the space below). Colour white or one wallpaper accent, track at alpha 55 to 66.

- Vary the gauge style across a batch: openArc, fullRing, tickDial, segmentRing, halfDial. One gaugeSet element per theme; put 2 or 3 sources in it (or add the bar and label of the info row) rather than several sets.
- Other widgets only when the archetype needs them: a glass notification card or the music card at low translucent alpha (Evanc style), a calendar or day strip only for archetype D. No bento cards and no card rows. Weather is a second gauge source or a small chip in the info row.
- **[gap] Not available:** live to-do or notes cards, voice or search bar, steps counter, artwork-drawn frames. Do not fake them.

# 5. Shortcuts

- **Two individual shortcuts at the bottom corners**: dialerIcon at dx -100 and cameraIcon at dx +100, dy 238, 150 px. System apps only: camera, phone, messages, contacts, settings, gallery, calendar, weather, clock, notes, browser, calculator, compass, file manager, video, security, radio, recorder, downloads, flashlight, music, themes. WhatsApp, Telegram, Instagram and Spotify are never used. **[checked]**
- No shortcutSet, no Quick Dock, no grouped docks. **[guide]**
- The flashlight icon renders as a heavy dark glyph; prefer phone, messages or gallery on the left.
- Shortcuts take their look from the icon pack and carry no extra colour.

# 6. Unlock

- **Swipe-up only** (swipeUpUnlock). Never tapToUnlock, slideToUnlock or dragToUnlock. Replace the starter's slideToUnlock. validate_spec does not reject tap or slide, so check this yourself. **[guide]**
- Vary the unlockSkin (classic, neonLine, gradientRail, glassTube) across a batch; the gesture stays the same.
- Do not put a widget or shortcut in the swipe area.

# 7. Fonts

- Fonts come from the designer's folder (set_fonts_dir, the editor picker, or THEME_FONTS_DIR pointing at the folder that holds the font files; sub-folders are searched). Call list_fonts first; use a family exactly as listed. If it is empty, ask for the folder. **[checked]**
- Giant digits: a tall condensed face. Good in the current folder: Oswald-Light, Oswald-ExtraLight, Tungsten, PP-CompactDark. For a heavy pop look: RubikOne or TitanOne only at a smaller scale and never frosted.
- Date and gauge text: one quiet sans (Gilroy-Medium, Gilroy-SemiBold, Krub-Medium). Never the same face as the digits.
- Prefer families few saved presets use. Every font must resolve to a local file. **[checked]**

# 8. Safe area

- Content at least 40 canvas units from the top (dy no higher than -260; the date line at -250 is fine at fontSize 9 to 14) and from the bottom (dy no lower than 260); about 12 units from the sides. Giant digits may touch the left and right margins. **[checked]**

# 9. Icons

- **App icon packs are allowed.** Choose a supported pack for icons.pack; do not leave it empty. Home-screen app icons only. **[guide]**
- Icon backgrounds from the wallpaper palette; glyph colour that reads on them (3:1). Use preview_icons to check colour, shape and texture before building. Vary shape and effect across a batch. **[guide]**

# 10. Variety across a batch (100 themes per account per month)

- Archetype: no more than 15 themes of the same archetype per account in a month, but archetypes A, B and I together carry at least 70 percent.
- Layout: no two consecutive themes with the same clock layout; vary digit font, digit alignment (centre, left, right), dy, date placement, gauge style and position, and unlockSkin.
- Palette: a different main colour family from the previous three themes.
- Similarity: validate_spec warns at 0.50 against an earlier theme and 0.35 against the starter; check_uniqueness must say distinct. Treat any warning as a stop. **[checked]**
- Across the four accounts in a month, no two themes share an archetype and clock position on the same wallpaper subject. **[guide]**

# 11. Studying other designers

- Layout, spacing, proportion and colour only. Never reproduce a design, and never use licensed or licensed-looking characters (cartoon, anime, toy or film characters, sports teams, brands). **[guide]**
- When a standard seems missed, study the reference group again with the sheet method (rules/lockscreen-analysis.md) before changing these rules.

# 12. Output

- Build with week (and folder); themes go to THEMES/Week<week>. Do not pass out_dir. Never write into the repository.

# 13. Catalogue gaps (ask for these as new widget templates)

1. A "Giant Digits" clock starter (archetype A and B) with the glass settings above.
2. A depth cutout step in the CLI (so the PNG is built by build_theme).
3. A "Battery Gauge" starter (gaugeSet with the battery item).
4. Two-corner shortcut template (phone and camera, system icons).
5. Optional: live to-do and note cards, if the editor can support them.

# 14. Self-check (answer every question after each preview)

1. Is the clock the first thing you see, and is it much larger than any other element?
2. Are the digits large and confident, in a style that suits the wallpaper (frosted condensed, or bold per section 15), never small?
3. Is there empty space, with no card rows and no widget heap?
4. If the wallpaper has a clean subject, is depth used, with 60 percent of each digit visible?
5. Is the date a tiny single line or a vertical stack, not a block of text?
6. Is the widget one lockup with the clock (one gauge showing the battery, or an info row above or below the digits), not floating, and are there two corner shortcuts?
7. Do the colours come from the wallpaper (one or two colours)?
8. Would this sit among the Evanc, Geometry and Anay lockscreens without looking weaker?

If any answer is no, redesign and preview again. Repeat until all eight are yes.

# 15. Lessons from the first rework (these override section 2 and 3 where they differ)

- **Bold beats thin.** The designer's own references (AI preset folder) use heavy, confident digits (PP-CompactBlack, Tungsten, Anton) in two tones: one colour for the hour, another for the minute or the colon. Thin frosted digits were a misreading; use them only on dark, calm art.
- **Compose on a grid.** Pick one left margin and one right margin and put every element on them; centre elements only when the clock is centred. Leave the subject clear. Put info (ring, weather) in the calm sky or a calm band, never on busy waves or fur.
- **Use the user's own sets,** not hand-made widgets: list_battery_sets / get_battery_set (ring = arcShape with progressSource battery plus batteryText), list_weather_sets, list_widget_styles (gauges, day strips, calendars). Resize and recolour them: arc width/height in px, shapeStrokeWidth for thickness, colours from the wallpaper.
- **Colour rules that bite:** rectangleShape and circleShape fill with `colorSecondary` (`color` is the outline); dotClock ignores clock colours, so draw the colon as two small circleShapes in the accent colour; clocks need useSeparateColors plus colorDigit1/2.
- **Pill and disc backing** (ink or deep wallpaper colour, 100 percent) behind the date or ring makes text readable on busy art; a thin accent bar under the clock ties the layout together.
- **Depth only when the subject really overlaps the digits** (for example a hood or head covering the bottom of the digits). If nothing overlaps, drop depthLayer and its assets.
- **Widgets belong to the clock.** Never float a ring or weather chip on its own. Build one lockup: the battery is a rectangleShape with progressSource battery set to the clock's width (it replaces the plain underline or sits inside an ink pill), and the date, temperature and battery percent form one text row on the digit edges in one font and colour family. Same left edge, same right edge, same colour as a clock digit. Do not use text align values (dx then means something else); centre each item with dx.
- **Every theme is crafted on its own (read this before section 15's lockup advice).** The lockup (bar + info row) is ONE option, never the default. For each wallpaper choose, from different families, and write the choice in the brief: (1) clock structure (one-line, stacked, split, frosted glass, solid two-tone, outlined, tilted); (2) a font pairing nobody in the last 10 themes used; (3) a widget family from the editor, rotated: calendarGrid (42 calendarStyle values: postageStamp, tearOff, editorial, ledger, notebookSpiral, ticketStub...), dayStrip (14: orbitArc, circleBadges, neonTube...), gaugeSet (10 styles, 1 to 6 items, e.g. a 3-item HUD), countdownTicker (10), weather and battery sets, glass containerBG cards, music widgets, notification; (4) an unlock skin that fits the subject (cloudPuff for clouds, droplet for rain, starPath for a star, petalFlower for flowers, stubTicket for paper, keyhole, filmStrip, nightSky...); (5) an effect (glass frost, depth, texture on cards, gradient, stroke). In one batch no two themes may share more than one of the five; across the last three batches the same widget family and font may not repeat on the same account.
- **Depth is decided by looking at the cutout**: run make_depth, view the PNG on magenta, and use it only if the subject comes out clean and overlaps the digits (a subject that comes out as a faint ghost means no depth).
- Similarity warns at 0.50: change one real thing (widget set, shape, unlock skin, position), not just a colour.

## 16. Depth cutouts (make_depth)

Use the `make_depth` tool (or `theme depth <wallpaper> -a <assetsDir> --preview <png>`) instead of hand-run scripts. It writes
`<assetsDir>/depth/depthLayer.png` and returns the cutout over magenta: look at it. Skip depth when the verdict says the subject is too
small or fills the picture, when the edge is ragged, or when the subject does not overlap the digits. Then add
`{"type":"depthLayer","width":1440,"height":3200,"path":"","isLocked":true}` after the clocks. Depth is for roughly one theme in three.

## 17. Joy Song finish (outline, offset shadow, coloured colon, date plate)

**Use this finish only where the wallpaper suits it, never as a default.** Decide per wallpaper by looking at the preview, with and without it, and keep it only if it looks clearly better.

- Good for: cute, cartoon, sticker, paper-craft, retro and toy-like art, with a calm band for the clock.
- Skip for: realistic photos, glass or frosted art, dark or neon art, busy or textured backgrounds, elegant or minimal scenes, and any theme that already has a strong clock idea (frosted giants, depth, seven-segment).
- Roughly one theme in four at most per account; never two in a row. The other themes keep their own clock style.
- Suraj never uses this finish: no outline stroke and no offset shadow on his clocks.

Joy Song's clocks look like objects made of the wallpaper's own material. A font cannot be a velvet or LEGO object, but this recipe gets the sticker and bevel look:

- **Outlined digits:** hourClock and minClock with a cream or light fill, `strokeWidth` 2.5 and `strokeColor` a dark ink from the wallpaper (strokeColorDigit1/2 the same).
- **Offset shadow:** duplicate hourClock and minClock first in the list, dx and dy +3, a second wallpaper colour for fill and stroke. Give the copies `instanceId` "shadow" (names must be unique).
- **Coloured colon:** two circleShapes (width and height 30 to 34) centred between hour and minute, one above the other, `colorSecondary` the accent, `color` the ink outline; give the second `instanceId` "b". Leave one digit of gap for it.
- **Date plate:** a rectangleShape (radius about 22, `colorSecondary` cream, `color` ink) just behind the date, in the same colour family as the digits.
- Pick the font by subject: rounded fat for cute, slab or bevel for retro, wide squared for sci-fi, seven-segment for rain or tech, wide italic for speed. Keep to two or three wallpaper colours.

## 18. Fonts by subject (checked on a rendered sheet of "02:36", rules/font-sheet.png)

Pick the clock font from the wallpaper's subject, then pair it with a quiet date font (section 7). Families are exactly as list_fonts shows them.

| Subject                         | Clock fonts that render well                                                                                                                                                          |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Cute, toy, puffy, pastel        | Happy-Dance (bubble dots), Modak, Rono, Planet-Joy, Rawkner, Qilkabold, SuperFunky-lgmWw, Bulbis (heavy italic blob), LilitaOne, MochiyPopOne, Moontok                                |
| Retro, sports, varsity, sticker | Atlanta (outlined varsity), Komigo (outline sticker), Gord, TitanOne, RubikOne, Anton-Regular, Memesique-Regular                                                                      |
| Sci-fi, tech, space, cars       | Ethnocentric and Azonix (wide squared), Orbitron (slashed zero), PowerDisplay (angular), Fablab (stencil), Gilroy-BlackItalic or HeavyItalic for speed                                |
| Elegant, editorial, calm        | Groillim and Aloevera (light serif), Raina (condensed light serif), Violin and Matcha-EaLge (slanted), Monainn, Cartesian, Swansea, SF_Rounded (clean light), New_Heavy (heavy serif) |
| Giant condensed digits          | Tungsten, PP-CompactDark, Oswald-Light, Barber, Biscora, Crusher, Degolan, Harmera, Region                                                                                            |
| Line or stripe art              | Zebra (outline lines), Swinger                                                                                                                                                        |

- **Do not use:** BronexBoldExpanded and Busby (they render boxes, no digits), RetroNew (no colon), ChubbyPiglets (odd zero).
- **Gap:** there is no seven-segment font; for rain or LED themes use Orbitron or ask for a seven-segment font.
- `angle` on a clock leans each digit (an italic slant); it does not rotate the clock along a diagonal. Use it only for a small lean (-4 to -8), never as a tilt toward a subject.

- **Tilt or lean is per wallpaper, never default.** Use it only when the art has a clear slant and it looks better in the preview.
- **Glass tuning (tested on a sky wallpaper, three variants):** on a smooth sky, `glassBlur` (6 to 28), `glassTint` (0.10 to 0.40) and the shadow colour barely show in the preview; what changes the look is `glassRim` and `glassEdgeLight` (0.55 with edge light gives a crisp crystal edge, 0.35 a soft watery one). Blur and tint only matter over a busy background (waves, leaves, glitter), so tune them there and judge from the built picture, not from a sky. Do not spend time on them for plain skies.
- **Glass digit outline:** set `glassRim` to 0.35 to 0.5 on frosted clocks (the default 0.8 draws a heavy double outline). Keep `glassEdgeLight` on only if the edge still reads thin; compare the preview.

- **The colon is a per-wallpaper choice, never a universal rule.** Look at the preview with and without it. Add two small dots (matching the digit colour or one accent) only when they make the clock read better; leave it out when the digits look cleaner alone.

## 19. Placing the clock against the subject

- Run make_depth on every wallpaper and view the cutout on magenta. Typical verdicts: about 20% coverage and clean (use it); a ragged ghost (no depth); 2 to 3% coverage (too small, no depth).
- Depth does not need a big overlap. A small touch is enough: a subject in front of the bottom of one digit can be the whole effect. Lower or shift the digits until the subject's top edge covers the bottom 10 to 25 percent of one or two digits; keep each digit at least 60 percent visible.
- Do not move a theme to depth if that makes it share its clock layout with another theme in the batch; check check_uniqueness again.
- Put the clock above the subject, with a clear gap, when the cutout is ragged or small.

## 20. Shortcut icon shapes follow the icon pack

- The two corner shortcuts take their shape, colour, effect and texture from `icons` (19 shapes, 12 effects, 18 textures), so one block styles the home screen and the lockscreen corners. preview_lockscreen shows default icons; only build_theme with preview shows the real ones, so judge icons from the built pictures.
- Match the pack to the wallpaper, as Joy Song does: glass or liquidGlass circles for glass and water art (deep glyph colour, not white, so it reads on clouds and snow), cookie or flower shapes for cute art, clay plus grain or paper for felt and paper-craft art, hexagon or diamond for crystal and tech art, chrome or neon for cars and night art.
- Do not give two themes in a batch the same shape and effect. Good pairings: a liquidGlass circle with a deep blue glyph on a sky wallpaper; a cookie7 gloss on a cute paper-craft wallpaper.
- Check contrast.icon in validate_spec; if it warns, change iconColor rather than the background.

## 21. A gauge must lock onto the clock, never float

- Check every preview for a floating widget: if a gauge or card sits alone in open space, with no shared edge or colour with the clock, redo it.
- **Tile lockup (an option; switch to the info row if the tile crowds a digit):** put the gauges inside a solid rectangleShape (radius 38) in the same colour as a digit row, with its top and bottom edges on that row's top and baseline, a gap of about one stroke from the last digit, and the same margin as the other elements. Gauge text and rings in white. The tile then reads as one more digit block.
- Other ways to lock on: share the left or right edge of the digits, sit on the same baseline as the date, or sit inside a pill of the date plate colour. Never leave a bare ring beside the digits; the preferred lockup is the info row directly above or below them (section 4).

## 22. Every theme gets its own widget family

- The info row (section 4) is ONE option, never a template. In one early draft six of ten themes used the same battery label, bar and rings under a one-line clock, and the designer rejected it. Before building a batch, write a table: theme, clock structure, widget family, unlock skin. No widget family may repeat inside a batch of ten unless the look is clearly different.
- Families to rotate: dayStrip (neoBrutal, glassPills...), countdownTicker (scanBeam, odometer...), the designer's weather sets (pill, frost tile), battery sets (arc reactor, HUD card), glass stats pill (rectangleShape plus batteryLevel, weatherTemp, weatherHumidity), gaugeSet, calendarGrid.
- Containers (containerBG1 to 4) and calendarGrid draw as opaque white boxes in the preview and may not show the glass on a phone. Build glass cards from a rectangleShape with an alpha fill and an outline, plus text.
- PowerDisplay renders as unreadable blobs; Orbitron is the working tech face. Orbitron is wide: use scale 2.1 to 2.4 and a gap of 28 to 30 between hour and minute.
- Digit heights vary by font; place the widget row after previewing the digits, not by formula.

### 22b. Alignment checklist

- Share edges: date, gauge row and widgets line up with the left or right edge of the digits, or sit centred under them. No item floats at its own x.
- Text is centred on its dx, so its left edge moves with its width. Pick dx from the centre you want, not the left edge.
- Shape widths and heights run about 1.95 preview px per unit; text offsets run 2 px per unit. Size a card from its content: icon plus temperature pair must stay within the card's half width.
- Preview every theme once, then run an alignment pass (edges, centres, collisions with digits and unlock icons) before showing the designer.
- Do not show a batch until each theme has a different widget family (section 22) and has passed the alignment pass.

## 23. Widget lanes per designer account

Each account has its own exclusive set of gauges, day strips, tickers, calendars, unlock skins, icon shapes, effects and textures, so no two accounts look like one person with one kit. The full table is in rules/widget-lanes.md. Never use an item from another account's lane; rotate inside the lane (section 22).

## 24. Font lanes per profile

Every font belongs to exactly one profile (clock fonts and date or widget text fonts). Use only your profile's fonts; see rules/font-lanes.md and the sheets in rules/font-sheets/ (machine list: rules/font-sheets/assignment.json). Never borrow a font across profiles, not even for the date line.

## 25. Corner shortcut icons per profile

The number and kind of corner app icons differ by profile (piyush 2, suraj 0 by default, risecraft 1, abhishek 1, annapurna 1, rajat 0, subhangi 0). Table in rules/widget-lanes.md. This replaces the fixed two-icon rule in section 5.

Update to section 25: no phone (dialerIcon) corner shortcut anymore; use settingIcon or themeIcon. Section 5's phone-and-camera pair is superseded.

Update to sections 5 and 25: Abhishek and Rajat use a shortcutSet (their own saved styles) as the icon set; other profiles keep single corner icons. Suraj has no corner icons unless the designer asks (section 28).

## 26. Clock textures and effects per profile

Each profile has its own reserved effect and textures for clock digits. They are optional: only where the wallpaper calls for it, at most one theme in four, never a texture and an effect together. Table and recipes: rules/font-effects-lanes.md. This overrides sections 3, 15, 17 and 18 where they offer frosted glass, the sticker finish or digit lean to any account. Existing themes are not changed.

## 27. Material clocks (abhishek)

For abhishek this replaces the clock, widget and shortcut rules in sections 2 to 6, 22 and 25.

How to set it in a spec:

- `hourClock`, `minClock` and `dotClock` each get `"clockMaterial": "gold" | "stitch" | "crayon" | "comic" | "felt" | "retro"`. Start at scale 2.4 and dx -58 / 0 / +58; wide fonts (AlfaSlabOne, Shrikhand) need scale 1.95 to 2.0 and dx -60 / 0 / +60. Preview and check the colon does not touch the digits.

## 28. Suraj clock spacing, widgets and shortcuts

- Clock: hourClock at dx -58 and minClock at dx +58 at scale 2.4 (wide fonts: scale 1.95 to 2.0, dx -60 / +60). Never use a fixed dx of 22 for hour or minute: it overlaps the digits. This overrides the dx values in section 2 for Suraj. Check the preview: the hour and minute must not overlap and the gap must be about one digit width.
- Clock font: from the font catalog only, chosen by wallpaper style (rules/font-lanes.md rules 3 to 5).
- Widgets: only Suraj's own sets (rules/widget-lanes.md item 6). Do not add other widget sets.
- Shortcuts: no corner icons in a theme unless the designer asks for them in that request (section 25).
- `themeIcon` (left, dx -128.7, dy 257.3) and `cameraIcon` (right, dx 128.7, dy 257.3) get the same `clockMaterial`, width and height 312, `color` for the icon, `colorSecondary` for the icon's shadow, and `materialTone` 1 or 2.
- `materialColor` replaces a material's main colour; use it so themes sharing a material do not share colours.

The clock is the artwork: its digits are custom images painted in the wallpaper's own material. Approved by the designer.

- Lockscreen design: build a designed composition, not a bare clock. Use 3 to 5 layers: the clock as the hero; one block of Suraj's own widgets (a gauge, a calendar card, a glass stats pill or an unlock skin from his lane) that shares an edge or centre line with the digits (section 22b); the date as a labelled line; and the swipe line. The widget block stays about 40% of the clock's height and never crosses the digits. Rotate the widget family per theme (section 22). Use docks and weather only when the designer asks.
- No torch button: it did not work on the designer's phone. Give each button picture room around the disc so its shadow is never cut.
- Buttons: a Themes button and a camera button made of the same material as the clock.

| Style id | Look                                                          | Wallpaper art it suits          | Clock font             |
| -------- | ------------------------------------------------------------- | ------------------------------- | ---------------------- |
| gold     | polished gold with glints                                     | gold line art on dark           | DMSerifDisplay-Regular |
| stitch   | embroidery threads, gold border, running stitches, knot colon | embroidery, otomi, folk textile | AlfaSlabOne-Regular    |
| crayon   | scribble fill, green outline, white sticker edge              | crayon, children's drawing      | Chewy-Regular          |
| comic    | 3D sides, black outline, halftone dots                        | comic, pop art                  | Shrikhand-Regular      |
| felt     | plush with fibres, soft shadow                                | pastel, soft cute animals       | Chewy-Regular          |
| retro    | four stacked colour layers                                    | mid century poster              | Shrikhand-Regular      |

- Take the digit colours from the wallpaper; do not reuse one theme's colours on another without checking contrast. Light digits on a light wallpaper need a darker shade or shadow.
- The clock sits in the calm top area. The date must not cross artwork.
- Use a material at most 5 times per 25 themes, and never on two neighbouring themes. A new art style gets a new material rather than a forced one.
- Check 12:48, 08:00 and 11:11 as well as 02:36 before building: nothing may clip and the colon must not move.
- Only abhishek uses material clocks. Other profiles keep their own lanes (section 26).

### 27a. Custom mixes (any new art style)

Set `"clockMaterial": "custom"` and `"materialRecipe": "texture/edge/depth/detail/face,second,line,depthColour"` (colours as RRGGBB, taken from the wallpaper).

- texture: flat, gradient, cel, watercolor, ink, gouache, riso, carved, stripes, tiles, crackle, dots
- edge: none, outline, double, sticker, rough
- depth: flat, shadow, offset, extrude, long, glow
- detail: none, inline, stitches, beads, gloss, bevel

Starting points: art nouveau gradient/double/shadow; batik crackle/outline/shadow/beads; cel anime cel/sticker/shadow/gloss; woodcut carved/rough/offset; flat vector flat/none/long; gouache gouache/sticker/shadow; gzhel and watercolor watercolor/none/flat; ink wash ink/rough/flat; isometric gradient/outline/extrude/gloss; linocut carved/outline/offset; madhubani stripes/double/flat/beads; risograph riso/none/offset; warli flat/outline/flat/beads. Local examples, if present (git-ignored, abhishek only): rules/material-samples/.

### 27b. Layouts (vary them; never the same layout on neighbouring themes)

Choose from the wallpaper's empty space. Within the 5 themes that share a material, use 5 different layouts, and use any one layout at most 8 times per 100 themes.

1. One line, date under. 2. Big day name, small time. 3. Giant centre stack, date above. 4. Tall tower on one side, date column on the other. 5. Diagonal steps (hour high left, minute low right). 6. Poster: day name, time, rule, date. 7. Low clock in the bottom third. 8. Hour and minute split by a vertical rule. 9. Slim column in a corner. 10. Huge hour, small minute. 11. Stack inside a drawn ring. 12. Arch: day name over time inside the art's frame.
   Preview every theme: no text may cross the subject, and the date must stay readable.

### 27c. Keep it clean (designer feedback)

- Default to a solid or soft two-tone fill with at most one effect (an outline, an offset or a shadow). Busy textures (crackle, carved, stripes, watercolor blotches) and beads made digits look noisy; use them only when the preview still reads cleanly.
- Take colours straight from the artwork and keep strong contrast with the area behind the clock.
- Draw the weekday as a `weekClock` in the theme's font instead of phone-font text.
- No text or rule may touch the subject, a border or each other.

### 27d. Spacing

- Space by the visible letter shapes, not element centres: fonts sit differently inside their boxes. Helper with measured spacing: rules/spacing.py (needs Pillow and THEME_FONTS_DIR).
- One-line clock: equal air on both sides of the colon, about 7-11% of digit height, and still clear at the widest time (such as 00 or 44).
- Stacks: 10-18 units between rows; the gap between hour and minute matches across the stack. A side date column is centred on the hour.

### 27e. Look different even when the art is similar (designer feedback)

- Every theme gets its own look: clock font, treatment (solid, outline, sticker, offset, long shadow, extrude, glow, inline, stitches, bevel, gradient, gold, felt...), colours and layout.
- Inside one art style no font, treatment, main colour or layout repeats. Never assign fonts, treatments or layouts by quota or script: design each lockscreen by hand from its own wallpaper (its material, colours and empty space), and show the batch in groups of 10 for approval. A batch of 100 designed this way was approved by the designer.
- Use all of the profile's fonts, not only a few favourites. Do not use fonts whose zero reads as another letter (Degolan, Harmera, Phanter, Daimon) or whose licence is demo-only (Volgian Demo) for clocks. emilio has no colon: stacked layouts only. Very narrow fonts (Crusher, Zingende, Memesique) get their weekday in Onest-ExtraBold.
- Dates use the Onest family, varying the weight.
