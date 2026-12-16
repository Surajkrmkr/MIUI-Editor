# Widget lanes per designer account

Goal: an auditor comparing two accounts must see different toolboxes, not one person with one kit.
A lane is exclusive. Never use an item from another account's lane. Inside one account, rotate within the lane and obey Rules.md section 22 (no repeat family in a batch).
Enum names are the theme-cli spec values. Each account also keeps its own saved clock sets, weather sets, battery sets and widget styles (list_users, list_clock_sets, list_weather_sets, list_battery_sets, list_widget_styles with user=<account>); use only that account's own.

| Item                          | Piyush KPV (cinematic realism)                                      | Risecraft (handmade)                                                     | Abhishek (illustration, folk)                                             | Rajat (dark, abstract, future)                                                      |
| ----------------------------- | ------------------------------------------------------------------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Look                          | Glass, photographic, restrained, instrument-like                    | Soft, tactile, warm, paper and clay                                      | Flat poster, bold, printed, graphic                                       | Neon, HUD, chrome, glowing                                                          |
| Gauges                        | tickDial, halfDial, compassRose                                     | pieFill, openArc                                                         | bezelBold, segmentRing                                                    | neonOrbit, fullRing, glassDisc                                                      |
| Day strip                     | glassPills, underlineTabs, dotIndicator, fadeCarousel               | softClay, circleBadges, calendarTear                                     | neoBrutal, bracketMono, outlineCapsules, dateStack                        | neonTube, orbitArc, segmentedBar                                                    |
| Ticker                        | rulerTicks, focusLens, dialArc                                      | progressTrack, glowLine                                                  | odometer, perspectiveFloor                                                | scanBeam, pulseWave, neonRing                                                       |
| Calendar                      | glassCard, minimalDots, windowChrome, monolith, classic, pillColumn | notebookSpiral, tearOff, washiTape, postageStamp, chalkboard, ticketStub | neoBrutalism, editorial, graphPaper, ledger, abstractGeometric, bentoGrid | neonCyber, cyberMatrix, lunarPhase, polarArc, blueprintGrid, retroLcd, outlineRings |
| Unlock skin                   | liquidGlass, dialKnob, ringButton, classic                          | insetTile, gemDiamond, waveTrack                                         | stairSteps, waveNotch                                                     | glowOrb, neonLine, radarPulse, hexBadge                                             |
| Icon shapes                   | squircle, circle, square, pill                                      | cookie4, cookie7, scallop, clover, flower, heart, leaf                   | sunny, burst, arch, blob                                                  | hexagon, pentagon, diamond, shield                                                  |
| Icon effects                  | liquidGlass, glass, gloss, spotlight                                | clay, softUi, gold                                                       | none, bevel                                                               | neon, holographic, chrome, aurora                                                   |
| Icon textures                 | grain, brushedMetal, marble, concrete, waves                        | paper, linen, wood, leather, terrazzo                                    | halftone, dots, stripes, grid                                             | carbonFiber, topographic, glitter                                                   |
| Clock structure               | One-line or stacked, thin or medium grotesque, glass digits allowed | Serif or soft rounded, centred, date in serif italic                     | Heavy condensed poster type, offset colour blocks                         | Tech or wide type, split colours, digits with glow                                  |
| Widgets that are theirs alone | Glass stats pill, music glass card, dock row                        | Date plate, ribbon or tag, notebook cards                                | Poster strip, stamp, price-tag cards                                      | Arc reactor, HUD card, ring clusters, ticker                                        |

Counts: each shared enum is fully partitioned (gauges 10, day strips 14, tickers 10, calendars 25, shapes 19, effects 13, textures 17) with no value in two accounts.

Rules

1. Check the lane table before choosing anything; if an item is not in the account's lane, do not use it.
2. Piyush KPV and Risecraft have 20 saved clock sets each; Abhishek and Rajat have 4. For those two, build new clock structures from elements and rotate fonts, so 100 themes do not repeat the same four.
3. Fonts: no font pairing may appear in two accounts in one month. Fix the font lists per account in the next pass using list_fonts.
4. Reference sheet: save one contact sheet per account per batch and compare the four side by side before showing the designer. If two accounts look interchangeable, rework the one that breaks its lane.
5. Wallpaper lane and widget lane must agree: a glass stats pill on a claymation wallpaper is a lane break.
6. Suraj: use only Suraj's own gauge, calendar, analog, unlock and shortcut styles (list_widget_styles with user=suraj). No shared builtin set and no other account's set.

Open items

- Verify the calendar and unlock lists with get_spec_schema, because only some values were checked.

## Lockscreen shortcut icons per profile

The corner app icons are not the same for every profile. Count and which icons are fixed per profile; swipe-up unlock stays in every theme.

| Profile   | Corner icons | Which                                                                                                                                              |
| --------- | ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| piyush    | 2            | settingIcon left, cameraIcon right                                                                                                                 |
| suraj     | none         | No corner icons by default. Only when the designer asks: shortcutSet from Suraj's own styles (builtin-shortcuts-suraj-studio) in one bottom corner |
| risecraft | 1            | themeIcon, bottom left only                                                                                                                        |
| abhishek  | shortcut set | shortcutSet from Abhishek's own styles: candyCapsule (light art) or darkDock (dark art), floating, 3 apps in a vertical stack in a bottom corner   |
| annapurna | 1            | galleryIcon, bottom centre-left (dx -100)                                                                                                          |
| rajat     | shortcut set | shortcutSet from Rajat's own styles: glossDock (Navy gloss dock) or hexGrid (Hex honeycomb)                                                        |
| subhangi  | 0            | none, only the swipe-up unlock                                                                                                                     |

Use system icons only (rules section 5). If a theme has fewer than two icons, do not fill the gap with another widget; leave it clear. Known icon types from list_widgets: dialerIcon, cameraIcon, galleryIcon (messagesIcon is not in the list; check before using). Counts for suraj, subhangi and annapurna are provisional like their fonts.

Update: the phone icon is no longer used as a corner shortcut; use settingIcon or themeIcon instead. Both types exist in the spec schema.

Update: Abhishek and Rajat use icon sets (shortcutSet) instead of single corner icons. Preview shows the set as a small vertical stack; scale 0.85, dx about +/-108, dy about 185 sits it in a bottom corner. Check the real build for the look.

## Clock textures and effects

Reserved per profile and optional: see font-effects-lanes.md in this folder. That table covers clock digits; the icon textures above are unchanged.
