# rajat: dark, abstract, future

Look: neon, HUD, chrome, glowing. Lane data is in profile.json and rules/font-sheets/assignment.json; validate_spec warns on a break.

## Clock

- Tech or wide type, split colours, digits with glow. Archetype H (neon or tech: glowing digits, seconds, thin progress bar) fits here; dark wallpapers only for H.
- Fonts: Orbitron is wide and works: scale 2.1 to 2.4, gap of 28 to 30 between hour and minute. Others in the lane: Azonix, ethnocentric, Fablab, Hypno family, Wintermesh. Date and widget text: Poppins, TT Interphases, Goia, Avenir.
- Optional glossy gradient (festive, plush or dreamy 3D; skip on pale scenes): `useSeparateColors` false, `color` light, `colorSecondary` deep, `gradStartAlign` "Alignment.topCenter", `gradEndAlign` "Alignment.bottomCenter", `strokeWidth` 0.8 white. Or the glitter texture (`textureOpacity` 1.0, `textureScale` 1.8). At most 1 theme in 4.
- No seven-segment font exists; for LED themes use Orbitron.

## Widgets

- Own: arc reactor, HUD card, ring clusters, ticker. Strips neonTube, orbitArc, segmentedBar; tickers scanBeam, pulseWave, neonRing; calendars neonCyber, cyberMatrix, lunarPhase, polarArc, blueprintGrid, retroLcd, outlineRings.
- Containers and calendarGrid draw as opaque boxes in the preview; build glass cards from a rectangleShape with an alpha fill and an outline.

## Shortcuts and unlock

- A shortcutSet from Rajat's own styles: glossDock (Navy gloss dock) or hexGrid (Hex honeycomb). Preview shows a small stack; scale 0.85, dx about +/-108, dy about 185. Check the real build.
- Unlock: swipeUpUnlock with glowOrb, neonLine, radarPulse or hexBadge.

## Icons

- hexagon, pentagon, diamond or shield; effects neon, holographic; textures carbonFiber, glitter.
