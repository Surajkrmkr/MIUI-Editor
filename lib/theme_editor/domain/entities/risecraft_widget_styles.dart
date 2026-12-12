import 'package:flutter/material.dart';

import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';
import 'info_set_builder.dart';
import 'widget_style.dart';

// ── RiseCraft: Clock Sets (20 unique designs) ─────────────────────────────────

const risecraftClockSets = <ClockSetPreset>[
  ClockSetPreset(
    id: 'clock-set-risecraft-vogue-editorial',
    name: 'Vogue editorial',
    user: 'risecraft',
    background: Color(0xFF181514),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -230,
        text: 'PARIS  ·  OCTOBER 24  ·  AUTUMN',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Plus Jakarta Sans',
        color: Color(0xFFE7D8C9),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -140,
        scale: 3.7,
        font: 'gf:Playfair Display',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -140,
        scale: 3.7,
        font: 'gf:Playfair Display',
        color: Color(0xFFE2C9B8),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -45,
        text: 'N ° 2 4  S T U D I O  E D I T I O N',
        fontSize: 8.5,
        fontWeight: FontWeight.w600,
        color: Color(0x99FFFFFF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-nordic-frost',
    name: 'Nordic frost',
    user: 'risecraft',
    background: Color(0xFF0F1A24),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'SATURDAY, 24 OCTOBER',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        font: 'gf:Outfit',
        color: Color(0xFFBAE6FD),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Prata',
        color: Color(0xFFF0F9FF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Prata',
        color: Color(0xFF7DD3FC),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -38,
        text: 'STOCKHOLM ARCHIPELAGO',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0x88BAE6FD),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-champagne-aura',
    name: 'Champagne aura',
    user: 'risecraft',
    background: Color(0xFF1A1510),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.9,
        font: 'gf:DM Serif Display',
        color: Color(0xFFFDE68A),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.9,
        font: 'gf:DM Serif Display',
        color: Color(0xFFFEF3C7),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: 'SATURDAY  ·  OCTOBER 24',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Plus Jakarta Sans',
        color: Color(0xFFF59E0B),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-rose-quartz',
    name: 'Rose quartz',
    user: 'risecraft',
    background: Color(0xFF1F1218),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'BLUSH ATELIER',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Outfit',
        color: Color(0xFFFDA4AF),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Playfair Display',
        color: Color(0xFFFFF1F2),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Playfair Display',
        color: Color(0xFFFB7185),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'OCTOBER 24  ·  SATURDAY',
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFFFECDD3),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-matcha-botanical',
    name: 'Matcha botanical',
    user: 'risecraft',
    background: Color(0xFF121B14),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -220,
        text: 'ORGANIC BOTANICAL',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        font: 'gf:Plus Jakarta Sans',
        color: Color(0xFFA3E635),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -135,
        scale: 3.5,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFFF0FDF4),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -135,
        scale: 3.5,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFF86EFAC),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -45,
        text: '24 OCTOBER  //  SATURDAY',
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: Color(0xBBBEF264),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-celestial-gold',
    name: 'Celestial gold',
    user: 'risecraft',
    background: Color(0xFF0C0F1D),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.8,
        font: 'gf:Cinzel',
        color: Color(0xFFFBBF24),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.8,
        font: 'gf:Cinzel',
        color: Color(0xFFE2E8F0),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: '✦  OCTOBER 24  ·  LUNAR PHASE  ✦',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0xFFFDE68A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-terracotta-warm',
    name: 'Terracotta warm',
    user: 'risecraft',
    background: Color(0xFF23140F),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'TUSCAN SUN  ·  EST. 2026',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        font: 'gf:Plus Jakarta Sans',
        color: Color(0xFFFB923C),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -130,
        scale: 3.6,
        font: 'gf:DM Serif Display',
        color: Color(0xFFFFF7ED),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -130,
        scale: 3.6,
        font: 'gf:DM Serif Display',
        color: Color(0xFFF97316),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'SATURDAY, OCTOBER 24',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFEDD5),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-parisian-chic',
    name: 'Parisian chic',
    user: 'risecraft',
    background: Color(0xFF141316),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -225,
        text: 'R U E  D E  P A R I S',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFD8B4E2),
      ),
      LockElement(
        type: ElementType.hourClock,
        dy: -145,
        scale: 3.4,
        font: 'gf:Playfair Display',
        color: Color(0xFFFAF5FF),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -55,
        scale: 3.4,
        font: 'gf:Playfair Display',
        color: Color(0xFFC084FC),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: 35,
        text: 'Samedi  ·  24 Octobre',
        fontSize: 12,
        font: 'gf:Playfair Display',
        fontWeight: FontWeight.w500,
        color: Color(0xFFE9D5FF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-serene-lavender',
    name: 'Serene lavender',
    user: 'risecraft',
    background: Color(0xFF161224),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0xFFF5F3FF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0xFFA78BFA),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -40,
        text: 'LAVENDER DREAMS  ·  SATURDAY',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFDDD6FE),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-golden-hour',
    name: 'Golden hour',
    user: 'risecraft',
    background: Color(0xFF1D140C),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'GOLDEN HOUR DUSK',
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        color: Color(0xFFFBBF24),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -130,
        scale: 3.8,
        font: 'gf:Prata',
        color: Color(0xFFFEF3C7),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -130,
        scale: 3.8,
        font: 'gf:Prata',
        color: Color(0xFFF59E0B),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -38,
        text: 'OCTOBER 24  ·  2026',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFFDE68A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-atelier-linen',
    name: 'Atelier linen',
    user: 'risecraft',
    background: Color(0xFF1A1816),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.7,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFFFBF8F5),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.7,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFFD6C7B8),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: 'RAW LINEN  ·  STUDIO ATELIER',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFA89887),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-velvet-dusk',
    name: 'Velvet dusk',
    user: 'risecraft',
    background: Color(0xFF1D0E1C),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'TWILIGHT SERENADE',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFF472B6),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Playfair Display',
        color: Color(0xFFFDF2F8),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Playfair Display',
        color: Color(0xFFEC4899),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'SATURDAY, 24 OCTOBER',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFFCE7F3),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-opal-shimmer',
    name: 'Opal shimmer',
    user: 'risecraft',
    background: Color(0xFF101923),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -135,
        scale: 3.5,
        font: 'gf:Outfit',
        color: Color(0xFFF0FDF4),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -135,
        scale: 3.5,
        font: 'gf:Outfit',
        color: Color(0xFF67E8F9),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -45,
        text: 'OPAL REFLECTION  ·  OCT 24',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFA5F3FC),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-mocha-latte',
    name: 'Mocha latte',
    user: 'risecraft',
    background: Color(0xFF1A1310),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.8,
        font: 'gf:DM Serif Display',
        color: Color(0xFFD5BDAF),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.8,
        font: 'gf:DM Serif Display',
        color: Color(0xFFF5EBE0),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: 'ESPRESSO CRAFT  ·  SATURDAY',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFB79A84),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-starlight-serif',
    name: 'Starlight serif',
    user: 'risecraft',
    background: Color(0xFF0D111E),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'NIGHT SKY CHRONICLE',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0xFF93C5FD),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Prata',
        color: Color(0xFFEFF6FF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.6,
        font: 'gf:Prata',
        color: Color(0xFF60A5FA),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'OCTOBER 24, 2026',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFBFDBFE),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-flora-bloom',
    name: 'Flora bloom',
    user: 'risecraft',
    background: Color(0xFF1B141B),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.9,
        font: 'gf:Playfair Display',
        color: Color(0xFFF472B6),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.9,
        font: 'gf:Playfair Display',
        color: Color(0xFFFBCFE8),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: 'SPRING BLOOM  ·  24 OCT',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Color(0xFFF9A8D4),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-coastal-breeze',
    name: 'Coastal breeze',
    user: 'risecraft',
    background: Color(0xFF0F1E24),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'PACIFIC HORIZON',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0xFF5EEAD4),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0xFFF0FDFA),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -130,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0xFF2DD4BF),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'OCTOBER 24  ·  SATURDAY',
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFF99F6E4),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-symphony-classic',
    name: 'Symphony classic',
    user: 'risecraft',
    background: Color(0xFF161517),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -220,
        text: 'PHILHARMONIC EDITION',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0xFFD4AF37),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -135,
        scale: 3.7,
        font: 'gf:Cinzel',
        color: Color(0xFFFFFBEB),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -135,
        scale: 3.7,
        font: 'gf:Cinzel',
        color: Color(0xFFFBBF24),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -42,
        text: 'SATURDAY, 24 OCTOBER 2026',
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFFFDE68A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-silk-ribbon',
    name: 'Silk ribbon',
    user: 'risecraft',
    background: Color(0xFF1E131A),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.8,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFFF43F5E),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.8,
        font: 'gf:Cormorant Garamond',
        color: Color(0xFFFECDD3),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 38,
        text: 'HAUTE COUTURE  ·  SATURDAY',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFFFB7185),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-risecraft-zen-minimal',
    name: 'Zen minimal',
    user: 'risecraft',
    background: Color(0xFF151618),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'KYOTO  ·  BALANCE',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFF94A3B8),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.5,
        font: 'gf:Outfit',
        color: Color(0xFFF8FAFC),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.5,
        font: 'gf:Outfit',
        color: Color(0xFF64748B),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'OCTOBER 24',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFCBD5E1),
      ),
    ],
  ),
];

// ── RiseCraft: Weather Sets (20 unique designs) ───────────────────────────────

final risecraftWeatherSets = <ClockSetPreset>[
  // 1. Vogue Editorial Pill
  buildWeatherPreset(
    id: 'weather-set-risecraft-1',
    name: 'Vogue editorial pill',
    user: 'risecraft',
    background: const Color(0xFF181514),
    design: (b) {
      b.rect(0, 0, 136, 46, r: 23, fill: const Color(0x20FBBF24), line: const Color(0x60FBBF24), lineW: 1.5);
      b.icon(-44, 0, 0.75);
      b.text(ElementType.weatherTemp, -12, -4, 16, Colors.white, weight: FontWeight.w700, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, -12, 11, 8.5, const Color(0xFFFDE68A), weight: FontWeight.w600, font: 'gf:Plus Jakarta Sans');
      b.rect(14, 0, 1, 24, fill: const Color(0x40FBBF24));
      b.text(ElementType.weatherCity, 42, -5, 8.5, Colors.white70, weight: FontWeight.w600);
      b.text(ElementType.weatherTemperatureRange, 42, 8, 7.5, const Color(0xFFFDE68A));
    },
  ),

  // 2. Nordic Frost Capsule
  buildWeatherPreset(
    id: 'weather-set-risecraft-2',
    name: 'Nordic frost capsule',
    user: 'risecraft',
    background: const Color(0xFF0F1A24),
    design: (b) {
      b.rect(0, 0, 126, 44, r: 12, fill: const Color(0x257DD3FC), line: const Color(0x807DD3FC), lineW: 1.4);
      b.icon(-38, 0, 0.72);
      b.text(ElementType.weatherTemp, 0, -5, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, 0, 10, 8.5, const Color(0xFFBAE6FD), weight: FontWeight.w600);
      b.text(ElementType.weatherHumidity, 42, 0, 9, Colors.white);
    },
  ),

  // 3. Champagne Aura Disc
  buildWeatherPreset(
    id: 'weather-set-risecraft-3',
    name: 'Champagne aura disc',
    user: 'risecraft',
    background: const Color(0xFF1C1710),
    design: (b) {
      b.disc(0, 0, 58, fill: const Color(0x25F59E0B), line: const Color(0x80FBBF24), lineW: 1.8);
      b.icon(0, -9, 0.78);
      b.text(ElementType.weatherTemp, 0, 12, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 4. Rose Quartz Bento
  buildWeatherPreset(
    id: 'weather-set-risecraft-4',
    name: 'Rose quartz bento',
    user: 'risecraft',
    background: const Color(0xFF22141A),
    design: (b) {
      b.rect(0, 0, 114, 54, r: 16, fill: const Color(0x25FB7185), line: const Color(0x70FDA4AF), lineW: 1.5);
      b.icon(-28, -8, 0.75);
      b.text(ElementType.weatherTemp, 18, -8, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.rect(0, 12, 92, 1, fill: const Color(0x35FDA4AF));
      b.text(ElementType.weatherCity, -22, 19, 8, Colors.white70);
      b.text(ElementType.weatherDesc, 22, 19, 8, const Color(0xFFFECDD3), weight: FontWeight.w600);
    },
  ),

  // 5. Matcha Botanical Card
  buildWeatherPreset(
    id: 'weather-set-risecraft-5',
    name: 'Matcha botanical card',
    user: 'risecraft',
    background: const Color(0xFF121B14),
    design: (b) {
      b.rect(0, 0, 128, 42, r: 8, fill: const Color(0x20A3E635), line: const Color(0x60A3E635), lineW: 1.2);
      b.icon(-42, 0, 0.7);
      b.text(ElementType.weatherTemp, -14, 0, 14, Colors.white, weight: FontWeight.w700);
      b.rect(12, 0, 1, 22, fill: const Color(0x40A3E635));
      b.text(ElementType.weatherDesc, 40, -5, 8.5, const Color(0xFFD9F99D), weight: FontWeight.w600);
      b.text(ElementType.weatherAqi, 40, 8, 8, Colors.white70);
    },
  ),

  // 6. Celestial Gold Arch
  buildWeatherPreset(
    id: 'weather-set-risecraft-6',
    name: 'Celestial gold arch',
    user: 'risecraft',
    background: const Color(0xFF1E1711),
    design: (b) {
      b.rect(0, 6, 84, 52, r: 16, fill: const Color(0x25FBBF24), line: const Color(0x80FDE68A), lineW: 1.6);
      b.disc(0, -16, 46, fill: const Color(0x25FBBF24), line: const Color(0x80FDE68A), lineW: 1.6);
      b.icon(0, -8, 0.75);
      b.text(ElementType.weatherTemp, 0, 13, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, 0, 25, 7.5, const Color(0xFFFDE68A), weight: FontWeight.w600);
    },
  ),

  // 7. Terracotta Linen Card
  buildWeatherPreset(
    id: 'weather-set-risecraft-7',
    name: 'Terracotta linen card',
    user: 'risecraft',
    background: const Color(0xFF221815),
    design: (b) {
      b.rect(0, 0, 126, 48, r: 14, fill: const Color(0x28FB923C), line: const Color(0x60FDBA74), lineW: 1.4);
      b.icon(-36, -4, 0.72);
      b.text(ElementType.weatherTemp, 14, -6, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.text(ElementType.weatherCity, 14, 11, 8.5, const Color(0xFFFFD166), weight: FontWeight.w600);
      b.text(ElementType.weatherDesc, -36, 16, 7.5, const Color(0xFFFFCBB2));
    },
  ),

  // 8. Parisian Chic Washi
  buildWeatherPreset(
    id: 'weather-set-risecraft-8',
    name: 'Parisian chic washi',
    user: 'risecraft',
    background: const Color(0xFF1F1218),
    design: (b) {
      b.rect(0, 0, 134, 38, r: 19, fill: const Color(0x25C084FC), line: const Color(0x70E9D5FF), lineW: 1.2);
      b.icon(-46, 0, 0.65);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherDesc, 18, 0, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w600);
      b.text(ElementType.weatherCity, 50, 0, 8, Colors.white70);
    },
  ),

  // 9. Serene Lavender Dots
  buildWeatherPreset(
    id: 'weather-set-risecraft-9',
    name: 'Serene lavender dots',
    user: 'risecraft',
    background: const Color(0xFF161324),
    design: (b) {
      b.rect(0, 0, 118, 52, r: 18, fill: const Color(0x25A855F7), line: const Color(0x60C084FC), lineW: 1.5);
      b.disc(-44, -14, 4, fill: const Color(0xFFF472B6));
      b.disc(44, 14, 5, fill: const Color(0xFF7DD3FC));
      b.icon(-24, 0, 0.75);
      b.text(ElementType.weatherTemp, 14, -6, 16, Colors.white, weight: FontWeight.w700, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, 14, 11, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w600);
    },
  ),

  // 10. Golden Hour Capsule
  buildWeatherPreset(
    id: 'weather-set-risecraft-10',
    name: 'Golden hour capsule',
    user: 'risecraft',
    background: const Color(0xFF1E160C),
    design: (b) {
      b.rect(0, 0, 130, 42, r: 21, fill: const Color(0x28F59E0B), line: const Color(0xFFFBBF24), lineW: 1.6);
      b.icon(-40, 0, 0.72);
      b.text(ElementType.weatherTemp, -8, 0, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.rect(16, 0, 1.2, 20, fill: const Color(0x40FBBF24));
      b.text(ElementType.weatherDesc, 44, 0, 8.5, const Color(0xFFFDE68A), weight: FontWeight.w600);
    },
  ),

  // 11. Atelier Linen Tile
  buildWeatherPreset(
    id: 'weather-set-risecraft-11',
    name: 'Atelier linen tile',
    user: 'risecraft',
    background: const Color(0xFF1B1917),
    design: (b) {
      b.rect(0, 0, 100, 56, r: 12, fill: const Color(0x20E2E8F0), line: const Color(0x50E2E8F0), lineW: 1.2);
      b.icon(-24, -10, 0.72);
      b.text(ElementType.weatherTemp, 18, -10, 15, Colors.white, weight: FontWeight.w700);
      b.rect(0, 6, 80, 1, fill: const Color(0x25FFFFFF));
      b.text(ElementType.weatherCity, 0, 17, 8, const Color(0xFFCBD5E1), weight: FontWeight.w600);
    },
  ),

  // 12. Velvet Dusk Forecast
  buildWeatherPreset(
    id: 'weather-set-risecraft-12',
    name: 'Velvet dusk forecast',
    user: 'risecraft',
    background: const Color(0xFF1B1322),
    design: (b) {
      b.rect(0, 0, 126, 48, r: 14, fill: const Color(0x30A855F7), line: const Color(0x70C084FC), lineW: 1.4);
      b.disc(38, 0, 32, fill: const Color(0xFFFB7185));
      b.icon(-38, 0, 0.75);
      b.text(ElementType.weatherTemp, 0, -5, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, 0, 11, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w600);
    },
  ),

  // 13. Opal Shimmer Barometer
  buildWeatherPreset(
    id: 'weather-set-risecraft-13',
    name: 'Opal shimmer barometer',
    user: 'risecraft',
    background: const Color(0xFF0F1B22),
    design: (b) {
      b.rect(0, 0, 130, 44, r: 8, fill: const Color(0x2067E8F9), line: const Color(0x7067E8F9), lineW: 1.2);
      b.bar(-46, 0, 5, 28, color: const Color(0xFF67E8F9), track: const Color(0x25FFFFFF));
      b.icon(-24, 0, 0.7);
      b.text(ElementType.weatherTemp, 8, -5, 15, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherDesc, 8, 10, 8, const Color(0xFFA5F3FC), weight: FontWeight.w600);
      b.text(ElementType.weatherHumidity, 44, 0, 8.5, Colors.white70);
    },
  ),

  // 14. Mocha Latte Station
  buildWeatherPreset(
    id: 'weather-set-risecraft-14',
    name: 'Mocha latte station',
    user: 'risecraft',
    background: const Color(0xFF1C1613),
    design: (b) {
      b.rect(0, 0, 122, 48, r: 14, fill: const Color(0x25D97706), line: const Color(0x60F59E0B), lineW: 1.4);
      b.icon(-36, 0, 0.75);
      b.text(ElementType.weatherTemp, 10, -5, 15, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.text(ElementType.weatherCity, 10, 11, 8.5, const Color(0xFFFDE68A), weight: FontWeight.w600);
      b.text(ElementType.weatherAqi, 44, 0, 8, Colors.white70);
    },
  ),

  // 15. Starlight Serif Card
  buildWeatherPreset(
    id: 'weather-set-risecraft-15',
    name: 'Starlight serif card',
    user: 'risecraft',
    background: const Color(0xFF151824),
    design: (b) {
      b.rect(0, 0, 114, 52, r: 12, fill: const Color(0x20818CF8), line: const Color(0x70A5B4FC), lineW: 1.4);
      b.icon(-28, -6, 0.75);
      b.text(ElementType.weatherTemp, 18, -6, 16, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.rect(0, 12, 92, 1, fill: const Color(0x30A5B4FC));
      b.text(ElementType.weatherDesc, 0, 20, 8, const Color(0xFFC7D2FE), weight: FontWeight.w600);
    },
  ),

  // 16. Flora Bloom Capsule
  buildWeatherPreset(
    id: 'weather-set-risecraft-16',
    name: 'Flora bloom capsule',
    user: 'risecraft',
    background: const Color(0xFF162017),
    design: (b) {
      b.rect(0, 0, 132, 38, r: 19, fill: const Color(0x254ADE80), line: const Color(0x7086EFAC), lineW: 1.2);
      b.icon(-44, 0, 0.65);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w700);
      b.rect(10, 0, 1, 18, fill: const Color(0x4086EFAC));
      b.text(ElementType.weatherDesc, 36, 0, 8.5, const Color(0xFFBBF7D0), weight: FontWeight.w600);
    },
  ),

  // 17. Coastal Breeze Tile
  buildWeatherPreset(
    id: 'weather-set-risecraft-17',
    name: 'Coastal breeze tile',
    user: 'risecraft',
    background: const Color(0xFF0F1E24),
    design: (b) {
      b.rect(0, 0, 94, 60, r: 16, fill: const Color(0x2538BDF8), line: const Color(0x807DD3FC), lineW: 1.5);
      b.icon(-22, -10, 0.72);
      b.text(ElementType.weatherTemp, 20, -10, 15, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
      b.rect(0, 8, 76, 1, fill: const Color(0x307DD3FC));
      b.text(ElementType.weatherDesc, 0, 19, 8, const Color(0xFFBAE6FD), weight: FontWeight.w600);
    },
  ),

  // 18. Symphony Classic Pod
  buildWeatherPreset(
    id: 'weather-set-risecraft-18',
    name: 'Symphony classic pod',
    user: 'risecraft',
    background: const Color(0xFF1C1822),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x25C084FC), line: const Color(0x80E9D5FF), lineW: 1.6);
      b.icon(0, -8, 0.75);
      b.text(ElementType.weatherTemp, 0, 12, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 19. Silk Ribbon Pill
  buildWeatherPreset(
    id: 'weather-set-risecraft-19',
    name: 'Silk ribbon pill',
    user: 'risecraft',
    background: const Color(0xFF221518),
    design: (b) {
      b.rect(0, 0, 134, 36, r: 18, fill: const Color(0x25F43F5E), line: const Color(0x70FDA4AF), lineW: 1.2);
      b.icon(-46, 0, 0.65);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherDesc, 20, 0, 8.5, const Color(0xFFFECDD3), weight: FontWeight.w600);
      b.text(ElementType.weatherCity, 50, 0, 8, Colors.white70);
    },
  ),

  // 20. Zen Minimal Weather
  buildWeatherPreset(
    id: 'weather-set-risecraft-20',
    name: 'Zen minimal weather',
    user: 'risecraft',
    background: const Color(0xFF16181B),
    design: (b) {
      b.rect(0, 0, 116, 46, r: 8, fill: const Color(0x18FFFFFF), line: const Color(0x40FFFFFF), lineW: 1.0);
      b.icon(-34, 0, 0.7);
      b.text(ElementType.weatherTemp, 8, -5, 15, Colors.white, weight: FontWeight.w700, font: 'gf:Playfair Display');
      b.text(ElementType.weatherDesc, 8, 10, 8, const Color(0xFF94A3B8), weight: FontWeight.w500);
      b.text(ElementType.weatherCity, 42, 0, 8, Colors.white70);
    },
  ),
];

// ── RiseCraft: Battery Sets (20 unique designs) ───────────────────────────────

final risecraftBatterySets = <ClockSetPreset>[
  // 1. Vogue Ribbon Battery
  buildBatteryPreset(
    id: 'battery-set-risecraft-1',
    name: 'Vogue ribbon battery',
    user: 'risecraft',
    background: const Color(0xFF181514),
    design: (b) {
      b.rect(0, 0, 126, 40, r: 20, fill: const Color(0x20FBBF24), line: const Color(0x70FBBF24), lineW: 1.6);
      b.arc(-34, 0, 26, 4, color: const Color(0xFFFBBF24), track: const Color(0x25FBBF24));
      b.label('ENERGY', 14, -6, 7.5, const Color(0xFFFDE68A), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 14, 7, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 2. Nordic Frost Ring
  buildBatteryPreset(
    id: 'battery-set-risecraft-2',
    name: 'Nordic frost ring',
    user: 'risecraft',
    background: const Color(0xFF0F1A24),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x207DD3FC), line: const Color(0x807DD3FC), lineW: 2.0);
      b.arc(0, 0, 44, 4, color: const Color(0xFF7DD3FC), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 3. Champagne Aura Cell
  buildBatteryPreset(
    id: 'battery-set-risecraft-3',
    name: 'Champagne aura cell',
    user: 'risecraft',
    background: const Color(0xFF1C1710),
    design: (b) {
      b.arc(0, 0, 54, 5, color: const Color(0xFFFBBF24), track: const Color(0x25FBBF24), start: -45, sweep: 270);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 4. Rose Quartz Pill
  buildBatteryPreset(
    id: 'battery-set-risecraft-4',
    name: 'Rose quartz pill',
    user: 'risecraft',
    background: const Color(0xFF22141A),
    design: (b) {
      b.rect(0, 0, 118, 38, r: 19, fill: const Color(0x25FB7185), line: const Color(0x70FDA4AF), lineW: 1.4);
      b.bar(0, 7, 92, 5, color: const Color(0xFFFB7185), track: const Color(0x20FFFFFF));
      b.label('POWER', -22, -6, 7.5, const Color(0xFFFECDD3), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 26, -6, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 5. Matcha Botanical Gauge
  buildBatteryPreset(
    id: 'battery-set-risecraft-5',
    name: 'Matcha botanical gauge',
    user: 'risecraft',
    background: const Color(0xFF121B14),
    design: (b) {
      b.arc(0, 10, 68, 6, color: const Color(0xFFA3E635), track: const Color(0x25A3E635), start: 180, sweep: 180);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 6. Celestial Gold Arc
  buildBatteryPreset(
    id: 'battery-set-risecraft-6',
    name: 'Celestial gold arc',
    user: 'risecraft',
    background: const Color(0xFF1E1711),
    design: (b) {
      b.arc(0, 0, 56, 4.5, color: const Color(0xFFFBBF24), track: const Color(0x20FBBF24));
      b.arc(0, 0, 42, 3.5, color: const Color(0xFFFDE68A), track: const Color(0x20FDE68A));
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 7. Terracotta Warm Pod
  buildBatteryPreset(
    id: 'battery-set-risecraft-7',
    name: 'Terracotta warm pod',
    user: 'risecraft',
    background: const Color(0xFF221815),
    design: (b) {
      b.disc(0, 0, 54, fill: const Color(0x25FB923C), line: const Color(0x70FDBA74), lineW: 1.6);
      b.arc(0, 0, 44, 3.5, color: const Color(0xFFFB923C), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 8. Parisian Chic Battery
  buildBatteryPreset(
    id: 'battery-set-risecraft-8',
    name: 'Parisian chic battery',
    user: 'risecraft',
    background: const Color(0xFF1F1218),
    design: (b) {
      b.rect(0, 0, 114, 40, r: 8, fill: const Color(0x20C084FC), line: const Color(0x60C084FC), lineW: 1.4);
      b.bar(-16, 0, 64, 5, color: const Color(0xFFC084FC), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 36, 0, 12, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 9. Serene Lavender Ring
  buildBatteryPreset(
    id: 'battery-set-risecraft-9',
    name: 'Serene lavender ring',
    user: 'risecraft',
    background: const Color(0xFF161324),
    design: (b) {
      b.disc(0, 0, 56, line: const Color(0x40A855F7), lineW: 1.5);
      b.arc(0, 0, 56, 4, color: const Color(0xFFA855F7), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 10. Golden Hour Cell
  buildBatteryPreset(
    id: 'battery-set-risecraft-10',
    name: 'Golden hour cell',
    user: 'risecraft',
    background: const Color(0xFF1E160C),
    design: (b) {
      b.rect(0, 0, 120, 36, r: 18, fill: const Color(0x25F59E0B), line: const Color(0x70FBBF24), lineW: 1.4);
      b.arc(-32, 0, 24, 3, color: const Color(0xFFFBBF24), track: const Color(0x20FFFFFF));
      b.label('BATT', 14, -5, 7.5, const Color(0xFFFDE68A), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 14, 7, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 11. Atelier Linen Capsule
  buildBatteryPreset(
    id: 'battery-set-risecraft-11',
    name: 'Atelier linen capsule',
    user: 'risecraft',
    background: const Color(0xFF1B1917),
    design: (b) {
      b.rect(0, 0, 108, 38, r: 19, fill: const Color(0x20E2E8F0), line: const Color(0x50E2E8F0), lineW: 1.2);
      b.bar(0, 7, 84, 5, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 0, -5, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 12. Velvet Dusk Turbine
  buildBatteryPreset(
    id: 'battery-set-risecraft-12',
    name: 'Velvet dusk turbine',
    user: 'risecraft',
    background: const Color(0xFF1B1322),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x20A855F7), line: const Color(0x60C084FC), lineW: 1.8);
      b.arc(0, 0, 46, 3.5, color: const Color(0xFFC084FC), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 13. Opal Shimmer Arc
  buildBatteryPreset(
    id: 'battery-set-risecraft-13',
    name: 'Opal shimmer arc',
    user: 'risecraft',
    background: const Color(0xFF0F1B22),
    design: (b) {
      b.arc(0, 0, 52, 4.5, color: const Color(0xFF67E8F9), track: const Color(0x2567E8F9));
      b.disc(24, -10, 4, fill: const Color(0xFFA5F3FC));
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w700);
    },
  ),

  // 14. Mocha Latte Meter
  buildBatteryPreset(
    id: 'battery-set-risecraft-14',
    name: 'Mocha latte meter',
    user: 'risecraft',
    background: const Color(0xFF1C1613),
    design: (b) {
      b.rect(0, 0, 114, 40, r: 10, fill: const Color(0x25D97706), line: const Color(0x60F59E0B), lineW: 1.4);
      b.arc(-30, 0, 24, 3.5, color: const Color(0xFFF59E0B), track: const Color(0x20FFFFFF));
      b.label('ENERGY', 16, -6, 7.5, const Color(0xFFFDE68A), weight: FontWeight.w700);
      b.text(ElementType.batteryText, 16, 7, 13, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 15. Starlight Serif Battery
  buildBatteryPreset(
    id: 'battery-set-risecraft-15',
    name: 'Starlight serif battery',
    user: 'risecraft',
    background: const Color(0xFF151824),
    design: (b) {
      b.disc(0, 0, 54, line: const Color(0x50818CF8), lineW: 1.4);
      b.disc(0, -27, 4, fill: const Color(0xFFA5B4FC));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 16. Flora Bloom Badge
  buildBatteryPreset(
    id: 'battery-set-risecraft-16',
    name: 'Flora bloom badge',
    user: 'risecraft',
    background: const Color(0xFF162017),
    design: (b) {
      b.rect(0, 0, 94, 52, r: 16, fill: const Color(0x254ADE80), line: const Color(0x6086EFAC), lineW: 1.4);
      b.rect(-22, 0, 22, 12, r: 3, line: Colors.white70, lineW: 1.2);
      b.rect(-10, 0, 2, 5, fill: Colors.white70);
      b.text(ElementType.batteryText, 18, 0, 14, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 17. Coastal Breeze Ring
  buildBatteryPreset(
    id: 'battery-set-risecraft-17',
    name: 'Coastal breeze ring',
    user: 'risecraft',
    background: const Color(0xFF0F1E24),
    design: (b) {
      b.arc(0, 0, 52, 4.5, color: const Color(0xFF38BDF8), track: const Color(0x2538BDF8));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 18. Symphony Classic Cell
  buildBatteryPreset(
    id: 'battery-set-risecraft-18',
    name: 'Symphony classic cell',
    user: 'risecraft',
    background: const Color(0xFF1C1822),
    design: (b) {
      b.rect(0, 0, 122, 34, r: 17, fill: const Color(0x20C084FC), line: const Color(0x60E9D5FF), lineW: 1.2);
      b.bar(-14, 0, 68, 5, color: const Color(0xFFC084FC), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 38, 0, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 19. Silk Ribbon Gauge
  buildBatteryPreset(
    id: 'battery-set-risecraft-19',
    name: 'Silk ribbon gauge',
    user: 'risecraft',
    background: const Color(0xFF221518),
    design: (b) {
      b.arc(0, 10, 68, 6, color: const Color(0xFFF43F5E), track: const Color(0x25F43F5E), start: 180, sweep: 180);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Playfair Display');
    },
  ),

  // 20. Zen Minimal Battery
  buildBatteryPreset(
    id: 'battery-set-risecraft-20',
    name: 'Zen minimal battery',
    user: 'risecraft',
    background: const Color(0xFF16181B),
    design: (b) {
      b.rect(0, 0, 114, 38, r: 8, fill: const Color(0x18FFFFFF), line: const Color(0x35FFFFFF), lineW: 1.0);
      b.bar(0, 7, 92, 4, color: const Color(0xFFE2E8F0), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 0, -5, 12, Colors.white, weight: FontWeight.w700);
    },
  ),
];

// ── RiseCraft: Calendar Grid Styles (20 unique designs) ───────────────────────

final risecraftCalendarStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-cal-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Grid',
        2 => 'Nordic Frost Capsule',
        3 => 'Champagne Aura Pill',
        4 => 'Rose Quartz Bento',
        5 => 'Matcha Botanical Strip',
        6 => 'Celestial Gold Monolith',
        7 => 'Terracotta Linen Card',
        8 => 'Parisian Chic Washi',
        9 => 'Serene Lavender Dots',
        10 => 'Golden Hour Split-Flap',
        11 => 'Atelier Notebook Spiral',
        12 => 'Velvet Dusk Badges',
        13 => 'Opal Shimmer Window',
        14 => 'Mocha Latte Ledger',
        15 => 'Starlight Serif Tear',
        16 => 'Flora Bloom Aura',
        17 => 'Coastal Breeze Rings',
        18 => 'Symphony Classic Stamp',
        19 => 'Silk Ribbon Chalk',
        _ => 'Zen Minimal Calendar',
      },
      element: LockElement(
        type: ElementType.calendarGrid,
        width: 1000,
        height: 270,
        calendarRows: (i % 3) + 1,
        calendarShowMonth: true,
        calendarShowWeekdays: true,
        calendarStyle: CalendarStyle.values[(i + 5) % CalendarStyle.values.length],
        fontSize: 8.5,
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        borderColor: Colors.white24,
        unlockAccent: const Color(0x33FB7185),
      ),
    ),
];

final risecraftCalendarStyleSet = WidgetStyleSet(
  id: 'builtin-calendar-risecraft',
  name: 'Calendar',
  user: 'risecraft',
  styles: risecraftCalendarStyles,
);

// ── RiseCraft: Tap to Unlock Styles (20 unique designs) ───────────────────────

final risecraftTapUnlockStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-tap-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Lock',
        2 => 'Nordic Frost Orb',
        3 => 'Champagne Aura Ring',
        4 => 'Rose Quartz Gradient',
        5 => 'Matcha Botanical Leaf',
        6 => 'Celestial Gold Star',
        7 => 'Terracotta Warm Tile',
        8 => 'Parisian Chic Keycap',
        9 => 'Serene Lavender Notch',
        10 => 'Golden Hour Carved',
        11 => 'Atelier Linen Inset',
        12 => 'Velvet Dusk Hex',
        13 => 'Opal Shimmer Flow',
        14 => 'Mocha Latte Stamp',
        15 => 'Starlight Serif Meet',
        16 => 'Flora Bloom Glass',
        17 => 'Coastal Breeze Pulse',
        18 => 'Symphony Classic Ray',
        19 => 'Silk Ribbon Stack',
        _ => 'Zen Minimal Touch',
      },
      element: LockElement(
        type: ElementType.tapToUnlock,
        width: 200,
        height: 200,
        unlockSkin: UnlockSkin.values[(i + 4) % UnlockSkin.values.length],
        unlockIcon: switch (i % 5) {
          0 => UnlockIcon.lock,
          1 => UnlockIcon.lockOpen,
          2 => UnlockIcon.fingerprint,
          3 => UnlockIcon.power,
          _ => UnlockIcon.chevron,
        },
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        unlockCornerRadius: (i % 4) * 20.0 + 20,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

// (Tap to unlock styles defined above)

// ── RiseCraft: Slide to Unlock Styles (20 unique designs) ─────────────────────

final risecraftSlideUnlockStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-slide-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Runner',
        2 => 'Nordic Frost Slide',
        3 => 'Champagne Aura Track',
        4 => 'Rose Quartz Flow',
        5 => 'Matcha Botanical Rail',
        6 => 'Celestial Gold Channel',
        7 => 'Terracotta Warm Sweep',
        8 => 'Parisian Chic Swipe',
        9 => 'Serene Lavender Wave',
        10 => 'Golden Hour Glow',
        11 => 'Atelier Linen Slider',
        12 => 'Velvet Dusk Groove',
        13 => 'Opal Shimmer Track',
        14 => 'Mocha Latte Slide',
        15 => 'Starlight Serif Rail',
        16 => 'Flora Bloom Channel',
        17 => 'Coastal Breeze Slide',
        18 => 'Symphony Classic Sweep',
        19 => 'Silk Ribbon Track',
        _ => 'Zen Minimal Slider',
      },
      element: LockElement(
        type: ElementType.slideToUnlock,
        width: 640,
        height: 130,
        unlockSkin: UnlockSkin.values[(i + 7) % UnlockSkin.values.length],
        unlockIcon: UnlockIcon.chevron,
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        unlockCornerRadius: 65,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

final risecraftUnlockStyleSet = WidgetStyleSet(
  id: 'builtin-unlock-risecraft',
  name: 'Unlock',
  user: 'risecraft',
  styles: [
    ...risecraftTapUnlockStyles,
    ...risecraftSlideUnlockStyles,
  ],
);

// ── RiseCraft: Shortcut Styles (20 unique designs) ────────────────────────────

final risecraftShortcutStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-shortcuts-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Dock',
        2 => 'Nordic Frost Squircle',
        3 => 'Champagne Aura Glass',
        4 => 'Rose Quartz Bevel',
        5 => 'Matcha Botanical Leaf',
        6 => 'Celestial Gold Star',
        7 => 'Terracotta Warm Tiles',
        8 => 'Parisian Chic Strip',
        9 => 'Serene Lavender Bar',
        10 => 'Golden Hour Rail',
        11 => 'Atelier Linen Stagger',
        12 => 'Velvet Dusk Badges',
        13 => 'Opal Shimmer Orbs',
        14 => 'Mocha Latte Honey',
        15 => 'Starlight Serif Outline',
        16 => 'Flora Bloom Cards',
        17 => 'Coastal Breeze Dock',
        18 => 'Symphony Classic Row',
        19 => 'Silk Ribbon Pills',
        _ => 'Zen Minimal Shortcuts',
      },
      element: LockElement(
        type: ElementType.shortcutSet,
        shortcutStyle: ShortcutStyle.values[(i + 4) % ShortcutStyle.values.length],
        shortcutApps: 'camera,gallery,settings,music,browser,calculator',
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        borderColor: Colors.white24,
        unlockIconScale: 0.65,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

final risecraftShortcutStyleSet = WidgetStyleSet(
  id: 'builtin-shortcuts-risecraft',
  name: 'Shortcuts',
  user: 'risecraft',
  styles: risecraftShortcutStyles,
);

// ── RiseCraft: Day Strip Styles (20 unique designs) ───────────────────────────

final risecraftDayStripStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-daystrip-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Strip',
        2 => 'Nordic Frost Pills',
        3 => 'Champagne Aura Capsules',
        4 => 'Rose Quartz Neon',
        5 => 'Matcha Botanical Date',
        6 => 'Celestial Gold Dots',
        7 => 'Terracotta Warm Tabs',
        8 => 'Parisian Chic Bar',
        9 => 'Serene Lavender Badges',
        10 => 'Golden Hour Neo-Brutal',
        11 => 'Atelier Linen Tear',
        12 => 'Velvet Dusk Orbit',
        13 => 'Opal Shimmer Carousel',
        14 => 'Mocha Latte Bracket',
        15 => 'Starlight Serif Clay',
        16 => 'Flora Bloom Track',
        17 => 'Coastal Breeze Badges',
        18 => 'Symphony Classic Tabs',
        19 => 'Silk Ribbon Capsules',
        _ => 'Zen Minimal Day Strip',
      },
      element: LockElement(
        type: ElementType.dayStrip,
        height: 180,
        fontSize: 8.5,
        dayStripStyle: DayStripStyle.values[(i + 3) % DayStripStyle.values.length],
        color: Colors.white,
        strokeColor: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        colorSecondary: const Color(0x33FB7185),
        borderColor: Colors.white24,
      ),
    ),
];

final risecraftDayStripStyleSet = WidgetStyleSet(
  id: 'builtin-day-strip-risecraft',
  name: 'Day Strip',
  user: 'risecraft',
  styles: risecraftDayStripStyles,
);

// ── RiseCraft: Countdown Ticker Styles (20 unique designs) ────────────────────

final risecraftTickerStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    () {
      final styleName = switch (i) {
        1 => 'Editorial Vogue Glow',
        2 => 'Nordic Frost Ticks',
        3 => 'Champagne Aura Lens',
        4 => 'Rose Quartz Odometer',
        5 => 'Matcha Botanical Wave',
        6 => 'Celestial Gold Beam',
        7 => 'Terracotta Warm Arc',
        8 => 'Parisian Chic Track',
        9 => 'Serene Lavender Floor',
        10 => 'Golden Hour Ring',
        11 => 'Atelier Linen Counter',
        12 => 'Velvet Dusk Laser',
        13 => 'Opal Shimmer Ticker',
        14 => 'Mocha Latte Clock',
        15 => 'Starlight Serif Meter',
        16 => 'Flora Bloom Wave',
        17 => 'Coastal Breeze Gauge',
        18 => 'Symphony Classic Tick',
        19 => 'Silk Ribbon Lens',
        _ => 'Zen Minimal Ticker',
      };
      return WidgetStyle(
        id: 'risecraft-ticker-$i',
        name: styleName,
        type: ElementType.countdownTicker,
        appearance: {
          ...WidgetStyle.capture(
            id: 'risecraft-ticker-$i',
            name: styleName,
            element: LockElement(
              type: ElementType.countdownTicker,
              width: 1000,
              height: 160,
              fontSize: 8,
              tickerStyle: TickerStyle.values[(i + 2) % TickerStyle.values.length],
              color: Colors.white,
              strokeColor: switch (i % 6) {
                0 => const Color(0xFFFB7185),
                1 => const Color(0xFFFBBF24),
                2 => const Color(0xFFA3E635),
                3 => const Color(0xFF7DD3FC),
                4 => const Color(0xFFC084FC),
                _ => const Color(0xFFFB923C),
              },
              colorSecondary: const Color(0x33FB7185),
              borderColor: Colors.white24,
            ),
          ).appearance,
        }..remove('width'),
      );
    }(),
];

final risecraftTickerStyleSet = WidgetStyleSet(
  id: 'builtin-ticker-risecraft',
  name: 'Ticker',
  user: 'risecraft',
  styles: risecraftTickerStyles,
);

// ── RiseCraft: Gauge Sets (20 unique designs) ─────────────────────────────────

final risecraftGaugeStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'risecraft-gauge-$i',
      name: switch (i) {
        1 => 'Editorial Vogue Arc',
        2 => 'Nordic Frost Ring',
        3 => 'Champagne Aura Disc',
        4 => 'Rose Quartz Dial',
        5 => 'Matcha Botanical Segment',
        6 => 'Celestial Gold Orbit',
        7 => 'Terracotta Warm Pie',
        8 => 'Parisian Chic Half Dial',
        9 => 'Serene Lavender Compass',
        10 => 'Golden Hour Bezel',
        11 => 'Atelier Linen Gauge',
        12 => 'Velvet Dusk Ring',
        13 => 'Opal Shimmer Disc',
        14 => 'Mocha Latte Dial',
        15 => 'Starlight Serif Segment',
        16 => 'Flora Bloom Orbit',
        17 => 'Coastal Breeze Pie',
        18 => 'Symphony Classic Half',
        19 => 'Silk Ribbon Compass',
        _ => 'Zen Minimal Bezel',
      },
      element: LockElement(
        type: ElementType.gaugeSet,
        height: 260,
        fontSize: 9,
        gaugeStyle: GaugeStyle.values[(i + 3) % GaugeStyle.values.length],
        color: Colors.white,
        strokeColor: Colors.white70,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFFFB7185),
          1 => const Color(0xFFFBBF24),
          2 => const Color(0xFFA3E635),
          3 => const Color(0xFF7DD3FC),
          4 => const Color(0xFFC084FC),
          _ => const Color(0xFFFB923C),
        },
        unlockAccent: const Color(0x40FB7185),
        borderColor: Colors.white,
      ),
    ),
];

final risecraftGaugeStyleSet = WidgetStyleSet(
  id: 'builtin-gauge-risecraft',
  name: 'Gauges',
  user: 'risecraft',
  styles: risecraftGaugeStyles,
);
