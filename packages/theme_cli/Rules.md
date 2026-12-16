# Theme design rules (core)

**Read order.** This file, then your profile's guide (`get_rules` with `user`), then rules/craft.md for technique. The profile guide and its lane data win over anything here and over craft.md. Paths starting with `rules/` or `profiles/` are relative to this file's folder (packages/theme_cli); THEMES/, Preset/ and Sample2/ are in the root folder the CLI is configured with.

**Tags.** **[checked]** means validate_spec warns on a break; **[guide]** means you must check it yourself. Per-profile lane data (fonts, gauges, day strips, tickers, calendars, unlock skins, icon looks, shortcuts, clock effects) is checked: widget looks are in `packages/theme_core/lib/src/library/style_lanes.dart` (each look has one owner; the CLI offers a profile only its own, while the editor lets anyone pick any set), the rest in `profiles/<user>/profile.json`.

# 1. The standard

A lockscreen has ONE strong idea: usually a giant clock, a tiny date line, at most one small widget lockup, and empty space; often the subject cut out in front of the digits. A small opaque clock with a row of cards, an analog dial, a bento layout or many widgets is below the standard and must be redone. Analog dials, digits inside a frame and containerBG card rows are not used; one date plate, info row or glass panel locked to the clock is allowed (rules/craft.md "Lockup").

# 2. Process (every theme, in this order)

0. **Know the user.** Call list_users. If the request names no user, ask and wait. Pass the user to get_rules, get_base_spec, list_widget_styles, get_widget_style, list_clock_sets and get_clock_set. Use only that user's own sets; if it has none for a widget, keep the default look. **[guide]**
1. **Brief, before any JSON, in a few lines:** mood; clock structure and font; the depth decision (yes or no, and why); widget family; unlock skin; effect; two or three colours from the wallpaper; what makes it differ from the last five themes.
2. **References.** list_references then get_reference on at least two that suit the wallpaper, from the AI preset folder only; never the Preset folder. If it is empty, stop and tell the user. **[guide]**
3. **Wallpaper.** list_wallpapers, view_wallpaper, analyze_wallpaper (calm bands, busier side). Find the subject, its outline and the calm bands. Decide depth (rules/craft.md "Depth"); make_depth also returns the subject's box.
4. **Start** from get_base_spec for the guide only; do not keep its layout, card or slide unlock.
5. **Build the one idea.** Choose from the profile's own lane: clock structure, font pairing nobody in the last 10 themes used, widget family, unlock skin, one effect. Start the clock and date from list_layouts (give the wallpaper and `avoid` with the last themes' layout ids) and apply_layout; its anchors tell where a widget block locks onto the digits. Nudge by what the preview shows.
6. **Preview** with preview_lockscreen after every change that moves or adds an element; look at the picture, then the self-check (section 9) and alignment pass (rules/craft.md).
7. **Validate** with validate_spec and fix every real warning (it also warns on touching digits, a heap of widget families and widgets on the depth subject). Known false alarms for giant digits: "hour and minute far apart", contrast on translucent digits that read well in the preview, contrast on text drawn over a shape. **[checked]**
8. **Uniqueness** with check_uniqueness: distinct, and no two themes in a batch share clock layout, date placement, widget family and unlock skin. **[checked]**
9. **Build once** with build_batch or build_theme (week, folder, previews on); look at the lockscreen and home pictures.
10. **Save** the spec as THEMES/specs/Week<N>/<theme name>.json (depth assets in THEMES/specs/Week<N>/\_assets/<theme>). Never write themes into the repository.

# 3. Canvas, units, safe area

- dx and dy are in a ~277x600 logical space with the origin at the centre (x3.9 for 1080 px); dy positive is down. Clocks are sized by `scale`. Text uses fontSize in canvas units. Shapes, gauges and icons use screen pixels (units x 3.9). **[guide]**
- Content at least 40 units from the top (dy no higher than -260; a date line at -250 with fontSize 9 to 14 is fine) and from the bottom (dy no lower than 260), about 12 units from the sides. Giant digits may touch the left and right margins. **[checked]**
- Keep gauges, widgets and shortcuts out of the swipe area and off the depth subject.

# 4. Fonts

- Fonts come from the designer's folder (set_fonts_dir, the editor picker, or THEME_FONTS_DIR; sub-folders are searched). Call list_fonts first and use a family exactly as listed. Every font must resolve to a local file. **[checked]**
- Every font belongs to exactly one profile (rules/font-sheets/assignment.json, sheets in rules/font-sheets/). Use only your profile's fonts for clocks, dates and widget text. **[checked]**
- Pair a display font for the clock with a quiet one for date and text, never the same face. Prefer families few saved presets use. Choice by subject: rules/craft.md.

# 5. Unlock and shortcuts

- swipeUpUnlock is required in every theme. Other unlock controls (tapToUnlock, slideToUnlock, dragToUnlock) only where the profile allows them (`unlock.extra` in profile.json), at most one beside swipe-up; otherwise replace the starter's slideToUnlock. The skin comes from the profile's lane. **[checked]**
- Corner shortcuts differ per profile (count and which icon): see the profile guide and profile.json. Too many or an unlisted icon warns. **[checked]** System apps only (rules/craft.md). If a theme has fewer icons than the usual two, do not fill the gap with a widget.

# 6. Icons and effects

- Set icons.pack to a supported pack, never empty; shape, effect and texture come from the profile's lane. **[checked]**
- Clock effects (glass, textures, materials) belong to the profiles that own them, optional, at most 1 theme in 4, never two in a row, texture or effect not both. **[checked]**

# 7. Variety (100 themes per account per month)

- No more than 15 themes of one archetype per account per month; no two consecutive themes with the same clock layout; different digit font, alignment, dy, date placement, gauge style and position, unlock skin; a different main colour family from the previous three.
- Every theme is crafted by hand from its own wallpaper. Never assign fonts, layouts or treatments by quota or script. Show a batch in groups of 10 for approval.
- In one batch no two themes share more than one of: clock structure, font pairing, widget family, unlock skin, effect. No widget family repeats inside a batch of ten unless the look is clearly different. Across the last three batches the same widget family and font may not repeat on the same account. **[guide]**
- Similarity: validate_spec warns at 0.50 against an earlier theme and 0.35 against the starter. Treat a warning as a stop and change one real thing (widget set, shape, skin, position), not just a colour. **[checked]**
- Across accounts in a month, no two themes share an archetype and clock position on the same wallpaper subject. Inside a profile no clock font twice in a batch of ten; the wallpaper's art and the widget family must agree (a glass stats pill on a claymation wallpaper is a lane break). Compare one contact sheet per account per batch side by side before showing the designer. **[guide]**

# 8. Studying others, output

- Study layout, spacing, proportion and colour only. Never reproduce a design or use licensed or licensed-looking characters (cartoon, anime, toy, film, sports teams, brands). When a standard seems missed, study the reference group again (rules/lockscreen-analysis.md) before changing these rules.
- Build with week (and folder); themes go to THEMES/Week<week>. Do not pass out_dir. Never write into the repository.
- Catalogue gaps to ask for as new widget templates: a Giant Digits starter, a CLI depth step inside build_theme, live to-do and note cards.

# 9. Self-check (answer after each preview; redesign until all are yes)

1. Is the clock the first thing you see, much larger than any other element?
2. Is its style right for the wallpaper and the profile, never small by accident?
3. Is there empty space, with no card rows and no widget heap?
4. If the wallpaper has a clean subject, is depth used with 60 percent of each digit visible?
5. Is the date a tiny single line or a vertical stack?
6. Is the widget one lockup with the clock, not floating, with the profile's shortcut count?
7. Do the colours come from the wallpaper (one or two), with date and small text white unless a colour is really needed?
8. Does it differ from the last five themes in structure, font, widget family and skin?
9. Would it sit among the Evanc, Geometry and Anay lockscreens without looking weaker?

# 10. Keeping these rules tidy

- Designer feedback about one profile goes in `profiles/<user>/lessons.md` (or its guide when it is a standing rule), never here. Change this file only for something that applies to every profile.
- Do not add "Update to section N" patches. Edit the rule where it lives, and keep each file short (core under 100 lines of rules, a profile guide under 80).
- Lane data goes in profile.json so it is checked; prose here must not duplicate it.
