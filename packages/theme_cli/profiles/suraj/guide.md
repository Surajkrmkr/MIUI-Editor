# suraj

Own sets only. Never a shared builtin set or another profile's: every set comes from a tool called with user=suraj. Lane data is in profile.json and rules/font-sheets/assignment.json; validate_spec warns on a break. Take sizes, positions and colours from the tools and the preview, not from numbers written here.

## Fewest widgets that suit the wallpaper

Look at the wallpaper first (analyze_wallpaper, view_wallpaper). The default is the clock alone plus the date it needs. Add a widget only when the wallpaper has a calm place for it and it says something the clock does not. Zero to two widgets is normal; three is the limit. Busy art gets the clock only.

Choose the one clock idea:

- **Digital:** list_layouts and apply_layout for the arrangement, or a ready set from list_clock_sets / get_clock_set (user=suraj). Resize and recolour it for the wallpaper.
- **Analog:** an analogClock style from list_widget_styles / get_widget_style, when the art is round, retro, technical or calm enough for a dial. Then no hour and minute digits, and a date only if required.
- Weekday and month (weekClock, monthClock, dateClock, or the date text) only when the design needs them; one line is usually enough.

Then at most two of these, each from his own sets and each locked onto the clock (rules/craft.md "Lockup"):

- **Gauge:** a gaugeSet style from list_widget_styles (his 10 gauge looks; gaugeSet looks belong to him only), or a battery set (list_battery_sets) for a plain ring.
- **Calendar:** a calendarGrid style from list_widget_styles, when the day or month is the point.
- **Weather:** a weather set (list_weather_sets), when the wallpaper is about weather or sky.
- **Shortcuts:** a shortcutSet style from list_widget_styles, in one bottom corner, only when the wallpaper leaves the corner clear. No loose corner icons.

Rotate the widget family from one theme to the next. Pick by what the wallpaper shows, not by habit: calm sky, weather or battery; paper, craft or planner art, a calendar; dials, tech or retro art, an analog clock.

## Clock look

- Font from the catalog THEMES/fonts/info/Font_Collection_Report.csv (contact sheet THEMES/fonts/info/Font_Preview_Contact_Sheet.png), only OFL fonts with quality score 8.5 or higher and the families in assignment.json. Any other catalog font needs the designer's confirmation. Moderniz is never used (its licence bans modification).
- Match the font to the art: elegant or fashion art wants a serif, bold photo or street art a tall condensed face, HUD or dark tech a technical face, desert or space a wide poster face, pastel sky a soft rounded face. Preview the digits on the wallpaper before settling.
- Digits sit clear of each other; check the widest times (00:00, 12:48) in the preview. Space by the visible letter shapes, not the element boxes.
- No outline stroke and no offset shadow on his clocks. A lean or the dots texture only for bold pop and street art.
- Date and small text are white unless a colour is needed (rules/craft.md "Colour").

## Shortcuts and unlock

- No corner icons unless the designer asks; then a shortcutSet from his own styles. No torch button: it did not work on the designer's phone.
- Home screen icons: icons.pack is u1, his own vector pack, and no other. Looks: shapes squircle, circle, leaf, clover, scallop, arch; effects gloss, softUi, chrome, aurora; textures grain, linen, grid, marble, topographic, paper. Keep them quiet and match the wallpaper.
- Unlock: swipeUpUnlock is always there. Beside it you may add one more control from his own styles: a tapToUnlock style, or a slideToUnlock style (swipe right). Pick by the wallpaper and keep the swipe area clear; one extra control at most. Both styles are listed by list_widget_styles.
