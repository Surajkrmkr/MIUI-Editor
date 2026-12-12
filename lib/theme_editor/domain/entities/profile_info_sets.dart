import 'package:flutter/material.dart';
import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';
import 'info_set_builder.dart';

// ══════════════════════════════════════════════════════════════════════════════
// ── SUBHANGI (Soft Aesthetic, Kawaii, Pastel, Frosted Glass, Dreamy) ──────────
// ══════════════════════════════════════════════════════════════════════════════

final subhangiWeatherSets = <ClockSetPreset>[
  // 1. Dream Cloud: Puffy cloud silhouette with soft pink fill
  buildWeatherPreset(
    id: 'weather-set-subhangi-cloud',
    name: 'Dream Cloud',
    user: 'subhangi',
    background: const Color(0xFF1E1528),
    design: (b) {
      b.rect(0, 4, 126, 42, r: 21, fill: const Color(0x35F472B6), line: const Color(0x60F472B6), lineW: 1.5);
      b.disc(-28, -6, 42, fill: const Color(0x30F472B6));
      b.disc(12, -12, 50, fill: const Color(0x35F472B6));
      b.icon(-34, 0, 0.75);
      b.text(ElementType.weatherTemp, 4, -4, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Nunito');
      b.text(ElementType.weatherDesc, 4, 11, 8.5, const Color(0xFFF9A8D4), weight: FontWeight.w600, font: 'gf:Nunito');
      b.text(ElementType.weatherCity, 42, -4, 8.5, Colors.white70, weight: FontWeight.w500);
      b.text(ElementType.weatherTemperatureRange, 42, 9, 7.5, Colors.white38);
    },
  ),

  // 2. Sakura Stamp: Scalloped postage stamp in cherry blossom pink
  buildWeatherPreset(
    id: 'weather-set-subhangi-sakura',
    name: 'Sakura Stamp',
    user: 'subhangi',
    background: const Color(0xFF261824),
    design: (b) {
      b.rect(0, 0, 88, 70, r: 16, fill: const Color(0x28F43F5E), line: const Color(0x70FDA4AF), lineW: 1.8);
      b.icon(0, -16, 0.85);
      b.text(ElementType.weatherTemp, 0, 8, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
      b.rect(0, 26, 68, 14, r: 7, fill: const Color(0x40FB7185));
      b.text(ElementType.weatherDesc, 0, 26, 7.5, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 3. Pastel Bubbles: Three floating connected pastel spheres
  buildWeatherPreset(
    id: 'weather-set-subhangi-bubbles',
    name: 'Pastel Bubbles',
    user: 'subhangi',
    background: const Color(0xFF141926),
    design: (b) {
      // Main temp bubble (pink)
      b.disc(-24, 0, 56, fill: const Color(0x35F472B6), line: const Color(0x80F472B6), lineW: 1.5);
      b.text(ElementType.weatherTemp, -24, -4, 16, Colors.white, weight: FontWeight.w700, font: 'gf:Quicksand');
      b.text(ElementType.weatherDesc, -24, 12, 7.5, const Color(0xFFFBCFE8), weight: FontWeight.w600);
      // Top humidity bubble (cyan)
      b.disc(24, -16, 36, fill: const Color(0x3567E8F9), line: const Color(0x8067E8F9), lineW: 1.2);
      b.text(ElementType.weatherHumidity, 24, -16, 10, Colors.white, weight: FontWeight.w700);
      // Bottom AQI bubble (mint)
      b.disc(24, 18, 32, fill: const Color(0x356EE7B7), line: const Color(0x806EE7B7), lineW: 1.2);
      b.text(ElementType.weatherAqi, 24, 18, 8, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 4. Ribbon Bookmark: Vertical tag with top notch and soft peach tones
  buildWeatherPreset(
    id: 'weather-set-subhangi-ribbon',
    name: 'Peach Ribbon Tag',
    user: 'subhangi',
    background: const Color(0xFF241C1A),
    design: (b) {
      b.rect(0, 0, 94, 76, r: 18, fill: const Color(0x28FB923C), line: const Color(0x60FDBA74), lineW: 1.4);
      b.disc(0, -26, 10, fill: const Color(0x40FDBA74));
      b.icon(-22, -4, 0.75);
      b.text(ElementType.weatherTemp, 16, -4, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
      b.rect(0, 22, 74, 1.2, fill: const Color(0x35FDBA74));
      b.text(ElementType.weatherCity, -16, 28, 8, Colors.white70, weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, 20, 28, 8, const Color(0xFFFED7AA), weight: FontWeight.w600);
    },
  ),

  // 5. Strawberry Milk: Cute carton-inspired aesthetic card
  buildWeatherPreset(
    id: 'weather-set-subhangi-milk',
    name: 'Strawberry Milk',
    user: 'subhangi',
    background: const Color(0xFF221620),
    design: (b) {
      b.rect(0, 0, 128, 50, r: 14, fill: const Color(0xFFFFF1F2).withValues(alpha: 0.12), line: const Color(0xFFFDA4AF).withValues(alpha: 0.5), lineW: 1.5);
      b.rect(-38, 0, 36, 36, r: 10, fill: const Color(0xFFFB7185).withValues(alpha: 0.25));
      b.icon(-38, 0, 0.7);
      b.text(ElementType.weatherTemp, 8, -6, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Nunito');
      b.text(ElementType.weatherDesc, 8, 10, 8.5, const Color(0xFFFECDD3), weight: FontWeight.w600);
      b.text(ElementType.weatherCity, 42, -6, 8, Colors.white60);
      b.text(ElementType.weatherTemperatureRange, 42, 8, 7.5, const Color(0xFFFDA4AF));
    },
  ),

  // 6. Lavender Glow: Frosted glowing pill with divider
  buildWeatherPreset(
    id: 'weather-set-subhangi-lavender',
    name: 'Lavender Glow',
    user: 'subhangi',
    background: const Color(0xFF1B162C),
    design: (b) {
      b.rect(0, 0, 136, 42, r: 21, fill: const Color(0x28A855F7), line: const Color(0x70C084FC), lineW: 1.8);
      b.icon(-46, 0, 0.68);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w700, font: 'gf:Quicksand');
      b.rect(10, 0, 1.2, 24, fill: const Color(0x40C084FC));
      b.text(ElementType.weatherDesc, 38, -5, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w600);
      b.text(ElementType.weatherHumidity, 38, 9, 8, Colors.white70);
    },
  ),

  // 7. Cozy Window: Arch window silhouette in honey vanilla
  buildWeatherPreset(
    id: 'weather-set-subhangi-window',
    name: 'Cozy Window',
    user: 'subhangi',
    background: const Color(0xFF262018),
    design: (b) {
      b.rect(0, 6, 82, 54, r: 16, fill: const Color(0x22FDE047), line: const Color(0x60FEF08A), lineW: 1.4);
      b.disc(0, -18, 44, fill: const Color(0x25FDE047), line: const Color(0x60FEF08A), lineW: 1.4);
      b.icon(0, -10, 0.75);
      b.text(ElementType.weatherTemp, 0, 14, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
      b.text(ElementType.weatherDesc, 0, 27, 7.5, const Color(0xFFFEF08A), weight: FontWeight.w600);
    },
  ),

  // 8. Buttercup Dual Pill: Two conjoined candy pills
  buildWeatherPreset(
    id: 'weather-set-subhangi-buttercup',
    name: 'Buttercup Dual Pill',
    user: 'subhangi',
    background: const Color(0xFF181C24),
    design: (b) {
      // Left pill (sunny buttercup)
      b.rect(-34, 0, 62, 38, r: 19, fill: const Color(0x35FDE047), line: const Color(0x70FEF08A), lineW: 1.2);
      b.icon(-46, 0, 0.6);
      b.text(ElementType.weatherTemp, -20, 0, 13, Colors.white, weight: FontWeight.w800);
      // Right pill (baby blue)
      b.rect(34, 0, 62, 38, r: 19, fill: const Color(0x3038BDF8), line: const Color(0x707DD3FC), lineW: 1.2);
      b.text(ElementType.weatherCity, 34, -6, 8, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherHumidity, 34, 8, 8, const Color(0xFFBAE6FD));
    },
  ),

  // 9. Starlight Violet Pod: Dark velvet with cute dot constellation
  buildWeatherPreset(
    id: 'weather-set-subhangi-starlight',
    name: 'Starlight Pod',
    user: 'subhangi',
    background: const Color(0xFF130E1F),
    design: (b) {
      b.rect(0, 0, 118, 52, r: 18, fill: const Color(0x306B21A8), line: const Color(0x60D8B4FE), lineW: 1.5);
      b.disc(-44, -14, 4, fill: const Color(0xFFF472B6));
      b.disc(44, 14, 5, fill: const Color(0xFF67E8F9));
      b.disc(38, -16, 3, fill: const Color(0xFFFDE047));
      b.icon(-24, 0, 0.75);
      b.text(ElementType.weatherTemp, 14, -6, 16, Colors.white, weight: FontWeight.w700, font: 'gf:Quicksand');
      b.text(ElementType.weatherDesc, 14, 11, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w600);
    },
  ),

  // 10. Peach Polaroid: Mini polaroid frame with pastel photo inset
  buildWeatherPreset(
    id: 'weather-set-subhangi-polaroid',
    name: 'Peach Polaroid',
    user: 'subhangi',
    background: const Color(0xFF221A18),
    design: (b) {
      b.rect(0, 0, 80, 82, r: 10, fill: const Color(0x28FFFFFF), line: const Color(0x50FFFFFF), lineW: 1.2);
      b.rect(0, -12, 64, 46, r: 6, fill: const Color(0x35FB923C));
      b.icon(0, -12, 0.8);
      b.text(ElementType.weatherTemp, -12, 24, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
      b.text(ElementType.weatherCity, 16, 24, 8, const Color(0xFFFED7AA), weight: FontWeight.w600);
    },
  ),

  // 11. Mint Blossom Strip: Ultra-wide slim pastel mint capsule
  buildWeatherPreset(
    id: 'weather-set-subhangi-mint',
    name: 'Mint Blossom Strip',
    user: 'subhangi',
    background: const Color(0xFF12221D),
    design: (b) {
      b.rect(0, 0, 142, 34, r: 17, fill: const Color(0x2834D399), line: const Color(0x706EE7B7), lineW: 1.2);
      b.icon(-52, 0, 0.6);
      b.text(ElementType.weatherTemp, -24, 0, 13, Colors.white, weight: FontWeight.w700, font: 'gf:Nunito');
      b.rect(0, 0, 1, 18, fill: const Color(0x406EE7B7));
      b.text(ElementType.weatherDesc, 26, 0, 8.5, const Color(0xFFA7F3D0), weight: FontWeight.w600);
      b.text(ElementType.weatherAqi, 54, 0, 8, Colors.white70);
    },
  ),

  // 12. Marshmallow Cloud: Puffy stacked dual candy capsules
  buildWeatherPreset(
    id: 'weather-set-subhangi-marshmallow',
    name: 'Marshmallow Cloud',
    user: 'subhangi',
    background: const Color(0xFF1E1724),
    design: (b) {
      b.rect(0, -12, 108, 30, r: 15, fill: const Color(0x3538BDF8), line: const Color(0x607DD3FC), lineW: 1.2);
      b.icon(-34, -12, 0.55);
      b.text(ElementType.weatherCity, 8, -12, 8.5, Colors.white, weight: FontWeight.w700, font: 'gf:Quicksand');
      b.rect(0, 14, 114, 32, r: 16, fill: const Color(0x35F472B6), line: const Color(0x70F9A8D4), lineW: 1.2);
      b.text(ElementType.weatherTemp, -22, 14, 14, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 20, 14, 8.5, const Color(0xFFFBCFE8), weight: FontWeight.w600);
    },
  ),
];

final subhangiBatterySets = <ClockSetPreset>[
  // 1. Sakura Heart Arc: Sweeping pastel pink 270° arc
  buildBatteryPreset(
    id: 'battery-set-subhangi-heart-arc',
    name: 'Sakura Arc Gauge',
    user: 'subhangi',
    background: const Color(0xFF261824),
    design: (b) {
      b.disc(0, 0, 52, fill: const Color(0x20F472B6));
      b.arc(0, 0, 50, 5, color: const Color(0xFFF472B6), track: const Color(0x30F472B6), start: -45, sweep: 270);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
    },
  ),

  // 2. Pastel Candy: 4-segment candy power bar
  buildBatteryPreset(
    id: 'battery-set-subhangi-candy',
    name: 'Candy Power Bar',
    user: 'subhangi',
    background: const Color(0xFF1E1528),
    design: (b) {
      b.rect(0, 0, 118, 38, r: 19, fill: const Color(0x25C084FC), line: const Color(0x60E9D5FF), lineW: 1.2);
      b.bar(0, 6, 88, 5, color: const Color(0xFFC084FC), track: const Color(0x25FFFFFF));
      b.label('ENERGY', -20, -6, 7.5, const Color(0xFFE9D5FF), weight: FontWeight.w700, font: 'gf:Nunito');
      b.text(ElementType.batteryText, 24, -6, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 3. Potion Flask: Cute rounded bottle silhouette
  buildBatteryPreset(
    id: 'battery-set-subhangi-potion',
    name: 'Energy Potion',
    user: 'subhangi',
    background: const Color(0xFF1C192E),
    design: (b) {
      b.rect(0, -22, 22, 8, r: 3, fill: const Color(0x60FDBA74)); // Cork
      b.rect(0, 4, 64, 52, r: 24, fill: const Color(0x28A855F7), line: const Color(0x80C084FC), lineW: 1.6);
      b.arc(0, 4, 46, 3, color: const Color(0xFFC084FC), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 4, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Nunito');
    },
  ),

  // 4. Glow Pill: Glowing violet border capsule
  buildBatteryPreset(
    id: 'battery-set-subhangi-glow-pill',
    name: 'Lavender Pill',
    user: 'subhangi',
    background: const Color(0xFF181524),
    design: (b) {
      b.rect(0, 0, 112, 40, r: 20, fill: const Color(0x20A855F7), line: const Color(0x80C084FC), lineW: 1.8);
      b.arc(-30, 0, 26, 3.5, color: const Color(0xFFC084FC), track: const Color(0x25FFFFFF));
      b.label('POWER', 16, -6, 7.5, const Color(0xFFE9D5FF), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 16, 7, 13, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 5. Pastel Pearls: Cluster of pearls with central battery gauge
  buildBatteryPreset(
    id: 'battery-set-subhangi-pearls',
    name: 'Pastel Pearls',
    user: 'subhangi',
    background: const Color(0xFF162024),
    design: (b) {
      b.disc(-36, 0, 20, fill: const Color(0x3567E8F9));
      b.disc(36, 0, 20, fill: const Color(0x356EE7B7));
      b.disc(0, 0, 52, fill: const Color(0x28F472B6), line: const Color(0x70F9A8D4), lineW: 1.5);
      b.arc(0, 0, 44, 3, color: const Color(0xFFF472B6), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 6. Blush Semi Gauge: 180° semi-circular peach dial
  buildBatteryPreset(
    id: 'battery-set-subhangi-blush-gauge',
    name: 'Blush Semi Dial',
    user: 'subhangi',
    background: const Color(0xFF241C1A),
    design: (b) {
      b.arc(0, 10, 68, 6, color: const Color(0xFFFB923C), track: const Color(0x25FB923C), start: 180, sweep: 180);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Comfortaa');
    },
  ),

  // 7. Twin Petals: Dual concentric pastel arcs
  buildBatteryPreset(
    id: 'battery-set-subhangi-twin-petals',
    name: 'Twin Petals Arc',
    user: 'subhangi',
    background: const Color(0xFF221626),
    design: (b) {
      b.arc(0, 0, 56, 4, color: const Color(0xFFF472B6), track: const Color(0x20F472B6));
      b.arc(0, 0, 42, 3.5, color: const Color(0xFF67E8F9), track: const Color(0x2067E8F9));
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 8. Kawaii Squircle Badge: Mint badge with battery glyph
  buildBatteryPreset(
    id: 'battery-set-subhangi-mint-badge',
    name: 'Kawaii Mint Badge',
    user: 'subhangi',
    background: const Color(0xFF14241E),
    design: (b) {
      b.rect(0, 0, 92, 54, r: 16, fill: const Color(0x2834D399), line: const Color(0x706EE7B7), lineW: 1.4);
      b.rect(-24, 0, 22, 12, r: 3, line: Colors.white70, lineW: 1.2);
      b.rect(-12, 0, 2, 5, fill: Colors.white70);
      b.text(ElementType.batteryText, 16, 0, 15, Colors.white, weight: FontWeight.w800, font: 'gf:Quicksand');
    },
  ),

  // 9. Cloud Battery: Puffy pastel cloud with battery readout
  buildBatteryPreset(
    id: 'battery-set-subhangi-cloud-cell',
    name: 'Cloud Power Cell',
    user: 'subhangi',
    background: const Color(0xFF181C26),
    design: (b) {
      b.rect(0, 4, 102, 36, r: 18, fill: const Color(0x2838BDF8), line: const Color(0x607DD3FC), lineW: 1.2);
      b.disc(-24, -6, 32, fill: const Color(0x2538BDF8));
      b.disc(14, -10, 38, fill: const Color(0x2538BDF8));
      b.bar(0, 8, 76, 4, color: const Color(0xFF38BDF8), track: const Color(0x25FFFFFF));
      b.text(ElementType.batteryText, 0, -4, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 10. Pastel Neon Ring: Dual glowing neon circle
  buildBatteryPreset(
    id: 'battery-set-subhangi-neon-ring',
    name: 'Pastel Neon Ring',
    user: 'subhangi',
    background: const Color(0xFF141224),
    design: (b) {
      b.disc(0, 0, 56, line: const Color(0x40F472B6), lineW: 4);
      b.arc(0, 0, 56, 2, color: const Color(0xFF67E8F9), track: const Color(0x2567E8F9));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 11. Milk Dock: Horizontal bottom-dock pill in soft cream
  buildBatteryPreset(
    id: 'battery-set-subhangi-milk-dock',
    name: 'Soft Milk Dock',
    user: 'subhangi',
    background: const Color(0xFF261D22),
    design: (b) {
      b.rect(0, 0, 124, 34, r: 17, fill: const Color(0xFFFFF1F2).withValues(alpha: 0.15), line: const Color(0xFFFECDD3).withValues(alpha: 0.5), lineW: 1.2);
      b.bar(-12, 0, 68, 6, color: const Color(0xFFFB7185), track: const Color(0x25FFFFFF));
      b.text(ElementType.batteryText, 36, 0, 12, const Color(0xFFFECDD3), weight: FontWeight.w800);
    },
  ),

  // 12. Orbital Pearl: Delicate thin circle with satellite dots
  buildBatteryPreset(
    id: 'battery-set-subhangi-orbital-pearl',
    name: 'Orbital Pearl',
    user: 'subhangi',
    background: const Color(0xFF1E1728),
    design: (b) {
      b.disc(0, 0, 54, line: const Color(0x50C084FC), lineW: 1.2);
      b.disc(0, -27, 5, fill: const Color(0xFFF472B6));
      b.disc(27, 0, 4, fill: const Color(0xFF67E8F9));
      b.disc(0, 27, 5, fill: const Color(0xFFFDE047));
      b.disc(-27, 0, 4, fill: const Color(0xFF6EE7B7));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w700, font: 'gf:Comfortaa');
    },
  ),
];

// ══════════════════════════════════════════════════════════════════════════════
// ── RAJAT (Clean Minimal, Swiss Editorial, Monochrome, Modern Slate) ──────────
// ══════════════════════════════════════════════════════════════════════════════

final rajatWeatherSets = <ClockSetPreset>[
  // 1. Swiss Modular Grid: 2x2 modular matrix with 1px hairline dividers
  buildWeatherPreset(
    id: 'weather-set-rajat-grid',
    name: 'Swiss Modular Grid',
    user: 'rajat',
    background: const Color(0xFF0F1012),
    design: (b) {
      b.rect(0, 0, 114, 56, r: 8, fill: const Color(0x16FFFFFF), line: const Color(0x35FFFFFF), lineW: 1.0);
      b.rect(0, 0, 114, 1, fill: const Color(0x25FFFFFF));
      b.rect(0, 0, 1, 56, fill: const Color(0x25FFFFFF));
      b.icon(-28, -14, 0.7);
      b.text(ElementType.weatherTemp, 28, -14, 14, Colors.white, weight: FontWeight.w600, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherCity, -28, 14, 8, Colors.white70, weight: FontWeight.w600, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, 28, 14, 7.5, const Color(0xFF94A3B8), weight: FontWeight.w500);
    },
  ),

  // 2. Editorial Headline: Huge temperature with horizontal hairline rule
  buildWeatherPreset(
    id: 'weather-set-rajat-editorial',
    name: 'Editorial Headline',
    user: 'rajat',
    background: const Color(0xFF141518),
    design: (b) {
      b.text(ElementType.weatherTemp, -24, -8, 38, Colors.white, weight: FontWeight.w200, font: 'gf:Inter');
      b.icon(36, -8, 0.9);
      b.rect(0, 16, 120, 1.2, fill: const Color(0x60FFFFFF));
      b.text(ElementType.weatherCity, -34, 26, 8.5, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, 34, 26, 8.5, const Color(0xFF94A3B8), weight: FontWeight.w500);
    },
  ),

  // 3. Technical Telemetry: Single-line bracketed monospace strip
  buildWeatherPreset(
    id: 'weather-set-rajat-telemetry',
    name: 'Telemetry Row',
    user: 'rajat',
    background: const Color(0xFF0B0C0E),
    design: (b) {
      b.rect(0, 0, 136, 32, r: 4, fill: const Color(0x12FFFFFF), line: const Color(0x28FFFFFF), lineW: 0.8);
      b.label('[', -56, 0, 12, const Color(0xFF38BDF8), weight: FontWeight.w400);
      b.text(ElementType.weatherTemp, -34, 0, 12, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
      b.rect(-12, 0, 1, 14, fill: const Color(0x25FFFFFF));
      b.text(ElementType.weatherDesc, 14, 0, 8.5, const Color(0xFFE2E8F0), weight: FontWeight.w500);
      b.rect(40, 0, 1, 14, fill: const Color(0x25FFFFFF));
      b.text(ElementType.weatherAqi, 50, 0, 8, const Color(0xFF38BDF8), weight: FontWeight.w600);
      b.label(']', 60, 0, 12, const Color(0xFF38BDF8), weight: FontWeight.w400);
    },
  ),

  // 4. Slate Barometer: Horizontal slate bar with measurement rule
  buildWeatherPreset(
    id: 'weather-set-rajat-barometer',
    name: 'Slate Barometer',
    user: 'rajat',
    background: const Color(0xFF18191D),
    design: (b) {
      b.rect(0, 0, 128, 44, r: 6, fill: const Color(0x18FFFFFF), line: const Color(0x35FFFFFF), lineW: 1.0);
      b.text(ElementType.weatherTemp, -42, -5, 15, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherDesc, -42, 10, 7.5, const Color(0xFF94A3B8));
      b.rect(0, 0, 1, 26, fill: const Color(0x30FFFFFF));
      b.bar(36, -6, 52, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.text(ElementType.weatherCity, 36, 8, 8, Colors.white70, weight: FontWeight.w600);
    },
  ),

  // 5. Darkroom Card: High-contrast card with corner contrast block
  buildWeatherPreset(
    id: 'weather-set-rajat-darkroom',
    name: 'Darkroom Card',
    user: 'rajat',
    background: const Color(0xFF0C0D0E),
    design: (b) {
      b.rect(0, 0, 110, 54, r: 8, fill: const Color(0x20FFFFFF), line: const Color(0x40FFFFFF), lineW: 1.0);
      b.rect(-35, 0, 30, 46, r: 5, fill: Colors.white);
      b.icon(-35, 0, 0.65);
      b.text(ElementType.weatherTemp, 18, -8, 16, Colors.white, weight: FontWeight.w700, font: 'gf:Inter');
      b.text(ElementType.weatherCity, 18, 9, 8, const Color(0xFF94A3B8), weight: FontWeight.w500);
    },
  ),

  // 6. Vertical Split: Two tall slim contrast columns
  buildWeatherPreset(
    id: 'weather-set-rajat-split',
    name: 'Vertical Split',
    user: 'rajat',
    background: const Color(0xFF121316),
    design: (b) {
      // Left dark column
      b.rect(-30, 0, 56, 52, r: 6, fill: const Color(0x18FFFFFF), line: const Color(0x30FFFFFF), lineW: 1.0);
      b.icon(-30, -8, 0.75);
      b.text(ElementType.weatherDesc, -30, 12, 7.5, const Color(0xFF94A3B8), weight: FontWeight.w600);
      // Right light column
      b.rect(30, 0, 56, 52, r: 6, fill: const Color(0xFFE2E8F0));
      b.text(ElementType.weatherTemp, 30, -6, 17, const Color(0xFF0F1012), weight: FontWeight.w800, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherCity, 30, 12, 7.5, const Color(0xFF475569), weight: FontWeight.w700);
    },
  ),

  // 7. Precision Crosshair: Wireframe crosshair layout
  buildWeatherPreset(
    id: 'weather-set-rajat-crosshair',
    name: 'Precision Crosshair',
    user: 'rajat',
    background: const Color(0xFF0E0F11),
    design: (b) {
      b.disc(0, 0, 56, line: const Color(0x40FFFFFF), lineW: 1.0);
      b.rect(0, 0, 68, 1, fill: const Color(0x30FFFFFF));
      b.rect(0, 0, 1, 68, fill: const Color(0x30FFFFFF));
      b.icon(0, 0, 0.7);
      b.text(ElementType.weatherTemp, -44, -18, 10, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 44, 18, 8, const Color(0xFF94A3B8), weight: FontWeight.w600);
    },
  ),

  // 8. Basalt Monolith: Slim vertical pill in matte charcoal
  buildWeatherPreset(
    id: 'weather-set-rajat-monolith',
    name: 'Basalt Monolith',
    user: 'rajat',
    background: const Color(0xFF151619),
    design: (b) {
      b.rect(0, 0, 64, 76, r: 18, fill: const Color(0x1AFFFFFF), line: const Color(0x35FFFFFF), lineW: 1.2);
      b.icon(0, -20, 0.8);
      b.text(ElementType.weatherTemp, 0, 4, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Inter');
      b.rect(0, 18, 40, 1, fill: const Color(0x25FFFFFF));
      b.text(ElementType.weatherDesc, 0, 26, 7.5, const Color(0xFF94A3B8), weight: FontWeight.w500);
    },
  ),

  // 9. Swiss Typography Pill: Pure minimalist white pill
  buildWeatherPreset(
    id: 'weather-set-rajat-pill',
    name: 'Swiss Typo Pill',
    user: 'rajat',
    background: const Color(0xFF111214),
    design: (b) {
      b.rect(0, 0, 126, 36, r: 18, fill: const Color(0x18FFFFFF), line: const Color(0x45FFFFFF), lineW: 1.2);
      b.icon(-42, 0, 0.65);
      b.text(ElementType.weatherTemp, -14, 0, 14, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
      b.rect(12, 0, 1, 16, fill: const Color(0x30FFFFFF));
      b.text(ElementType.weatherCity, 38, 0, 8.5, const Color(0xFFCBD5E1), weight: FontWeight.w600);
    },
  ),

  // 10. Minimalist Quadrant: Circular dial with 4 tick marks
  buildWeatherPreset(
    id: 'weather-set-rajat-quadrant',
    name: 'Minimal Quadrant',
    user: 'rajat',
    background: const Color(0xFF0F1012),
    design: (b) {
      b.disc(0, 0, 58, line: const Color(0x45FFFFFF), lineW: 1.2);
      b.rect(0, -26, 1.2, 6, fill: Colors.white);
      b.rect(0, 26, 1.2, 6, fill: Colors.white);
      b.rect(-26, 0, 6, 1.2, fill: Colors.white);
      b.rect(26, 0, 6, 1.2, fill: Colors.white);
      b.icon(0, -6, 0.7);
      b.text(ElementType.weatherTemp, 0, 13, 11, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 11. Horizon Bar: Wide clean divider splitting big temp and city
  buildWeatherPreset(
    id: 'weather-set-rajat-horizon',
    name: 'Horizon Minimal',
    user: 'rajat',
    background: const Color(0xFF141519),
    design: (b) {
      b.text(ElementType.weatherTemp, 0, -14, 26, Colors.white, weight: FontWeight.w300, font: 'gf:Inter');
      b.rect(0, 6, 110, 1.5, fill: const Color(0xFF38BDF8));
      b.text(ElementType.weatherCity, -30, 17, 8, const Color(0xFF94A3B8), weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, 30, 17, 8, Colors.white70, weight: FontWeight.w500);
    },
  ),

  // 12. Basalt Slim Dock: Ultra-compact horizontal status row
  buildWeatherPreset(
    id: 'weather-set-rajat-dock',
    name: 'Basalt Slim Dock',
    user: 'rajat',
    background: const Color(0xFF0C0D0F),
    design: (b) {
      b.rect(0, 0, 134, 30, r: 6, fill: const Color(0x14FFFFFF), line: const Color(0x28FFFFFF), lineW: 0.8);
      b.icon(-48, 0, 0.55);
      b.text(ElementType.weatherTemp, -22, 0, 12, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 10, 0, 8, const Color(0xFF94A3B8), weight: FontWeight.w500);
      b.text(ElementType.weatherAqi, 48, 0, 8, const Color(0xFF2DD4BF), weight: FontWeight.w600);
    },
  ),
];

final rajatBatterySets = <ClockSetPreset>[
  // 1. Hairline Precision Ring: Fine 1.5px silver meter
  buildBatteryPreset(
    id: 'battery-set-rajat-hairline',
    name: 'Hairline Ring',
    user: 'rajat',
    background: const Color(0xFF0F1012),
    design: (b) {
      b.disc(0, 0, 52, line: const Color(0x20FFFFFF), lineW: 1.0);
      b.arc(0, 0, 52, 2.0, color: const Color(0xFFE2E8F0), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w600, font: 'gf:Space Grotesk');
    },
  ),

  // 2. Segmented Linear Metric: 8 distinct geometric segments
  buildBatteryPreset(
    id: 'battery-set-rajat-segments',
    name: 'Linear Metric',
    user: 'rajat',
    background: const Color(0xFF141518),
    design: (b) {
      b.rect(0, 0, 118, 36, r: 4, fill: const Color(0x14FFFFFF), line: const Color(0x30FFFFFF), lineW: 1.0);
      b.bar(0, 6, 96, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.label('SYS.PWR', -24, -6, 7.5, const Color(0xFF94A3B8), weight: FontWeight.w600, font: 'gf:Space Grotesk');
      b.text(ElementType.batteryText, 30, -6, 11, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 3. Technical Brackets: [ 84% ] in high-precision wireframe
  buildBatteryPreset(
    id: 'battery-set-rajat-brackets',
    name: 'Technical Brackets',
    user: 'rajat',
    background: const Color(0xFF0C0D0E),
    design: (b) {
      b.rect(0, 0, 88, 44, r: 4, fill: const Color(0x10FFFFFF), line: const Color(0x25FFFFFF), lineW: 1.0);
      b.rect(-38, 0, 2, 28, fill: const Color(0xFF38BDF8));
      b.rect(38, 0, 2, 28, fill: const Color(0xFF38BDF8));
      b.text(ElementType.batteryText, 0, 0, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
    },
  ),

  // 4. Semi-Sweep 180° Dial: Clean half-circle with baseline
  buildBatteryPreset(
    id: 'battery-set-rajat-semi-dial',
    name: '180° Baseline Dial',
    user: 'rajat',
    background: const Color(0xFF16171B),
    design: (b) {
      b.arc(0, 12, 68, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF), start: 180, sweep: 180);
      b.rect(0, 12, 68, 1, fill: const Color(0x30FFFFFF));
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w700, font: 'gf:Inter');
    },
  ),

  // 5. Graphite Pill: Minimalist charcoal capsule with inner track
  buildBatteryPreset(
    id: 'battery-set-rajat-graphite-pill',
    name: 'Graphite Capsule',
    user: 'rajat',
    background: const Color(0xFF111214),
    design: (b) {
      b.rect(0, 0, 108, 38, r: 19, fill: const Color(0x16FFFFFF), line: const Color(0x40FFFFFF), lineW: 1.2);
      b.arc(-28, 0, 24, 3, color: const Color(0xFF38BDF8), track: const Color(0x20FFFFFF));
      b.label('BAT', 14, -5, 7.5, const Color(0xFF94A3B8), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 14, 7, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 6. Crosshair Meter: Precision circular target meter
  buildBatteryPreset(
    id: 'battery-set-rajat-crosshair-meter',
    name: 'Crosshair Meter',
    user: 'rajat',
    background: const Color(0xFF0E0F12),
    design: (b) {
      b.disc(0, 0, 54, line: const Color(0x35FFFFFF), lineW: 1.0);
      b.rect(0, -24, 1, 8, fill: const Color(0xFF38BDF8));
      b.rect(0, 24, 1, 8, fill: const Color(0xFF38BDF8));
      b.rect(-24, 0, 8, 1, fill: const Color(0xFF38BDF8));
      b.rect(24, 0, 8, 1, fill: const Color(0xFF38BDF8));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
    },
  ),

  // 7. Pure Numeral with Accent Dot: Giant typographic minimalist
  buildBatteryPreset(
    id: 'battery-set-rajat-numeral',
    name: 'Pure Typo Numeral',
    user: 'rajat',
    background: const Color(0xFF0A0B0D),
    design: (b) {
      b.text(ElementType.batteryText, -8, 0, 36, Colors.white, weight: FontWeight.w200, font: 'gf:Inter');
      b.disc(32, 0, 6, fill: const Color(0xFF38BDF8));
    },
  ),

  // 8. Dual Horizon Track: Two parallel lines with enclosed bar
  buildBatteryPreset(
    id: 'battery-set-rajat-horizon-track',
    name: 'Dual Horizon Track',
    user: 'rajat',
    background: const Color(0xFF141519),
    design: (b) {
      b.rect(0, -12, 116, 1, fill: const Color(0x40FFFFFF));
      b.bar(0, 0, 96, 6, color: const Color(0xFFE2E8F0), track: const Color(0x18FFFFFF));
      b.rect(0, 12, 116, 1, fill: const Color(0x40FFFFFF));
      b.text(ElementType.batteryText, 0, 24, 11, Colors.white70, weight: FontWeight.w700);
    },
  ),

  // 9. Silicon Node Chip: Square chip outline with corner marks
  buildBatteryPreset(
    id: 'battery-set-rajat-node',
    name: 'Silicon Node',
    user: 'rajat',
    background: const Color(0xFF101114),
    design: (b) {
      b.rect(0, 0, 66, 52, r: 6, fill: const Color(0x15FFFFFF), line: const Color(0x35FFFFFF), lineW: 1.0);
      b.bar(0, -10, 46, 4, color: const Color(0xFF38BDF8), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 0, 9, 13, Colors.white, weight: FontWeight.w700, font: 'gf:Space Grotesk');
    },
  ),

  // 10. Offset Orbital Arc: Eccentric ring with status point
  buildBatteryPreset(
    id: 'battery-set-rajat-offset-orbit',
    name: 'Offset Orbit',
    user: 'rajat',
    background: const Color(0xFF0F1013),
    design: (b) {
      b.arc(0, 0, 52, 3, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.disc(24, -10, 4, fill: const Color(0xFF2DD4BF));
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 11. Vertical Power Tower: Slim vertical battery block
  buildBatteryPreset(
    id: 'battery-set-rajat-tower',
    name: 'Power Tower',
    user: 'rajat',
    background: const Color(0xFF15161A),
    design: (b) {
      b.rect(0, 0, 52, 68, r: 8, fill: const Color(0x16FFFFFF), line: const Color(0x35FFFFFF), lineW: 1.0);
      b.bar(0, -14, 34, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 0, 10, 14, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 12. Monolith Capsule: High-contrast compact dock
  buildBatteryPreset(
    id: 'battery-set-rajat-monolith-dock',
    name: 'Monolith Dock',
    user: 'rajat',
    background: const Color(0xFF0C0D0F),
    design: (b) {
      b.rect(0, 0, 122, 32, r: 6, fill: const Color(0x12FFFFFF), line: const Color(0x30FFFFFF), lineW: 1.0);
      b.bar(-18, 0, 64, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 36, 0, 11, Colors.white, weight: FontWeight.w800, font: 'gf:Space Grotesk');
    },
  ),
];

// ══════════════════════════════════════════════════════════════════════════════
// ── ABHISHEK (High-Energy, Neon Cyber, Dynamic Sport, Street) ─────────────────
// ══════════════════════════════════════════════════════════════════════════════

final abhishekWeatherSets = <ClockSetPreset>[
  // 1. Neon Blade: 45° chamfered polygon with electric amber
  buildWeatherPreset(
    id: 'weather-set-abhishek-blade',
    name: 'Neon Cyber Blade',
    user: 'abhishek',
    background: const Color(0xFF090A0F),
    design: (b) {
      b.rect(0, 0, 128, 44, r: 8, fill: const Color(0x20F59E0B), line: const Color(0xFFF59E0B), lineW: 1.6);
      b.icon(-40, 0, 0.75);
      b.text(ElementType.weatherTemp, -10, -5, 15, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.text(ElementType.weatherDesc, -10, 11, 8.5, const Color(0xFFF59E0B), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 38, -5, 8.5, Colors.white70, weight: FontWeight.w600);
      b.text(ElementType.weatherTemperatureRange, 38, 9, 7.5, Colors.white38);
    },
  ),

  // 2. Turbo HUD: Vehicle cockpit dashboard with tachometer arc
  buildWeatherPreset(
    id: 'weather-set-abhishek-turbo',
    name: 'Turbo Dashboard',
    user: 'abhishek',
    background: const Color(0xFF0C1017),
    design: (b) {
      b.arc(0, 8, 80, 5, color: const Color(0xFF06B6D4), track: const Color(0x3006B6D4), start: 160, sweep: 220);
      b.icon(0, -12, 0.75);
      b.text(ElementType.weatherTemp, 0, 10, 15, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.text(ElementType.weatherDesc, 0, 24, 8, const Color(0xFF06B6D4), weight: FontWeight.w700);
    },
  ),

  // 3. Velocity Strip: Slanted dynamic pill with neon lime meter
  buildWeatherPreset(
    id: 'weather-set-abhishek-velocity',
    name: 'Velocity Strip',
    user: 'abhishek',
    background: const Color(0xFF0A0F12),
    design: (b) {
      b.rect(0, 0, 136, 36, r: 10, fill: const Color(0x1884CC16), line: const Color(0xFF84CC16), lineW: 1.4);
      b.icon(-46, 0, 0.68);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.text(ElementType.weatherDesc, 18, 0, 8.5, const Color(0xFF84CC16), weight: FontWeight.w700);
      b.text(ElementType.weatherAqi, 50, 0, 8.5, Colors.white);
    },
  ),

  // 4. Laser Radar: Circular neon radar with concentric rings
  buildWeatherPreset(
    id: 'weather-set-abhishek-radar',
    name: 'Laser Cyan Radar',
    user: 'abhishek',
    background: const Color(0xFF080E18),
    design: (b) {
      b.disc(0, 0, 56, line: const Color(0x5006B6D4), lineW: 1.5);
      b.disc(0, 0, 36, line: const Color(0x3506B6D4), lineW: 1.0);
      b.icon(0, -8, 0.7);
      b.text(ElementType.weatherTemp, 0, 12, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 5. Nitro Dock: Glowing underglow sports dock
  buildWeatherPreset(
    id: 'weather-set-abhishek-nitro',
    name: 'Nitro Sport Dock',
    user: 'abhishek',
    background: const Color(0xFF120E1A),
    design: (b) {
      b.rect(0, 0, 126, 46, r: 10, fill: const Color(0x25A855F7), line: const Color(0xFFA855F7), lineW: 1.6);
      b.rect(0, 24, 100, 3, r: 1.5, fill: const Color(0xFFA855F7)); // Underglow
      b.icon(-36, -3, 0.75);
      b.text(ElementType.weatherTemp, -4, -5, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.text(ElementType.weatherDesc, -4, 9, 8, const Color(0xFFD8B4FE), weight: FontWeight.w700);
      b.text(ElementType.weatherHumidity, 38, -3, 9, Colors.white70);
    },
  ),

  // 6. Vector Wireframe HUD: Tactical corner brackets
  buildWeatherPreset(
    id: 'weather-set-abhishek-vector',
    name: 'Vector Tactical HUD',
    user: 'abhishek',
    background: const Color(0xFF090E0A),
    design: (b) {
      b.rect(0, 0, 116, 52, r: 4, fill: const Color(0x1684CC16), line: const Color(0x6084CC16), lineW: 1.0);
      b.rect(-50, -20, 10, 2, fill: const Color(0xFF84CC16));
      b.rect(-50, -20, 2, 10, fill: const Color(0xFF84CC16));
      b.rect(50, 20, 10, 2, fill: const Color(0xFF84CC16));
      b.rect(50, 20, 2, 10, fill: const Color(0xFF84CC16));
      b.icon(-26, 0, 0.75);
      b.text(ElementType.weatherTemp, 16, -6, 15, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherCity, 16, 10, 8, const Color(0xFFBEF264), weight: FontWeight.w700);
    },
  ),

  // 7. Apex Dual: Split blaze orange & carbon card
  buildWeatherPreset(
    id: 'weather-set-abhishek-apex-split',
    name: 'Apex Dual Split',
    user: 'abhishek',
    background: const Color(0xFF140D0A),
    design: (b) {
      b.rect(0, -12, 120, 26, r: 8, fill: const Color(0xFFFF5722));
      b.icon(-38, -12, 0.6);
      b.text(ElementType.weatherCity, 8, -12, 9, Colors.white, weight: FontWeight.w800, font: 'gf:Oswald');
      b.rect(0, 16, 120, 30, r: 8, fill: const Color(0x25FF5722), line: const Color(0x60FF5722), lineW: 1.2);
      b.text(ElementType.weatherTemp, -24, 16, 14, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherDesc, 22, 16, 8.5, const Color(0xFFFFCCBC), weight: FontWeight.w700);
    },
  ),

  // 8. Cyber Capsule: Dual neon purple & electric blue capsule
  buildWeatherPreset(
    id: 'weather-set-abhishek-capsule',
    name: 'Cyber Capsule',
    user: 'abhishek',
    background: const Color(0xFF0F0B18),
    design: (b) {
      b.rect(0, 0, 130, 40, r: 20, fill: const Color(0x2038BDF8), line: const Color(0xFF38BDF8), lineW: 1.6);
      b.icon(-42, 0, 0.7);
      b.text(ElementType.weatherTemp, -12, 0, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.rect(14, 0, 1.5, 20, fill: const Color(0xFFA855F7));
      b.text(ElementType.weatherDesc, 40, 0, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w700);
    },
  ),

  // 9. Hyper Ring: 300° neon sweep with center icon
  buildWeatherPreset(
    id: 'weather-set-abhishek-hyper-ring',
    name: 'Hyper Ring HUD',
    user: 'abhishek',
    background: const Color(0xFF080C14),
    design: (b) {
      b.arc(0, 0, 58, 4.5, color: const Color(0xFFF59E0B), track: const Color(0x25F59E0B), start: -60, sweep: 300);
      b.icon(0, -6, 0.72);
      b.text(ElementType.weatherTemp, 0, 12, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 10. Overdrive Wing: Curved aerodynamic telemetry
  buildWeatherPreset(
    id: 'weather-set-abhishek-overdrive',
    name: 'Overdrive Wing',
    user: 'abhishek',
    background: const Color(0xFF100A14),
    design: (b) {
      b.rect(0, 0, 126, 42, r: 12, fill: const Color(0x20EF4444), line: const Color(0xFFEF4444), lineW: 1.5);
      b.rect(-34, 0, 4, 28, r: 2, fill: const Color(0xFFEF4444));
      b.text(ElementType.weatherTemp, -4, -5, 15, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
      b.text(ElementType.weatherDesc, -4, 10, 8, const Color(0xFFFCA5A5), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 38, 0, 8.5, Colors.white70);
    },
  ),

  // 11. Matrix Station: Dark carbon tile with glowing grid readout
  buildWeatherPreset(
    id: 'weather-set-abhishek-matrix',
    name: 'Matrix Telemetry',
    user: 'abhishek',
    background: const Color(0xFF060B12),
    design: (b) {
      b.rect(0, 0, 106, 54, r: 10, fill: const Color(0x2006B6D4), line: const Color(0xFF06B6D4), lineW: 1.4);
      b.icon(-26, -10, 0.75);
      b.text(ElementType.weatherTemp, 18, -10, 15, Colors.white, weight: FontWeight.w900);
      b.bar(0, 12, 84, 4, color: const Color(0xFF06B6D4), track: const Color(0x2006B6D4));
    },
  ),

  // 12. Ignite Blaze Tile: High-energy orange sports card
  buildWeatherPreset(
    id: 'weather-set-abhishek-ignite',
    name: 'Ignite Blaze Card',
    user: 'abhishek',
    background: const Color(0xFF160B08),
    design: (b) {
      b.rect(0, 0, 130, 36, r: 8, fill: const Color(0x25FF5722), line: const Color(0xFFFF5722), lineW: 1.6);
      b.icon(-46, 0, 0.65);
      b.text(ElementType.weatherTemp, -18, 0, 14, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherDesc, 18, 0, 8.5, const Color(0xFFFFAB91), weight: FontWeight.w700);
      b.text(ElementType.weatherAqi, 48, 0, 8.5, const Color(0xFFFF5722), weight: FontWeight.w800);
    },
  ),
];

final abhishekBatterySets = <ClockSetPreset>[
  // 1. Arc Reactor: High-intensity neon cyan core
  buildBatteryPreset(
    id: 'battery-set-abhishek-reactor',
    name: 'Arc Reactor Core',
    user: 'abhishek',
    background: const Color(0xFF080E18),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x2006B6D4), line: const Color(0xFF06B6D4), lineW: 2.2);
      b.arc(0, 0, 44, 4, color: const Color(0xFF06B6D4), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
    },
  ),

  // 2. Nitro Tachometer: 270° dial with electric amber
  buildBatteryPreset(
    id: 'battery-set-abhishek-tacho',
    name: 'Nitro Tachometer',
    user: 'abhishek',
    background: const Color(0xFF120C06),
    design: (b) {
      b.arc(0, 0, 54, 5.5, color: const Color(0xFFF59E0B), track: const Color(0x25F59E0B), start: 135, sweep: 270);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
    },
  ),

  // 3. Racing Power Pack: 5-segment angled pack
  buildBatteryPreset(
    id: 'battery-set-abhishek-racing-pack',
    name: 'Racing Power Pack',
    user: 'abhishek',
    background: const Color(0xFF08120B),
    design: (b) {
      b.rect(0, 0, 122, 40, r: 8, fill: const Color(0x2084CC16), line: const Color(0xFF84CC16), lineW: 1.5);
      b.bar(0, 7, 98, 6, color: const Color(0xFF84CC16), track: const Color(0x25FFFFFF));
      b.label('RACE.PWR', -24, -6, 7.5, const Color(0xFFBEF264), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 32, -6, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 4. Turbo Turbine: Double concentric arcs
  buildBatteryPreset(
    id: 'battery-set-abhishek-turbine',
    name: 'Turbo Turbine',
    user: 'abhishek',
    background: const Color(0xFF0D0A16),
    design: (b) {
      b.arc(0, 0, 56, 5, color: const Color(0xFFA855F7), track: const Color(0x25A855F7));
      b.arc(0, 0, 42, 3.5, color: const Color(0xFF06B6D4), track: const Color(0x2006B6D4));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 5. Laser Capsule: Frosted capsule with cyan glow
  buildBatteryPreset(
    id: 'battery-set-abhishek-laser-capsule',
    name: 'Laser Capsule',
    user: 'abhishek',
    background: const Color(0xFF070F16),
    design: (b) {
      b.rect(0, 0, 116, 40, r: 20, fill: const Color(0x2006B6D4), line: const Color(0xFF06B6D4), lineW: 1.8);
      b.arc(-32, 0, 26, 4, color: const Color(0xFF06B6D4), track: const Color(0x25FFFFFF));
      b.label('LEVEL', 16, -6, 7.5, const Color(0xFF67E8F9), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 16, 8, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 6. Equalizer Stack: Vertical neon energy wave
  buildBatteryPreset(
    id: 'battery-set-abhishek-equalizer',
    name: 'Equalizer Stack',
    user: 'abhishek',
    background: const Color(0xFF14080F),
    design: (b) {
      b.rect(0, 0, 110, 46, r: 8, fill: const Color(0x18EF4444), line: const Color(0xFFEF4444), lineW: 1.4);
      b.rect(-34, 0, 6, 24, r: 3, fill: const Color(0xFFEF4444));
      b.rect(-24, 0, 6, 32, r: 3, fill: const Color(0xFFEF4444));
      b.rect(-14, 0, 6, 20, r: 3, fill: const Color(0xFFEF4444));
      b.text(ElementType.batteryText, 20, 0, 15, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 7. Apex Speedo: High-speed semi-circle dial
  buildBatteryPreset(
    id: 'battery-set-abhishek-speedo',
    name: 'Apex Speedo Dial',
    user: 'abhishek',
    background: const Color(0xFF140B06),
    design: (b) {
      b.arc(0, 10, 70, 7, color: const Color(0xFFFF5722), track: const Color(0x30FF5722), start: 180, sweep: 180);
      b.text(ElementType.batteryText, 0, 0, 15, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
    },
  ),

  // 8. Voltage Badge: Angled cyber badge with neon border
  buildBatteryPreset(
    id: 'battery-set-abhishek-volt-badge',
    name: 'Voltage Cyber Badge',
    user: 'abhishek',
    background: const Color(0xFF0F0B18),
    design: (b) {
      b.rect(0, 0, 104, 46, r: 8, fill: const Color(0x20A855F7), line: const Color(0xFFA855F7), lineW: 1.6);
      b.rect(-34, 0, 4, 30, r: 2, fill: const Color(0xFFF59E0B));
      b.label('VOLT', 4, -7, 8, const Color(0xFFE9D5FF), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 4, 8, 14, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 9. Dual Boost Arc: Interlocking amber & cyan arcs
  buildBatteryPreset(
    id: 'battery-set-abhishek-dual-boost',
    name: 'Dual Boost Arc',
    user: 'abhishek',
    background: const Color(0xFF0A0D14),
    design: (b) {
      b.arc(0, 0, 54, 4.5, color: const Color(0xFFF59E0B), track: const Color(0x25F59E0B), start: -60, sweep: 120);
      b.arc(0, 0, 54, 4.5, color: const Color(0xFF06B6D4), track: const Color(0x2506B6D4), start: 120, sweep: 120);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 10. Matrix Carbon Cell: Carbon fiber card with progress track
  buildBatteryPreset(
    id: 'battery-set-abhishek-matrix-cell',
    name: 'Matrix Carbon Cell',
    user: 'abhishek',
    background: const Color(0xFF090E08),
    design: (b) {
      b.rect(0, 0, 120, 36, r: 6, fill: const Color(0x1884CC16), line: const Color(0xFF84CC16), lineW: 1.2);
      b.bar(-16, 0, 68, 6, color: const Color(0xFF84CC16), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 36, 0, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 11. Kinetic Pod: Compact neon lime circular pod
  buildBatteryPreset(
    id: 'battery-set-abhishek-kinetic-pod',
    name: 'Kinetic Lime Pod',
    user: 'abhishek',
    background: const Color(0xFF061009),
    design: (b) {
      b.disc(0, 0, 54, fill: const Color(0x2584CC16), line: const Color(0xFF84CC16), lineW: 2.5);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Oswald');
    },
  ),

  // 12. Overdrive 360: Full glowing neon ring with orange tip
  buildBatteryPreset(
    id: 'battery-set-abhishek-overdrive-ring',
    name: 'Overdrive 360 Ring',
    user: 'abhishek',
    background: const Color(0xFF0D0A14),
    design: (b) {
      b.arc(0, 0, 52, 4.5, color: const Color(0xFFA855F7), track: const Color(0x30A855F7));
      b.disc(0, -26, 4, fill: const Color(0xFFFF5722));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900);
    },
  ),
];

// ══════════════════════════════════════════════════════════════════════════════
// ── ANNAPURNA (Botanical Zen, Sage Green, Terracotta, Organic Earth) ──────────
// ══════════════════════════════════════════════════════════════════════════════

final annapurnaWeatherSets = <ClockSetPreset>[
  // 1. Sage River Pebble: Asymmetric smooth river stone silhouette
  buildWeatherPreset(
    id: 'weather-set-annapurna-pebble',
    name: 'Sage Zen Pebble',
    user: 'annapurna',
    background: const Color(0xFF15201B),
    design: (b) {
      b.rect(0, 0, 114, 52, r: 24, fill: const Color(0x3084A98C), line: const Color(0x7084A98C), lineW: 1.8);
      b.icon(-34, 0, 0.75);
      b.text(ElementType.weatherTemp, 6, -5, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Outfit');
      b.text(ElementType.weatherDesc, 6, 11, 8.5, const Color(0xFFB5E48C), weight: FontWeight.w600);
      b.text(ElementType.weatherCity, 42, 0, 8, Colors.white70);
    },
  ),

  // 2. Terracotta Arch: Warm earthenware arched shrine window
  buildWeatherPreset(
    id: 'weather-set-annapurna-arch',
    name: 'Terracotta Arch',
    user: 'annapurna',
    background: const Color(0xFF1E1715),
    design: (b) {
      b.rect(0, 6, 82, 54, r: 16, fill: const Color(0x30E07A5F), line: const Color(0x80E07A5F), lineW: 1.6);
      b.disc(0, -18, 44, fill: const Color(0x30E07A5F), line: const Color(0x80E07A5F), lineW: 1.6);
      b.icon(0, -12, 0.75);
      b.text(ElementType.weatherTemp, 0, 12, 14, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 0, 26, 7.5, const Color(0xFFFFD166), weight: FontWeight.w600);
    },
  ),

  // 3. Botanical Tag: Herbarium parchment card with leaf-green border
  buildWeatherPreset(
    id: 'weather-set-annapurna-tag',
    name: 'Botanical Herbarium Tag',
    user: 'annapurna',
    background: const Color(0xFF1C221D),
    design: (b) {
      b.rect(0, 0, 124, 44, r: 10, fill: const Color(0x2052796F), line: const Color(0x6052796F), lineW: 1.2);
      b.icon(-40, 0, 0.72);
      b.text(ElementType.weatherTemp, -12, 0, 14, Colors.white, weight: FontWeight.w700);
      b.rect(12, 0, 1, 24, fill: const Color(0x4052796F));
      b.text(ElementType.weatherCity, 38, -5, 8.5, Colors.white, weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, 38, 9, 8, const Color(0xFFB5E48C), weight: FontWeight.w500);
    },
  ),

  // 4. Enso Zen Circle: Incomplete Japanese calligraphy ring
  buildWeatherPreset(
    id: 'weather-set-annapurna-enso',
    name: 'Enso Zen Circle',
    user: 'annapurna',
    background: const Color(0xFF181C19),
    design: (b) {
      b.arc(0, 0, 56, 4, color: const Color(0xFF84A98C), track: const Color(0x2084A98C), start: -45, sweep: 270);
      b.icon(0, -6, 0.75);
      b.text(ElementType.weatherTemp, 0, 13, 11, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 5. Clay Tile: Warm textured clay with ochre condition pill
  buildWeatherPreset(
    id: 'weather-set-annapurna-clay',
    name: 'Clay Earthen Tile',
    user: 'annapurna',
    background: const Color(0xFF1F1A16),
    design: (b) {
      b.rect(0, 0, 96, 56, r: 16, fill: const Color(0x35E07A5F), line: const Color(0x70E07A5F), lineW: 1.4);
      b.icon(-22, -10, 0.75);
      b.text(ElementType.weatherTemp, 18, -10, 14, Colors.white, weight: FontWeight.w800);
      b.rect(0, 8, 76, 1, fill: const Color(0x40E07A5F));
      b.text(ElementType.weatherDesc, 0, 18, 8.5, const Color(0xFFE9C46A), weight: FontWeight.w600);
    },
  ),

  // 6. Herbal Meadow Dual Dock: Sage and sandy beige pills
  buildWeatherPreset(
    id: 'weather-set-annapurna-meadow',
    name: 'Herbal Meadow Dock',
    user: 'annapurna',
    background: const Color(0xFF16201B),
    design: (b) {
      // Left pill (sage)
      b.rect(-34, 0, 62, 38, r: 19, fill: const Color(0x3584A98C), line: const Color(0x7084A98C), lineW: 1.2);
      b.icon(-46, 0, 0.6);
      b.text(ElementType.weatherTemp, -20, 0, 13, Colors.white, weight: FontWeight.w700);
      // Right pill (sandy terracotta)
      b.rect(34, 0, 62, 38, r: 19, fill: const Color(0x30E07A5F), line: const Color(0x70E07A5F), lineW: 1.2);
      b.text(ElementType.weatherCity, 34, -6, 8, Colors.white, weight: FontWeight.w600);
      b.text(ElementType.weatherHumidity, 34, 8, 8, const Color(0xFFFFD166));
    },
  ),

  // 7. Forest Moss Card: Deep moss green with warm amber sun
  buildWeatherPreset(
    id: 'weather-set-annapurna-forest',
    name: 'Forest Moss Pod',
    user: 'annapurna',
    background: const Color(0xFF131D17),
    design: (b) {
      b.rect(0, 0, 122, 46, r: 16, fill: const Color(0x282D6A4F), line: const Color(0x6052B788), lineW: 1.4);
      b.disc(-38, 0, 30, fill: const Color(0x40E9C46A));
      b.icon(-38, 0, 0.65);
      b.text(ElementType.weatherTemp, 4, -5, 15, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 4, 11, 8.5, const Color(0xFFD8F3DC), weight: FontWeight.w600);
      b.text(ElementType.weatherAqi, 44, 0, 8.5, const Color(0xFF74C69D), weight: FontWeight.w700);
    },
  ),

  // 8. Sandstone Strip: Clean horizontal sandstone strip
  buildWeatherPreset(
    id: 'weather-set-annapurna-sandstone',
    name: 'Sandstone Horizon',
    user: 'annapurna',
    background: const Color(0xFF1A1814),
    design: (b) {
      b.rect(0, 0, 134, 34, r: 6, fill: const Color(0x25F4A261), line: const Color(0x60F4A261), lineW: 1.0);
      b.icon(-48, 0, 0.6);
      b.text(ElementType.weatherTemp, -20, 0, 13, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 12, 0, 8.5, Colors.white70, weight: FontWeight.w500);
      b.text(ElementType.weatherDesc, 48, 0, 8, const Color(0xFFFFE3A8), weight: FontWeight.w600);
    },
  ),

  // 9. Bamboo Compartment: Dual card with bamboo divider
  buildWeatherPreset(
    id: 'weather-set-annapurna-bamboo',
    name: 'Bamboo Grid',
    user: 'annapurna',
    background: const Color(0xFF161E19),
    design: (b) {
      b.rect(0, 0, 124, 48, r: 10, fill: const Color(0x20354F52), line: const Color(0x5052796F), lineW: 1.2);
      b.rect(-6, 0, 2, 34, fill: const Color(0x6084A98C));
      b.icon(-36, -6, 0.7);
      b.text(ElementType.weatherTemp, -36, 12, 12, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 26, -10, 8.5, Colors.white, weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, 26, 4, 8, const Color(0xFFCAD2C5), weight: FontWeight.w500);
      b.text(ElementType.weatherHumidity, 26, 17, 8, const Color(0xFFE9C46A));
    },
  ),

  // 10. Ceramic Vessel: Rounded cup silhouette in tea gold
  buildWeatherPreset(
    id: 'weather-set-annapurna-ceramic',
    name: 'Ceramic Vessel',
    user: 'annapurna',
    background: const Color(0xFF1E1A14),
    design: (b) {
      b.rect(0, 6, 76, 52, r: 20, fill: const Color(0x30E9C46A), line: const Color(0x80E9C46A), lineW: 1.6);
      b.icon(0, -8, 0.75);
      b.text(ElementType.weatherTemp, 0, 14, 14, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 0, 26, 7.5, const Color(0xFFFFF3B0), weight: FontWeight.w600);
    },
  ),

  // 11. Olive Grove Capsule: Serene olive green capsule
  buildWeatherPreset(
    id: 'weather-set-annapurna-olive',
    name: 'Olive Grove Capsule',
    user: 'annapurna',
    background: const Color(0xFF151C17),
    design: (b) {
      b.rect(0, 0, 126, 38, r: 19, fill: const Color(0x2552796F), line: const Color(0x7084A98C), lineW: 1.4);
      b.icon(-40, 0, 0.65);
      b.text(ElementType.weatherTemp, -12, 0, 13, Colors.white, weight: FontWeight.w700);
      b.rect(12, 0, 1, 20, fill: const Color(0x4084A98C));
      b.text(ElementType.weatherDesc, 38, 0, 8.5, const Color(0xFFD8F3DC), weight: FontWeight.w600);
    },
  ),

  // 12. Autumn Ochre Card: Layered warm ochre and terracotta
  buildWeatherPreset(
    id: 'weather-set-annapurna-ochre',
    name: 'Autumn Ochre Card',
    user: 'annapurna',
    background: const Color(0xFF201614),
    design: (b) {
      b.rect(0, 0, 120, 48, r: 14, fill: const Color(0x28E07A5F), line: const Color(0x60E07A5F), lineW: 1.4);
      b.icon(-34, -4, 0.72);
      b.text(ElementType.weatherTemp, 14, -6, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Outfit');
      b.text(ElementType.weatherCity, 14, 11, 8.5, const Color(0xFFFFD166), weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, -34, 16, 7.5, const Color(0xFFFFCBB2));
    },
  ),
];

/// Two extra unique handcrafted battery sets for Annapurna (added to her existing 10 to make 12)
final annapurnaBatterySetsExtra = <ClockSetPreset>[
  // 11. Zen Stone Stack: Stacked river stone battery gauge
  buildBatteryPreset(
    id: 'battery-set-annapurna-zen-stone',
    name: 'Zen Stone Gauge',
    user: 'annapurna',
    background: const Color(0xFF15201B),
    design: (b) {
      b.disc(0, 6, 54, fill: const Color(0x2584A98C), line: const Color(0x6084A98C), lineW: 1.5);
      b.arc(0, 6, 46, 4, color: const Color(0xFF84A98C), track: const Color(0x2084A98C));
      b.disc(0, -22, 28, fill: const Color(0x35E07A5F));
      b.text(ElementType.batteryText, 0, 6, 12, Colors.white, weight: FontWeight.w800, font: 'gf:Outfit');
    },
  ),

  // 12. Terracotta Pot: Clay vessel with leaf outline
  buildBatteryPreset(
    id: 'battery-set-annapurna-clay-vessel',
    name: 'Clay Energy Vessel',
    user: 'annapurna',
    background: const Color(0xFF1F1815),
    design: (b) {
      b.rect(0, 0, 112, 40, r: 20, fill: const Color(0x25E07A5F), line: const Color(0x70E07A5F), lineW: 1.6);
      b.arc(-30, 0, 26, 3.5, color: const Color(0xFFE9C46A), track: const Color(0x20E9C46A));
      b.label('ENERGY', 18, -6, 7.5, const Color(0xFFFFD166), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 18, 7, 13, Colors.white, weight: FontWeight.w800);
    },
  ),
];
