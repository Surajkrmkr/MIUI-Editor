import 'package:flutter/material.dart';

import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';
import 'info_set_builder.dart';
import 'widget_style.dart';

// ── Piyush KPV: Clock Sets (20 unique designs) ────────────────────────────────

const piyushClockSets = <ClockSetPreset>[
  ClockSetPreset(
    id: 'clock-set-piyush-cyber-telemetry',
    name: 'Cyber telemetry',
    user: 'piyush',
    background: Color(0xFF0A0F1D),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -230,
        text: 'SYS // 2026.10.24 · SAT',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFF00F0FF),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -140,
        scale: 3.6,
        font: 'gf:Space Grotesk',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -140,
        scale: 3.6,
        font: 'gf:Space Grotesk',
        color: Color(0xFF00F0FF),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -45,
        text: 'CORE TELEMETRY · 98% STABLE',
        fontSize: 8.5,
        fontWeight: FontWeight.w600,
        font: 'gf:Space Grotesk',
        color: Color(0x88FFFFFF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-titanium-monolith',
    name: 'Titanium monolith',
    user: 'piyush',
    background: Color(0xFF111418),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -190,
        scale: 4.2,
        font: 'gf:Anton',
        color: Color(0xFFF8FAFC),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 4.2,
        font: 'gf:Anton',
        color: Color(0xFF94A3B8),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 40,
        text: 'OCTOBER 24  ·  SATURDAY',
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Inter',
        color: Color(0xFFE2E8F0),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-matrix-terminal',
    name: 'Matrix terminal',
    user: 'piyush',
    background: Color(0xFF040D07),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: '> RUNNING TERMINAL.SH',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF00FF66),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.4,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF00FF66),
      ),
      LockElement(
        type: ElementType.dotClock,
        dy: -130,
        scale: 3.2,
        font: 'gf:JetBrains Mono',
        color: Color(0x6600FF66),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.4,
        font: 'gf:JetBrains Mono',
        color: Color(0xFFE2FBE8),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: '[ 2026-10-24 // SECURE ACCESS ]',
        fontSize: 9,
        fontWeight: FontWeight.w600,
        font: 'gf:JetBrains Mono',
        color: Color(0xAA00FF66),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-solar-amber',
    name: 'Solar amber',
    user: 'piyush',
    background: Color(0xFF1A1208),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -210,
        text: 'SOLAR DUSK  ·  18:42:00',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFFFBBF24),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -125,
        scale: 3.8,
        font: 'gf:Bebas Neue',
        color: Color(0xFFF59E0B),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -125,
        scale: 3.8,
        font: 'gf:Bebas Neue',
        color: Color(0xFFFEF3C7),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -30,
        text: 'SATURDAY, OCTOBER 24',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        font: 'gf:Inter',
        color: Color(0xCCFCD34D),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-hyper-glitch',
    name: 'Hyper glitch',
    user: 'piyush',
    background: Color(0xFF10091D),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -175,
        scale: 3.8,
        font: 'gf:Syne',
        color: Color(0xFFFF007F),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -65,
        scale: 3.8,
        font: 'gf:Syne',
        color: Color(0xFF00F0FF),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 35,
        text: 'ERR:OVERRIDE // SAT.10.24',
        fontSize: 10,
        fontWeight: FontWeight.w800,
        font: 'gf:Space Grotesk',
        color: Color(0xFFFFFFFF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-obsidian-stealth',
    name: 'Obsidian stealth',
    user: 'piyush',
    background: Color(0xFF090A0C),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -210,
        text: 'OCTOBER 24',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Color(0x66FFFFFF),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -125,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -125,
        scale: 3.6,
        font: 'gf:Outfit',
        color: Color(0x55FFFFFF),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -35,
        text: 'SATURDAY',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Color(0xFFFFFFFF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-quantum-split',
    name: 'Quantum split',
    user: 'piyush',
    background: Color(0xFF0F172A),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -185,
        scale: 3.7,
        font: 'gf:Space Grotesk',
        color: Color(0xFF38BDF8),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -75,
        scale: 3.7,
        font: 'gf:Space Grotesk',
        color: Color(0xFFF1F5F9),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 30,
        text: '2026.10.24 · STABLE FREQUENCY',
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFF7DD3FC),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-brutalist-slab',
    name: 'Brutalist slab',
    user: 'piyush',
    background: Color(0xFFE2E8F0),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dx: -65,
        dy: -130,
        scale: 4.4,
        font: 'gf:Anton',
        color: Color(0xFF0F172A),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 65,
        dy: -130,
        scale: 4.4,
        font: 'gf:Anton',
        color: Color(0xFFE11D48),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -25,
        text: 'BERLIN // 24 OCTOBER 2026',
        fontSize: 11,
        fontWeight: FontWeight.w900,
        font: 'gf:Space Grotesk',
        color: Color(0xFF0F172A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-vapor-synth',
    name: 'Vapor synth',
    user: 'piyush',
    background: Color(0xFF160826),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -220,
        text: 'SYNTHWAVE // NIGHT DRIVE',
        fontSize: 9,
        fontWeight: FontWeight.w800,
        font: 'gf:Orbitron',
        color: Color(0xFFC084FC),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -135,
        scale: 3.6,
        font: 'gf:Bebas Neue',
        color: Color(0xFFF472B6),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -135,
        scale: 3.6,
        font: 'gf:Bebas Neue',
        color: Color(0xFF22D3EE),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -45,
        text: 'OCTOBER 24 · SATURDAY',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Inter',
        color: Color(0xFFFDF4FF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-carbon-gt',
    name: 'Carbon GT',
    user: 'piyush',
    background: Color(0xFF0D0D11),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'LAP 04  ·  TRACK MODE ACTIVE',
        fontSize: 9,
        fontWeight: FontWeight.w800,
        font: 'gf:JetBrains Mono',
        color: Color(0xFFEF4444),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -125,
        scale: 3.8,
        font: 'gf:Anton',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -125,
        scale: 3.8,
        font: 'gf:Anton',
        color: Color(0xFFEF4444),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -35,
        text: '2026.10.24 // SAT',
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFFE2E8F0),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-electric-lime',
    name: 'Electric lime',
    user: 'piyush',
    background: Color(0xFF08140B),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.9,
        font: 'gf:Space Grotesk',
        color: Color(0xFF84CC16),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.9,
        font: 'gf:Space Grotesk',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 35,
        text: 'SATURDAY  ·  OCTOBER 24',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFFBEF264),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-neon-horizon',
    name: 'Neon horizon',
    user: 'piyush',
    background: Color(0xFF0F172A),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: 'S A T U R D A Y',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Color(0xFF38BDF8),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -130,
        scale: 3.5,
        font: 'gf:Syne',
        color: Color(0xFFF8FAFC),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -130,
        scale: 3.5,
        font: 'gf:Syne',
        color: Color(0xFF0284C7),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: '2026.10.24',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Color(0xFF94A3B8),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-subzero-frost',
    name: 'Subzero frost',
    user: 'piyush',
    background: Color(0xFF0B192C),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dx: -58,
        dy: -135,
        scale: 3.7,
        font: 'gf:Outfit',
        color: Color(0xFFE0F2FE),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 58,
        dy: -135,
        scale: 3.7,
        font: 'gf:Outfit',
        color: Color(0xFF38BDF8),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -45,
        text: 'FROST // OCT 24 · SAT',
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        font: 'gf:Space Grotesk',
        color: Color(0xFFBAE6FD),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-vector-hud',
    name: 'Vector HUD',
    user: 'piyush',
    background: Color(0xFF030712),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -225,
        text: 'TARGET: 10/24 // LOCAL COORD',
        fontSize: 8.5,
        fontWeight: FontWeight.w700,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF10B981),
      ),
      LockElement(
        type: ElementType.hourClock,
        dy: -145,
        scale: 3.2,
        font: 'gf:JetBrains Mono',
        color: Color(0xFFECFDF5),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -55,
        scale: 3.2,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF34D399),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: 30,
        text: 'LOCK STATUS: ACTIVE',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF059669),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-onyx-gold',
    name: 'Onyx gold',
    user: 'piyush',
    background: Color(0xFF0A0A0A),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -210,
        text: 'OCTOBER  ·  TWENTY FOUR',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFFD97706),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -125,
        scale: 3.6,
        font: 'gf:Cinzel',
        color: Color(0xFFFDE68A),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -125,
        scale: 3.6,
        font: 'gf:Cinzel',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -35,
        text: 'S A T U R D A Y',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFFB45309),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-prism-flare',
    name: 'Prism flare',
    user: 'piyush',
    background: Color(0xFF130E26),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 4.0,
        font: 'gf:Anton',
        color: Color(0xFF818CF8),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 4.0,
        font: 'gf:Anton',
        color: Color(0xFFC084FC),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 40,
        text: 'SATURDAY, 24 OCTOBER',
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        font: 'gf:Inter',
        color: Color(0xFFE0E7FF),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-kinetic-punch',
    name: 'Kinetic punch',
    user: 'piyush',
    background: Color(0xFF18181B),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -215,
        text: '10.24 · SATURDAY',
        fontSize: 10,
        fontWeight: FontWeight.w800,
        font: 'gf:Space Grotesk',
        color: Color(0xFFF43F5E),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -60,
        dy: -130,
        scale: 3.8,
        font: 'gf:Bebas Neue',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 60,
        dy: -130,
        scale: 3.8,
        font: 'gf:Bebas Neue',
        color: Color(0xFFFB7185),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -40,
        text: 'AUTONOMOUS STUDIO',
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: Color(0xFF71717A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-nordic-mono',
    name: 'Nordic mono',
    user: 'piyush',
    background: Color(0xFF0F172A),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dx: -55,
        dy: -135,
        scale: 3.4,
        font: 'gf:JetBrains Mono',
        color: Color(0xFFF8FAFC),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 55,
        dy: -135,
        scale: 3.4,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF38BDF8),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -45,
        text: 'SAT · 24 OCT · 2026',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        font: 'gf:JetBrains Mono',
        color: Color(0xFF94A3B8),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-digital-pulse',
    name: 'Digital pulse',
    user: 'piyush',
    background: Color(0xFF050505),
    elements: [
      LockElement(
        type: ElementType.dateTimeText1,
        dy: -220,
        text: 'REC [●] LIVE DOCK',
        fontSize: 9,
        fontWeight: FontWeight.w800,
        font: 'gf:JetBrains Mono',
        color: Color(0xFFEF4444),
      ),
      LockElement(
        type: ElementType.hourClock,
        dx: -56,
        dy: -135,
        scale: 3.5,
        font: 'gf:Space Grotesk',
        color: Color(0xFFFFFFFF),
      ),
      LockElement(
        type: ElementType.minClock,
        dx: 56,
        dy: -135,
        scale: 3.5,
        font: 'gf:Space Grotesk',
        color: Color(0xFF00F0FF),
      ),
      LockElement(
        type: ElementType.dateTimeText2,
        dy: -45,
        text: 'SATURDAY, OCTOBER 24, 2026',
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFF71717A),
      ),
    ],
  ),
  ClockSetPreset(
    id: 'clock-set-piyush-aurora-matrix',
    name: 'Aurora matrix',
    user: 'piyush',
    background: Color(0xFF061A1D),
    elements: [
      LockElement(
        type: ElementType.hourClock,
        dy: -180,
        scale: 3.8,
        font: 'gf:Syne',
        color: Color(0xFF2DD4BF),
      ),
      LockElement(
        type: ElementType.minClock,
        dy: -70,
        scale: 3.8,
        font: 'gf:Syne',
        color: Color(0xFF99F6E4),
      ),
      LockElement(
        type: ElementType.dateTimeText1,
        dy: 35,
        text: 'AURORA CYCLE  ·  OCT 24',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        font: 'gf:Space Grotesk',
        color: Color(0xFF5EEAD4),
      ),
    ],
  ),
];

// ── Piyush KPV: Weather Sets (20 unique designs) ──────────────────────────────

final piyushWeatherSets = <ClockSetPreset>[
  // 1. Cyber Telemetry HUD
  buildWeatherPreset(
    id: 'weather-set-piyush-1',
    name: 'Cyber telemetry HUD',
    user: 'piyush',
    background: const Color(0xFF0A0F1D),
    design: (b) {
      b.rect(0, 0, 130, 48, r: 4, fill: const Color(0x1800F0FF), line: const Color(0xFF00F0FF), lineW: 1.5);
      b.rect(-56, -18, 8, 2, fill: const Color(0xFF00F0FF));
      b.rect(-56, -18, 2, 8, fill: const Color(0xFF00F0FF));
      b.rect(56, 18, 8, 2, fill: const Color(0xFF00F0FF));
      b.rect(56, 18, 2, 8, fill: const Color(0xFF00F0FF));
      b.icon(-38, 0, 0.75);
      b.text(ElementType.weatherTemp, -10, -5, 16, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, -10, 11, 8.5, const Color(0xFF00F0FF), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 38, -5, 8.5, Colors.white70, weight: FontWeight.w600);
      b.text(ElementType.weatherTemperatureRange, 38, 9, 7.5, Colors.white38);
    },
  ),

  // 2. Quantum Radar Pod
  buildWeatherPreset(
    id: 'weather-set-piyush-2',
    name: 'Quantum radar pod',
    user: 'piyush',
    background: const Color(0xFF050B14),
    design: (b) {
      b.disc(0, 0, 60, line: const Color(0x6000F0FF), lineW: 1.5);
      b.disc(0, 0, 40, line: const Color(0x3500F0FF), lineW: 1.0);
      b.rect(0, -28, 1, 6, fill: const Color(0xFF00F0FF));
      b.rect(0, 28, 1, 6, fill: const Color(0xFF00F0FF));
      b.rect(-28, 0, 6, 1, fill: const Color(0xFF00F0FF));
      b.rect(28, 0, 6, 1, fill: const Color(0xFF00F0FF));
      b.icon(0, -8, 0.75);
      b.text(ElementType.weatherTemp, 0, 12, 13, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
    },
  ),

  // 3. Glitch Terminal
  buildWeatherPreset(
    id: 'weather-set-piyush-3',
    name: 'Glitch terminal',
    user: 'piyush',
    background: const Color(0xFF080612),
    design: (b) {
      b.rect(-2, -2, 120, 44, r: 6, line: const Color(0xFFFF007F), lineW: 1.2);
      b.rect(2, 2, 120, 44, r: 6, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.icon(-36, 0, 0.72);
      b.text(ElementType.weatherTemp, 0, -5, 15, Colors.white, weight: FontWeight.w800, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, 0, 11, 8.5, const Color(0xFF00F0FF), weight: FontWeight.w700);
      b.text(ElementType.weatherHumidity, 38, 0, 9, const Color(0xFFFF007F), weight: FontWeight.w700);
    },
  ),

  // 4. Solar Amber Station
  buildWeatherPreset(
    id: 'weather-set-piyush-4',
    name: 'Solar amber station',
    user: 'piyush',
    background: const Color(0xFF140D05),
    design: (b) {
      b.rect(0, 0, 126, 46, r: 10, fill: const Color(0x25F59E0B), line: const Color(0xFFF59E0B), lineW: 1.6);
      b.icon(-38, 0, 0.75);
      b.text(ElementType.weatherTemp, -4, -6, 16, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, -4, 11, 8, const Color(0xFFF59E0B), weight: FontWeight.w700);
      b.rect(34, 0, 42, 22, r: 11, fill: const Color(0x40F59E0B));
      b.text(ElementType.weatherAqi, 34, 0, 8.5, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 5. Obsidian Hex Capsule
  buildWeatherPreset(
    id: 'weather-set-piyush-5',
    name: 'Obsidian hex capsule',
    user: 'piyush',
    background: const Color(0xFF07090E),
    design: (b) {
      b.rect(0, 0, 136, 40, r: 8, fill: const Color(0x2510B981), line: const Color(0xFF10B981), lineW: 1.5);
      b.icon(-46, 0, 0.7);
      b.text(ElementType.weatherTemp, -16, 0, 14, Colors.white, weight: FontWeight.w800, font: 'gf:Space Grotesk');
      b.rect(12, 0, 1.2, 22, fill: const Color(0x4010B981));
      b.text(ElementType.weatherCity, 42, -5, 8.5, Colors.white, weight: FontWeight.w700);
      b.text(ElementType.weatherDesc, 42, 8, 8, const Color(0xFF6EE7B7), weight: FontWeight.w600);
    },
  ),

  // 6. Vector Wireframe Box
  buildWeatherPreset(
    id: 'weather-set-piyush-6',
    name: 'Vector wireframe box',
    user: 'piyush',
    background: const Color(0xFF04060A),
    design: (b) {
      b.rect(0, 0, 118, 56, r: 4, fill: const Color(0x1500F0FF), line: const Color(0x4000F0FF), lineW: 1.0);
      b.rect(-54, -23, 10, 2, fill: const Color(0xFF00F0FF));
      b.rect(-54, -23, 2, 10, fill: const Color(0xFF00F0FF));
      b.rect(54, 23, 10, 2, fill: const Color(0xFF00F0FF));
      b.rect(54, 23, 2, 10, fill: const Color(0xFF00F0FF));
      b.icon(-28, -6, 0.75);
      b.text(ElementType.weatherTemp, 18, -6, 16, Colors.white, weight: FontWeight.w900);
      b.rect(0, 14, 96, 1, fill: const Color(0x3000F0FF));
      b.text(ElementType.weatherCity, -24, 21, 7.5, Colors.white70);
      b.text(ElementType.weatherDesc, 24, 21, 7.5, const Color(0xFF00F0FF), weight: FontWeight.w600);
    },
  ),

  // 7. Titanium Split Module
  buildWeatherPreset(
    id: 'weather-set-piyush-7',
    name: 'Titanium split module',
    user: 'piyush',
    background: const Color(0xFF0D0F14),
    design: (b) {
      // Left module
      b.rect(-34, 0, 52, 48, r: 6, fill: const Color(0x2038BDF8), line: const Color(0x7038BDF8), lineW: 1.2);
      b.icon(-34, -8, 0.7);
      b.text(ElementType.weatherCity, -34, 12, 7.5, Colors.white70, weight: FontWeight.w600);
      // Right module
      b.rect(34, 0, 70, 48, r: 6, fill: const Color(0x2038BDF8), line: const Color(0x7038BDF8), lineW: 1.2);
      b.text(ElementType.weatherTemp, 34, -7, 16, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherDesc, 34, 11, 8, const Color(0xFF38BDF8), weight: FontWeight.w700);
    },
  ),

  // 8. Subzero Barometer
  buildWeatherPreset(
    id: 'weather-set-piyush-8',
    name: 'Subzero barometer',
    user: 'piyush',
    background: const Color(0xFF06131F),
    design: (b) {
      b.rect(0, 0, 128, 46, r: 10, fill: const Color(0x250284C7), line: const Color(0xFF38BDF8), lineW: 1.6);
      b.bar(-44, 0, 6, 30, color: const Color(0xFF38BDF8), track: const Color(0x30FFFFFF));
      b.icon(-22, 0, 0.7);
      b.text(ElementType.weatherTemp, 8, -5, 15, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 8, 10, 8, const Color(0xFFBAE6FD), weight: FontWeight.w600);
      b.text(ElementType.weatherHumidity, 44, 0, 8.5, Colors.white70);
    },
  ),

  // 9. Matrix Data Stream
  buildWeatherPreset(
    id: 'weather-set-piyush-9',
    name: 'Matrix data stream',
    user: 'piyush',
    background: const Color(0xFF030D06),
    design: (b) {
      b.rect(0, 0, 124, 40, r: 4, fill: const Color(0x2022C55E), line: const Color(0xFF22C55E), lineW: 1.4);
      b.label('>', -46, 0, 14, const Color(0xFF22C55E), weight: FontWeight.w900);
      b.text(ElementType.weatherTemp, -24, 0, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, 14, -5, 8, const Color(0xFF86EFAC), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 14, 8, 7.5, Colors.white70);
      b.text(ElementType.weatherAqi, 48, 0, 8, const Color(0xFF22C55E), weight: FontWeight.w800);
    },
  ),

  // 10. Aero Horizon Strip
  buildWeatherPreset(
    id: 'weather-set-piyush-10',
    name: 'Aero horizon strip',
    user: 'piyush',
    background: const Color(0xFF090D18),
    design: (b) {
      b.rect(0, 0, 150, 32, r: 16, fill: const Color(0x2500F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.icon(-56, 0, 0.6);
      b.text(ElementType.weatherTemp, -28, 0, 13, Colors.white, weight: FontWeight.w800);
      b.rect(-6, 0, 1, 16, fill: const Color(0x4000F0FF));
      b.text(ElementType.weatherDesc, 16, 0, 8, const Color(0xFF00F0FF), weight: FontWeight.w700);
      b.rect(38, 0, 1, 16, fill: const Color(0x4000F0FF));
      b.text(ElementType.weatherAqi, 56, 0, 8, Colors.white);
    },
  ),

  // 11. Prism Atmosphere
  buildWeatherPreset(
    id: 'weather-set-piyush-11',
    name: 'Prism atmosphere',
    user: 'piyush',
    background: const Color(0xFF10071C),
    design: (b) {
      b.rect(0, 0, 114, 52, r: 12, fill: const Color(0x258B5CF6), line: const Color(0xFFA855F7), lineW: 1.8);
      b.disc(-30, 0, 36, fill: const Color(0x3500F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.icon(-30, 0, 0.7);
      b.text(ElementType.weatherTemp, 18, -6, 16, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherDesc, 18, 10, 8.5, const Color(0xFFE9D5FF), weight: FontWeight.w700);
    },
  ),

  // 12. Vaporwave Forecast
  buildWeatherPreset(
    id: 'weather-set-piyush-12',
    name: 'Vaporwave forecast',
    user: 'piyush',
    background: const Color(0xFF1A0A24),
    design: (b) {
      b.rect(0, 0, 126, 48, r: 10, fill: const Color(0x30EC4899), line: const Color(0xFFF43F5E), lineW: 1.6);
      b.disc(38, 0, 34, fill: const Color(0xFFF59E0B));
      b.icon(-38, 0, 0.75);
      b.text(ElementType.weatherTemp, 0, -5, 16, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
      b.text(ElementType.weatherDesc, 0, 11, 8.5, const Color(0xFFFDA4AF), weight: FontWeight.w700);
    },
  ),

  // 13. Electric Lime Turbine
  buildWeatherPreset(
    id: 'weather-set-piyush-13',
    name: 'Electric lime turbine',
    user: 'piyush',
    background: const Color(0xFF091206),
    design: (b) {
      b.disc(0, 0, 58, fill: const Color(0x2084CC16), line: const Color(0xFF84CC16), lineW: 2.0);
      b.arc(0, 0, 48, 3, color: const Color(0xFF84CC16), track: Colors.transparent);
      b.icon(0, -7, 0.75);
      b.text(ElementType.weatherTemp, 0, 13, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 14. Stealth Dark Pod
  buildWeatherPreset(
    id: 'weather-set-piyush-14',
    name: 'Stealth dark pod',
    user: 'piyush',
    background: const Color(0xFF050505),
    design: (b) {
      b.rect(0, 0, 116, 40, r: 6, fill: const Color(0x18FFFFFF), line: const Color(0x40FFFFFF), lineW: 1.0);
      b.icon(-38, 0, 0.65);
      b.text(ElementType.weatherTemp, -10, 0, 14, Colors.white, weight: FontWeight.w700);
      b.rect(14, 0, 1, 18, fill: const Color(0x25FFFFFF));
      b.text(ElementType.weatherCity, 38, 0, 8.5, Colors.white70);
    },
  ),

  // 15. Kinetic Micro Dock
  buildWeatherPreset(
    id: 'weather-set-piyush-15',
    name: 'Kinetic micro dock',
    user: 'piyush',
    background: const Color(0xFF080D1A),
    design: (b) {
      b.rect(0, 0, 84, 58, r: 12, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.4);
      b.icon(0, -12, 0.78);
      b.text(ElementType.weatherTemp, 0, 12, 14, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 16. Onyx Metro Card
  buildWeatherPreset(
    id: 'weather-set-piyush-16',
    name: 'Onyx metro card',
    user: 'piyush',
    background: const Color(0xFF0B0D12),
    design: (b) {
      b.rect(0, 0, 128, 48, r: 6, fill: const Color(0x1800F0FF), line: const Color(0x3500F0FF), lineW: 1.0);
      b.rect(-58, 0, 4, 38, r: 2, fill: const Color(0xFF00F0FF)); // Indicator bar
      b.icon(-30, 0, 0.7);
      b.text(ElementType.weatherTemp, 10, -5, 15, Colors.white, weight: FontWeight.w800);
      b.text(ElementType.weatherDesc, 10, 11, 8.5, const Color(0xFF00F0FF), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 44, 0, 8, Colors.white60);
    },
  ),

  // 17. Hyper Station Pro
  buildWeatherPreset(
    id: 'weather-set-piyush-17',
    name: 'Hyper station pro',
    user: 'piyush',
    background: const Color(0xFF0A0F1D),
    design: (b) {
      b.rect(0, 0, 134, 54, r: 8, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.5);
      b.icon(-40, -4, 0.8);
      b.text(ElementType.weatherTemp, 4, -8, 16, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherCity, 44, -8, 8, const Color(0xFF00F0FF), weight: FontWeight.w700);
      b.rect(0, 12, 116, 1, fill: const Color(0x3000F0FF));
      b.text(ElementType.weatherDesc, -28, 19, 7.5, Colors.white70);
      b.text(ElementType.weatherHumidity, 28, 19, 7.5, const Color(0xFF00F0FF));
    },
  ),

  // 18. Nordic Frost Tile
  buildWeatherPreset(
    id: 'weather-set-piyush-18',
    name: 'Nordic frost tile',
    user: 'piyush',
    background: const Color(0xFF0A1826),
    design: (b) {
      b.rect(0, 0, 94, 62, r: 14, fill: const Color(0x2538BDF8), line: const Color(0x8038BDF8), lineW: 1.5);
      b.icon(-22, -12, 0.75);
      b.text(ElementType.weatherTemp, 20, -12, 15, Colors.white, weight: FontWeight.w800);
      b.rect(0, 8, 76, 1, fill: const Color(0x3038BDF8));
      b.text(ElementType.weatherDesc, 0, 20, 8, const Color(0xFFBAE6FD), weight: FontWeight.w600);
    },
  ),

  // 19. Digital Barcode Telemetry
  buildWeatherPreset(
    id: 'weather-set-piyush-19',
    name: 'Digital barcode tile',
    user: 'piyush',
    background: const Color(0xFF080B10),
    design: (b) {
      b.rect(0, 0, 130, 42, r: 4, fill: const Color(0x1800F0FF), line: const Color(0x5000F0FF), lineW: 1.0);
      b.icon(-44, 0, 0.7);
      b.text(ElementType.weatherTemp, -16, 0, 15, Colors.white, weight: FontWeight.w900);
      b.rect(12, -4, 2, 20, fill: const Color(0xFF00F0FF));
      b.rect(16, -4, 4, 20, fill: const Color(0xFF00F0FF));
      b.rect(22, -4, 1, 20, fill: const Color(0xFF00F0FF));
      b.text(ElementType.weatherDesc, 44, 0, 8, const Color(0xFF00F0FF), weight: FontWeight.w700);
    },
  ),

  // 20. Apex Speed HUD
  buildWeatherPreset(
    id: 'weather-set-piyush-20',
    name: 'Apex speed HUD',
    user: 'piyush',
    background: const Color(0xFF140B06),
    design: (b) {
      b.rect(0, 0, 132, 44, r: 6, fill: const Color(0x20F59E0B), line: const Color(0xFFF59E0B), lineW: 1.6);
      b.icon(-42, 0, 0.75);
      b.text(ElementType.weatherTemp, -10, -5, 16, Colors.white, weight: FontWeight.w900);
      b.text(ElementType.weatherDesc, -10, 11, 8.5, const Color(0xFFF59E0B), weight: FontWeight.w700);
      b.text(ElementType.weatherCity, 40, -5, 8.5, Colors.white70);
      b.text(ElementType.weatherAqi, 40, 9, 8, const Color(0xFFF59E0B));
    },
  ),
];

// ── Piyush KPV: Battery Sets (20 unique designs) ──────────────────────────────

final piyushBatterySets = <ClockSetPreset>[
  // 1. Cyber Arc Reactor
  buildBatteryPreset(
    id: 'battery-set-piyush-1',
    name: 'Cyber arc reactor',
    user: 'piyush',
    background: const Color(0xFF0A0F1D),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 2.2);
      b.arc(0, 0, 44, 4, color: const Color(0xFF00F0FF), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
    },
  ),

  // 2. Titanium Power Pill
  buildBatteryPreset(
    id: 'battery-set-piyush-2',
    name: 'Titanium power pill',
    user: 'piyush',
    background: const Color(0xFF090A0C),
    design: (b) {
      b.rect(0, 0, 116, 40, r: 20, fill: const Color(0x2010B981), line: const Color(0xFF10B981), lineW: 1.8);
      b.arc(-32, 0, 26, 4, color: const Color(0xFF10B981), track: const Color(0x25FFFFFF));
      b.label('POWER', 16, -6, 7.5, const Color(0xFF6EE7B7), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 16, 8, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 3. Neon Matrix Pod
  buildBatteryPreset(
    id: 'battery-set-piyush-3',
    name: 'Neon matrix pod',
    user: 'piyush',
    background: const Color(0xFF040C07),
    design: (b) {
      b.rect(0, 0, 110, 46, r: 6, fill: const Color(0x1822C55E), line: const Color(0xFF22C55E), lineW: 1.4);
      b.rect(-34, 0, 5, 20, r: 2, fill: const Color(0xFF22C55E));
      b.rect(-24, 0, 5, 26, r: 2, fill: const Color(0xFF22C55E));
      b.rect(-14, 0, 5, 32, r: 2, fill: const Color(0xFF22C55E));
      b.text(ElementType.batteryText, 20, 0, 15, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 4. Solar Amber Cell
  buildBatteryPreset(
    id: 'battery-set-piyush-4',
    name: 'Solar amber cell',
    user: 'piyush',
    background: const Color(0xFF140D05),
    design: (b) {
      b.arc(0, 0, 54, 5.5, color: const Color(0xFFF59E0B), track: const Color(0x25F59E0B), start: 135, sweep: 270);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
    },
  ),

  // 5. Obsidian Fuel Gauge
  buildBatteryPreset(
    id: 'battery-set-piyush-5',
    name: 'Obsidian fuel gauge',
    user: 'piyush',
    background: const Color(0xFF090A0E),
    design: (b) {
      b.arc(0, 10, 68, 6, color: const Color(0xFF00F0FF), track: const Color(0x2500F0FF), start: 180, sweep: 180);
      b.rect(0, 10, 68, 1, fill: const Color(0x4000F0FF));
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 6. Glitch Power Hub
  buildBatteryPreset(
    id: 'battery-set-piyush-6',
    name: 'Glitch power hub',
    user: 'piyush',
    background: const Color(0xFF0E0614),
    design: (b) {
      b.rect(-2, -2, 106, 40, r: 6, line: const Color(0xFFFF007F), lineW: 1.2);
      b.rect(2, 2, 106, 40, r: 6, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.text(ElementType.batteryText, 0, 0, 16, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
    },
  ),

  // 7. Quantum Double Arc
  buildBatteryPreset(
    id: 'battery-set-piyush-7',
    name: 'Quantum double arc',
    user: 'piyush',
    background: const Color(0xFF0A0F1D),
    design: (b) {
      b.arc(0, 0, 56, 4.5, color: const Color(0xFF00F0FF), track: const Color(0x2000F0FF));
      b.arc(0, 0, 42, 3.5, color: const Color(0xFFF59E0B), track: const Color(0x20F59E0B));
      b.text(ElementType.batteryText, 0, 0, 12, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 8. Vector HUD Battery
  buildBatteryPreset(
    id: 'battery-set-piyush-8',
    name: 'Vector HUD battery',
    user: 'piyush',
    background: const Color(0xFF04060A),
    design: (b) {
      b.rect(0, 0, 116, 42, r: 4, fill: const Color(0x1600F0FF), line: const Color(0x5000F0FF), lineW: 1.0);
      b.rect(-52, -18, 8, 2, fill: const Color(0xFF00F0FF));
      b.rect(-52, -18, 2, 8, fill: const Color(0xFF00F0FF));
      b.bar(0, 7, 92, 5, color: const Color(0xFF00F0FF), track: const Color(0x20FFFFFF));
      b.label('PWR.SYS', -24, -6, 7.5, const Color(0xFF00F0FF), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 30, -6, 11, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 9. Carbon Racing Pack
  buildBatteryPreset(
    id: 'battery-set-piyush-9',
    name: 'Carbon racing pack',
    user: 'piyush',
    background: const Color(0xFF080D0B),
    design: (b) {
      b.rect(0, 0, 122, 40, r: 8, fill: const Color(0x2010B981), line: const Color(0xFF10B981), lineW: 1.5);
      b.bar(0, 7, 98, 6, color: const Color(0xFF10B981), track: const Color(0x25FFFFFF));
      b.label('PACK // CELL', -24, -6, 7.5, const Color(0xFF6EE7B7), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 34, -6, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 10. Subzero Charge Ring
  buildBatteryPreset(
    id: 'battery-set-piyush-10',
    name: 'Subzero charge ring',
    user: 'piyush',
    background: const Color(0xFF06131F),
    design: (b) {
      b.disc(0, 0, 56, fill: const Color(0x200284C7), line: const Color(0xFF38BDF8), lineW: 2.0);
      b.arc(0, 0, 44, 4, color: const Color(0xFF38BDF8), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 11. Onyx Dual Cell
  buildBatteryPreset(
    id: 'battery-set-piyush-11',
    name: 'Onyx dual cell',
    user: 'piyush',
    background: const Color(0xFF080A0E),
    design: (b) {
      b.rect(-30, 0, 44, 38, r: 19, fill: const Color(0x2500F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.arc(-30, 0, 24, 3, color: const Color(0xFF00F0FF), track: Colors.transparent);
      b.rect(30, 0, 44, 38, r: 19, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.text(ElementType.batteryText, 30, 0, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 12. Prism Energy Bar
  buildBatteryPreset(
    id: 'battery-set-piyush-12',
    name: 'Prism energy bar',
    user: 'piyush',
    background: const Color(0xFF10071C),
    design: (b) {
      b.rect(0, 0, 124, 36, r: 6, fill: const Color(0x258B5CF6), line: const Color(0xFFA855F7), lineW: 1.4);
      b.bar(-16, 0, 72, 6, color: const Color(0xFFA855F7), track: const Color(0x20FFFFFF));
      b.text(ElementType.batteryText, 38, 0, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 13. Vapor Neon Capsule
  buildBatteryPreset(
    id: 'battery-set-piyush-13',
    name: 'Vapor neon capsule',
    user: 'piyush',
    background: const Color(0xFF1A0A24),
    design: (b) {
      b.rect(0, 0, 114, 40, r: 20, fill: const Color(0x25EC4899), line: const Color(0xFFF43F5E), lineW: 1.6);
      b.bar(0, 7, 88, 5, color: const Color(0xFFF43F5E), track: const Color(0x20FFFFFF));
      b.label('SYNTH', -20, -6, 7.5, const Color(0xFFFDA4AF), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 26, -6, 12, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 14. Electric Lime Turbine
  buildBatteryPreset(
    id: 'battery-set-piyush-14',
    name: 'Electric lime turbine',
    user: 'piyush',
    background: const Color(0xFF091206),
    design: (b) {
      b.disc(0, 0, 56, line: const Color(0x5084CC16), lineW: 1.5);
      b.arc(0, 0, 56, 4.5, color: const Color(0xFF84CC16), track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w900, font: 'gf:Space Grotesk');
    },
  ),

  // 15. Digital Pulse Battery
  buildBatteryPreset(
    id: 'battery-set-piyush-15',
    name: 'Digital pulse battery',
    user: 'piyush',
    background: const Color(0xFF060B12),
    design: (b) {
      b.rect(0, 0, 126, 38, r: 8, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.4);
      b.rect(-36, 0, 20, 12, r: 3, line: const Color(0xFF00F0FF), lineW: 1.2);
      b.rect(-25, 0, 2, 5, fill: const Color(0xFF00F0FF));
      b.text(ElementType.batteryText, 16, 0, 15, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 16. Kinetic Micro Arc
  buildBatteryPreset(
    id: 'battery-set-piyush-16',
    name: 'Kinetic micro arc',
    user: 'piyush',
    background: const Color(0xFF080D1A),
    design: (b) {
      b.arc(0, 0, 50, 4.5, color: const Color(0xFF00F0FF), track: const Color(0x2500F0FF));
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 17. Aero Telemetry Power
  buildBatteryPreset(
    id: 'battery-set-piyush-17',
    name: 'Aero telemetry power',
    user: 'piyush',
    background: const Color(0xFF090D18),
    design: (b) {
      b.rect(0, 0, 144, 32, r: 16, fill: const Color(0x2000F0FF), line: const Color(0xFF00F0FF), lineW: 1.2);
      b.bar(-18, 0, 80, 5, color: const Color(0xFF00F0FF), track: const Color(0x25FFFFFF));
      b.text(ElementType.batteryText, 44, 0, 11, Colors.white, weight: FontWeight.w900);
    },
  ),

  // 18. Nordic Frost Gauge
  buildBatteryPreset(
    id: 'battery-set-piyush-18',
    name: 'Nordic frost gauge',
    user: 'piyush',
    background: const Color(0xFF0A1826),
    design: (b) {
      b.arc(0, 10, 66, 6, color: const Color(0xFF38BDF8), track: const Color(0x3038BDF8), start: 180, sweep: 180);
      b.text(ElementType.batteryText, 0, 0, 14, Colors.white, weight: FontWeight.w800);
    },
  ),

  // 19. Stealth Dark Reactor
  buildBatteryPreset(
    id: 'battery-set-piyush-19',
    name: 'Stealth dark reactor',
    user: 'piyush',
    background: const Color(0xFF050505),
    design: (b) {
      b.disc(0, 0, 52, line: const Color(0x30FFFFFF), lineW: 1.2);
      b.arc(0, 0, 52, 2.5, color: Colors.white, track: Colors.transparent);
      b.text(ElementType.batteryText, 0, 0, 13, Colors.white, weight: FontWeight.w600);
    },
  ),

  // 20. Hyper Voltage Pro
  buildBatteryPreset(
    id: 'battery-set-piyush-20',
    name: 'Hyper voltage pro',
    user: 'piyush',
    background: const Color(0xFF140B06),
    design: (b) {
      b.rect(0, 0, 126, 44, r: 6, fill: const Color(0x25F59E0B), line: const Color(0xFFF59E0B), lineW: 1.6);
      b.bar(0, 8, 100, 5, color: const Color(0xFFF59E0B), track: const Color(0x25FFFFFF));
      b.label('VOLT.MAX', -24, -6, 7.5, const Color(0xFFF59E0B), weight: FontWeight.w800);
      b.text(ElementType.batteryText, 32, -6, 12, Colors.white, weight: FontWeight.w900);
    },
  ),
];

// ── Piyush KPV: Calendar Grid Styles (20 unique designs) ──────────────────────

final piyushCalendarStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-cal-$i',
      name: switch (i) {
        1 => 'Cyber Matrix Grid',
        2 => 'Neon Brutalist Pill',
        3 => 'Titanium Sleek Week',
        4 => 'Obsidian Bento',
        5 => 'Solar Amber Strip',
        6 => 'Glitch Hologram',
        7 => 'Quantum Monolith',
        8 => 'Vector HUD Radar',
        9 => 'Carbon Racing Grid',
        10 => 'Subzero Minimal Dots',
        11 => 'Onyx Gold Ledger',
        12 => 'Prism Gradient Aura',
        13 => 'Vaporwave Split-Flap',
        14 => 'Electric Lime Capsule',
        15 => 'Digital Pulse Box',
        16 => 'Kinetic Floating Badges',
        17 => 'Aero Outline Rings',
        18 => 'Nordic Frost Window',
        19 => 'Stealth Dark Classic',
        _ => 'Hyper Studio Calendar',
      },
      element: LockElement(
        type: ElementType.calendarGrid,
        width: 1000,
        height: 270,
        calendarRows: (i % 3) + 1,
        calendarShowMonth: true,
        calendarShowWeekdays: true,
        calendarStyle: CalendarStyle.values[(i - 1) % CalendarStyle.values.length],
        fontSize: 8.5,
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEC4899),
          _ => const Color(0xFF38BDF8),
        },
        borderColor: Colors.white24,
        unlockAccent: const Color(0x3300F0FF),
      ),
    ),
];

final piyushCalendarStyleSet = WidgetStyleSet(
  id: 'builtin-calendar-piyush',
  name: 'Calendar',
  user: 'piyush',
  styles: piyushCalendarStyles,
);

// ── Piyush KPV: Tap to Unlock Styles (20 unique designs) ──────────────────────

final piyushTapUnlockStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-tap-$i',
      name: switch (i) {
        1 => 'Cyber Fingerprint Sensor',
        2 => 'Neon Hex Pulse',
        3 => 'Titanium Power Keycap',
        4 => 'Obsidian Glow Orb',
        5 => 'Solar Amber Radar',
        6 => 'Glitch Wave Notch',
        7 => 'Quantum Gradient Flow',
        8 => 'Vector Ring Button',
        9 => 'Carbon Bolt Button',
        10 => 'Subzero Frosted Disc',
        11 => 'Onyx Gold Stamp',
        12 => 'Prism Liquid Glass',
        13 => 'Vaporwave Pill Stack',
        14 => 'Electric Lime Carved',
        15 => 'Digital Pulse Line',
        16 => 'Kinetic Ghost Stack',
        17 => 'Aero Inset Tile',
        18 => 'Nordic Dome Ray',
        19 => 'Stealth Dark Meet',
        _ => 'Hyper Biometric Pro',
      },
      element: LockElement(
        type: ElementType.tapToUnlock,
        width: 200,
        height: 200,
        unlockSkin: UnlockSkin.values[(i - 1) % UnlockSkin.values.length],
        unlockIcon: switch (i % 5) {
          0 => UnlockIcon.fingerprint,
          1 => UnlockIcon.power,
          2 => UnlockIcon.lock,
          3 => UnlockIcon.lockOpen,
          _ => UnlockIcon.chevron,
        },
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEF4444),
          _ => const Color(0xFF38BDF8),
        },
        unlockCornerRadius: (i % 4) * 20.0 + 20,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

// (Tap to unlock styles defined above)

// ── Piyush KPV: Slide to Unlock Styles (20 unique designs) ────────────────────

final piyushSlideUnlockStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-slide-$i',
      name: switch (i) {
        1 => 'Cyber Telemetry Slider',
        2 => 'Neon Flow Track',
        3 => 'Titanium Grooved Track',
        4 => 'Obsidian Glass Rail',
        5 => 'Solar Amber Chevron',
        6 => 'Glitch Power Slide',
        7 => 'Quantum Wave Track',
        8 => 'Vector Arrow Channel',
        9 => 'Carbon Racing Strip',
        10 => 'Subzero Frost Bar',
        11 => 'Onyx Gold Channel',
        12 => 'Prism Glow Slider',
        13 => 'Vapor Pill Runway',
        14 => 'Electric Lime Slide',
        15 => 'Digital Pulse Track',
        16 => 'Kinetic Tactile Rail',
        17 => 'Aero Hex Slider',
        18 => 'Nordic Clean Swipe',
        19 => 'Stealth Dark Slide',
        _ => 'Hyper Velocity Slider',
      },
      element: LockElement(
        type: ElementType.slideToUnlock,
        width: 640,
        height: 130,
        unlockSkin: UnlockSkin.values[(i + 3) % UnlockSkin.values.length],
        unlockIcon: UnlockIcon.chevron,
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEC4899),
          _ => const Color(0xFF38BDF8),
        },
        unlockCornerRadius: 65,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

final piyushUnlockStyleSet = WidgetStyleSet(
  id: 'builtin-unlock-piyush',
  name: 'Unlock',
  user: 'piyush',
  styles: [
    ...piyushTapUnlockStyles,
    ...piyushSlideUnlockStyles,
  ],
);

// ── Piyush KPV: Shortcut Styles (20 unique designs) ───────────────────────────

final piyushShortcutStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-shortcuts-$i',
      name: switch (i) {
        1 => 'Cyber Neon Capsule',
        2 => 'Titanium Bevel Block',
        3 => 'Obsidian Squircle Glass',
        4 => 'Solar Star Burst',
        5 => 'Matrix Hex Grid',
        6 => 'Glitch Neo Outline',
        7 => 'Quantum Pill Bar',
        8 => 'Vector Glass Bar',
        9 => 'Carbon LED Bar',
        10 => 'Subzero Glass Strip',
        11 => 'Onyx Tab Rail',
        12 => 'Prism Honey Outline',
        13 => 'Vapor Pebble Stagger',
        14 => 'Electric Circle Badge',
        15 => 'Digital Gloss Orbs',
        16 => 'Kinetic Dark Dock',
        17 => 'Aero White Tiles',
        18 => 'Nordic Social Cards',
        19 => 'Stealth Soft Row',
        _ => 'Hyper Dock Pro',
      },
      element: LockElement(
        type: ElementType.shortcutSet,
        shortcutStyle: ShortcutStyle.values[(i - 1) % ShortcutStyle.values.length],
        shortcutApps: 'camera,gallery,settings,music,browser,calculator',
        color: Colors.white,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEC4899),
          _ => const Color(0xFF38BDF8),
        },
        borderColor: Colors.white24,
        unlockIconScale: 0.65,
        unlockBackgroundOpacity: 0.85,
      ),
    ),
];

final piyushShortcutStyleSet = WidgetStyleSet(
  id: 'builtin-shortcuts-piyush',
  name: 'Shortcuts',
  user: 'piyush',
  styles: piyushShortcutStyles,
);

// ── Piyush KPV: Day Strip Styles (20 unique designs) ──────────────────────────

final piyushDayStripStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-daystrip-$i',
      name: switch (i) {
        1 => 'Cyber Neon Tube',
        2 => 'Titanium Segmented Bar',
        3 => 'Obsidian Glass Pills',
        4 => 'Solar Date Stack',
        5 => 'Matrix Bracket Mono',
        6 => 'Glitch Dot Indicator',
        7 => 'Quantum Neo-Brutal',
        8 => 'Vector Orbit Arc',
        9 => 'Carbon Circle Badges',
        10 => 'Subzero Underline Tabs',
        11 => 'Onyx Outline Capsules',
        12 => 'Prism Fade Carousel',
        13 => 'Vapor Calendar Tear',
        14 => 'Electric Soft Clay',
        15 => 'Digital Pulse Strip',
        16 => 'Kinetic Modern Tabs',
        17 => 'Aero Track Line',
        18 => 'Nordic Ice Badges',
        19 => 'Stealth Dark Strip',
        _ => 'Hyper Day Matrix',
      },
      element: LockElement(
        type: ElementType.dayStrip,
        height: 180,
        fontSize: 8.5,
        dayStripStyle: DayStripStyle.values[(i - 1) % DayStripStyle.values.length],
        color: Colors.white,
        strokeColor: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEC4899),
          _ => const Color(0xFF38BDF8),
        },
        colorSecondary: const Color(0x3300F0FF),
        borderColor: Colors.white24,
      ),
    ),
];

final piyushDayStripStyleSet = WidgetStyleSet(
  id: 'builtin-day-strip-piyush',
  name: 'Day Strip',
  user: 'piyush',
  styles: piyushDayStripStyles,
);

// ── Piyush KPV: Countdown Ticker Styles (20 unique designs) ───────────────────

final piyushTickerStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    () {
      final styleName = switch (i) {
        1 => 'Cyber Glow Line',
        2 => 'Titanium Ruler Ticks',
        3 => 'Obsidian Focus Lens',
        4 => 'Solar Odometer',
        5 => 'Matrix Pulse Wave',
        6 => 'Glitch Scan Beam',
        7 => 'Quantum Dial Arc',
        8 => 'Vector Progress Track',
        9 => 'Carbon Perspective Floor',
        10 => 'Subzero Neon Ring',
        11 => 'Onyx Digital Counter',
        12 => 'Prism Laser Beam',
        13 => 'Vaporwave Ticker',
        14 => 'Electric Grid Clock',
        15 => 'Digital Pulse Meter',
        16 => 'Kinetic Waveform',
        17 => 'Aero Gauge Ticker',
        18 => 'Nordic Frost Tick',
        19 => 'Stealth Dark Lens',
        _ => 'Hyper Velocity Ticker',
      };
      return WidgetStyle(
        id: 'piyush-ticker-$i',
        name: styleName,
        type: ElementType.countdownTicker,
        appearance: {
          ...WidgetStyle.capture(
            id: 'piyush-ticker-$i',
            name: styleName,
            element: LockElement(
              type: ElementType.countdownTicker,
              width: 1000,
              height: 160,
              fontSize: 8,
              tickerStyle: TickerStyle.values[(i - 1) % TickerStyle.values.length],
              color: Colors.white,
              strokeColor: switch (i % 6) {
                0 => const Color(0xFF00F0FF),
                1 => const Color(0xFF10B981),
                2 => const Color(0xFFF59E0B),
                3 => const Color(0xFF8B5CF6),
                4 => const Color(0xFFEC4899),
                _ => const Color(0xFF38BDF8),
              },
              colorSecondary: const Color(0x3300F0FF),
              borderColor: Colors.white24,
            ),
          ).appearance,
        }..remove('width'),
      );
    }(),
];

final piyushTickerStyleSet = WidgetStyleSet(
  id: 'builtin-ticker-piyush',
  name: 'Ticker',
  user: 'piyush',
  styles: piyushTickerStyles,
);

// ── Piyush KPV: Gauge Sets (20 unique designs) ────────────────────────────────

final piyushGaugeStyles = <WidgetStyle>[
  for (var i = 1; i <= 20; i++)
    WidgetStyle.capture(
      id: 'piyush-gauge-$i',
      name: switch (i) {
        1 => 'Cyber Open Arc',
        2 => 'Titanium Full Ring',
        3 => 'Obsidian Glass Disc',
        4 => 'Solar Tick Dial',
        5 => 'Matrix Segment Ring',
        6 => 'Glitch Neon Orbit',
        7 => 'Quantum Pie Fill',
        8 => 'Vector Half Dial',
        9 => 'Carbon Compass Rose',
        10 => 'Subzero Bold Bezel',
        11 => 'Onyx Gold Orbit',
        12 => 'Prism Laser Ring',
        13 => 'Vapor Synth Gauge',
        14 => 'Electric Lime Dial',
        15 => 'Digital Pulse Meter',
        16 => 'Kinetic Target Disc',
        17 => 'Aero Telemetry Bezel',
        18 => 'Nordic Frost Arc',
        19 => 'Stealth Dark Rose',
        _ => 'Hyper Multi Gauge',
      },
      element: LockElement(
        type: ElementType.gaugeSet,
        height: 260,
        fontSize: 9,
        gaugeStyle: GaugeStyle.values[(i - 1) % GaugeStyle.values.length],
        color: Colors.white,
        strokeColor: Colors.white70,
        colorSecondary: switch (i % 6) {
          0 => const Color(0xFF00F0FF),
          1 => const Color(0xFF10B981),
          2 => const Color(0xFFF59E0B),
          3 => const Color(0xFF8B5CF6),
          4 => const Color(0xFFEC4899),
          _ => const Color(0xFF38BDF8),
        },
        unlockAccent: const Color(0x4000F0FF),
        borderColor: Colors.white,
      ),
    ),
];

final piyushGaugeStyleSet = WidgetStyleSet(
  id: 'builtin-gauge-piyush',
  name: 'Gauges',
  user: 'piyush',
  styles: piyushGaugeStyles,
);
