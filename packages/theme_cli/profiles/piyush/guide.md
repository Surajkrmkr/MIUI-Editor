# piyush: cinematic realism

Look: glass, photographic, restrained, instrument-like. Lane data (strips, skins, icon looks, fonts) is in profile.json and rules/font-sheets/assignment.json; validate_spec warns on a break.

## Clock

- Default idea: giant condensed digits (rules/craft.md "Giant digits"). Archetypes: A one-line, B stacked, I depth (target 30 percent of a batch), C thin top-third for busy art.
- Frosted glass is this profile's signature: `isWallpaperGlass` true, `glassEdgeLight`, `glassRim` 0.35 to 0.5, colour white or cream at alpha F5. Use it on photos, scenery and dark calm art. On pale or busy art use dark ink digits with `useSeparateColors`.
- Optional textures on bold digits: grain (film, desert), marble (still life, food), concrete (street, architecture), brushedMetal (night city, vehicles). At most 1 theme in 4, never two in a row, texture or glass, not both.
- Clock fonts: tall condensed first (PPRightGothic-Compact*, Tungsten, Oswald-*), serif-like Swansea/Monainn for calm art. Date: Gilroy or HelveticaNeue, never the digit face.

## Widgets

- One lockup with the clock: a battery set ring (gaugeSet looks belong to suraj only) or an info row (rules/craft.md "Info row"). Other families in lane: glassPills / underlineTabs strips, rulerTicks tickers, glassCard calendars.
- Own widgets: glass stats pill (rectangleShape with alpha fill plus batteryLevel, weatherTemp, weatherHumidity), music glass card, dock row.

## Shortcuts and unlock

- Two corner icons: settingIcon left, cameraIcon right (dy 238). System apps only.
- Unlock: swipeUpUnlock with skin liquidGlass, dialKnob, ringButton or classic.

## Icons

- Square or pill with liquidGlass, glass or spotlight; textures brushedMetal, concrete, waves.
