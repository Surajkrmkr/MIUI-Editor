import 'package:flutter/material.dart';
import 'package:theme_core/theme_core.dart' show IconTexture;

import '../../core/utils/local_fonts.dart';
import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';

// Suraj's clock sets, all set in the faces from his local fonts folder. Clock
// text is 35px at scale 1; these faces are tall and narrow, so a scale of 2 to
// 3 already gives a digit pair 50 to 70 units tall.

const _fontDir = '/Users/surajkrmkr/Storage/Xiaomi Contract/THEMES/fonts';

/// Digit height varies by face; these keep one scale looking the same size.
const _fontFit = {'ROTHEFIGHT.otf': .45, 'SixCaps.ttf': .8};

String _lf(String file) => LocalFonts.storageKey('$_fontDir/$file');

LockElement _clk(
  ElementType type,
  String file,
  double scale,
  Color color, {
  double dx = 0,
  double dy = 0,
  Color? to,
  double angle = 0,
  bool short = false,
  double stroke = 0,
  Color? strokeColor,
  bool down = false,
  bool diagonal = false,
  IconTexture texture = IconTexture.none,
  double textureOpacity = .55,
  bool glass = false,
}) => LockElement(
  type: type,
  dx: dx,
  dy: dy,
  angle: angle,
  isShort: short,
  scale: scale * (_fontFit[file] ?? 1),
  font: _lf(file),
  color: color,
  colorSecondary: to ?? color,
  gradStartAlign: down
      ? Alignment.topCenter
      : diagonal
      ? Alignment.topLeft
      : Alignment.centerLeft,
  gradEndAlign: down
      ? Alignment.bottomCenter
      : diagonal
      ? Alignment.bottomRight
      : Alignment.centerRight,
  strokeWidth: stroke,
  strokeColor: strokeColor ?? const Color(0x00000000),
  surfaceTexture: texture,
  textureScale: 1.3,
  textureOpacity: textureOpacity,
  isWallpaperGlass: glass,
  glassEdgeLight: glass,
);

LockElement _txt(
  String pattern,
  double size,
  Color color, {
  double dx = 0,
  double dy = 0,
}) => LockElement(
  type: ElementType.dateTimeText1,
  dx: dx,
  dy: dy,
  text: pattern,
  fontSize: size,
  color: color,
);

ClockSetPreset _set(
  String slug,
  String name,
  Color background,
  List<LockElement> elements,
) => ClockSetPreset(
  id: 'clock-set-suraj-$slug',
  name: name,
  user: 'suraj',
  background: background,
  elements: elements,
);

const _hour = ElementType.hourClock;
const _min = ElementType.minClock;
const _sec = ElementType.secClock;
const _dot = ElementType.dotClock;
const _week = ElementType.weekClock;
const _month = ElementType.monthClock;
const _date = ElementType.dateClock;
const _ampm = ElementType.amPmClock;
const _white = Colors.white;

final surajClockSets = <ClockSetPreset>[
  _set('halftone-slab', 'Barber slab', const Color(0xFF14161A), [
    _txt('EEEE  /  MMM d', 10, const Color(0xCCFFFFFF), dy: -222),
    _clk(_hour, 'Barber.ttf', 2.3, _white, dy: -150),
    _clk(
      _min,
      'Barber.ttf',
      2.3,
      const Color(0xFFFF8A3D),
      dy: -88,
      texture: IconTexture.halftone,
      textureOpacity: .65,
    ),
  ]),
  _set('vertical-spine', 'Vertical spine', const Color(0xFFEFE8DA), [
    _clk(
      _hour,
      'Biscora.ttf',
      2.1,
      const Color(0xFF2B2118),
      dx: -80,
      dy: -150,
      angle: 90,
    ),
    _clk(
      _min,
      'Biscora.ttf',
      2.1,
      const Color(0xFFD2553A),
      dx: -80,
      dy: -100,
      angle: 90,
    ),
    _clk(
      _week,
      'Wakers.ttf',
      1.7,
      const Color(0xFF2B2118),
      dx: 36,
      dy: -168,
      short: true,
    ),
    _txt('MMMM d', 10, const Color(0xFF8A7560), dx: 36, dy: -138),
  ]),
  _set('outline-duo', 'Outline duo', const Color(0xFF140B2E), [
    _clk(
      _hour,
      'Degolan.otf',
      2.2,
      const Color(0x14FFFFFF),
      to: const Color(0x00FFFFFF),
      dy: -170,
      stroke: .7,
      strokeColor: const Color(0xFFB9A1FF),
    ),
    _clk(
      _min,
      'Degolan.otf',
      2.2,
      const Color(0xFFFF7AC8),
      to: const Color(0xFFB45CFF),
      dy: -104,
      down: true,
    ),
    _txt('yyyy  /  MM  /  dd', 9.5, const Color(0xAAFFFFFF), dy: -56),
  ]),
  _set('meridian-serif', 'Meridian', const Color(0xFF0F2A2A), [
    _clk(_hour, 'Moubaru.ttf', 1.9, const Color(0xFFF4E9CF), dx: -52, dy: -150),
    _clk(_dot, 'Moubaru.ttf', 1.9, const Color(0xFF7FE0C0), dy: -152),
    _clk(_min, 'Moubaru.ttf', 1.9, const Color(0xFF7FE0C0), dx: 52, dy: -150),
    _clk(_week, 'Moubaru.ttf', .9, const Color(0xFFF4E9CF), dy: -102),
    _clk(
      _month,
      'Moubaru.ttf',
      .75,
      const Color(0xAAF4E9CF),
      dx: -26,
      dy: -70,
      short: true,
    ),
    _clk(_date, 'Moubaru.ttf', .75, const Color(0xAAF4E9CF), dx: 26, dy: -70),
  ]),
  _set('terminal-mono', 'Terminal', const Color(0xFF0A0F0A), [
    _clk(_hour, 'Repetic.ttf', 2.4, const Color(0xFF39FF88), dx: -40, dy: -165),
    _clk(_min, 'Repetic.ttf', 2.4, _white, dx: -40, dy: -100),
    _clk(_sec, 'Repetic.ttf', 1.3, const Color(0x8039FF88), dx: -40, dy: -54),
    _txt('yyyy-MM-dd  EEE', 9, const Color(0xFF39FF88), dx: -40, dy: -26),
  ]),
  _set('neon-stagger', 'Neon stagger', const Color(0xFF0B0014), [
    _clk(
      _hour,
      'Crusher.ttf',
      2.8,
      const Color(0x33FF2BD6),
      to: const Color(0x11FF2BD6),
      dx: -50,
      dy: -172,
      stroke: .6,
      strokeColor: const Color(0xFFFF4FD8),
    ),
    _clk(
      _min,
      'Crusher.ttf',
      2.8,
      const Color(0x3300E5FF),
      to: const Color(0x1100E5FF),
      dx: 50,
      dy: -84,
      stroke: .6,
      strokeColor: const Color(0xFF00E5FF),
    ),
    _txt('EEE  /  MMM d', 9.5, const Color(0xFFFF4FD8), dx: -50, dy: -122),
  ]),
  _set('date-first', 'Date first', const Color(0xFF1A1A2E), [
    _clk(_week, 'Zingende.otf', 1.0, _white, dy: -222, short: true),
    _clk(_date, 'Zingende.otf', 2.0, const Color(0xFFFFD60A), dy: -168),
    _clk(_month, 'Zingende.otf', 1.0, _white, dy: -114, short: true),
    _clk(_hour, 'Region.ttf', 1.2, const Color(0xAAFFFFFF), dx: -26, dy: -72),
    _clk(_min, 'Region.ttf', 1.2, const Color(0xFFFFD60A), dx: 26, dy: -72),
  ]),
  _set('liquid-pair', 'Liquid glass pair', const Color(0xFF3A5A8C), [
    _clk(
      _hour,
      'Zingende.otf',
      2.3,
      _white,
      dx: -50,
      dy: -162,
      down: true,
      glass: true,
    ),
    _clk(
      _min,
      'Zingende.otf',
      2.3,
      _white,
      dx: 50,
      dy: -92,
      down: true,
      glass: true,
    ),
    _txt('EEEE', 10, const Color(0xCCFFFFFF), dx: -50, dy: -114),
  ]),
  _set('sunrise-gradient', 'Sunrise gradient', const Color(0xFF1C1033), [
    _clk(
      _hour,
      'Harmera.ttf',
      2.4,
      const Color(0xFFFFC371),
      to: const Color(0xFFFF5F6D),
      dx: -34,
      dy: -150,
      diagonal: true,
    ),
    _clk(
      _min,
      'Harmera.ttf',
      2.4,
      const Color(0xFF7B5CFF),
      to: const Color(0xFF00E5FF),
      dx: 34,
      dy: -150,
      diagonal: true,
    ),
    _txt('EEEE   /   MMM d', 9.5, const Color(0xCCFFFFFF), dy: -106),
  ]),
  _set('striped-block', 'Striped block', const Color(0xFFFFE9D6), [
    _clk(
      _hour,
      'Mosport.ttf',
      2.6,
      const Color(0xFF1B2A6B),
      dy: -150,
      texture: IconTexture.stripes,
    ),
    _clk(_min, 'Mosport.ttf', 2.6, const Color(0xFFFF5A5F), dy: -84),
    _txt('MM / dd  /  EEE', 9, const Color(0xFF1B2A6B), dy: -34),
  ]),
  _set('wakers-tower', 'Wakers tower', const Color(0xFF101418), [
    _txt('EEEE', 10, const Color(0xCCFFFFFF), dy: -220),
    _clk(_hour, 'Wakers.ttf', 2.6, _white, dy: -158),
    _clk(_min, 'Wakers.ttf', 2.6, const Color(0xFF4DD6C1), dy: -92),
    _clk(_sec, 'Wakers.ttf', 1.1, const Color(0x994DD6C1), dy: -44),
  ]),
  _set('luckies-colon', 'Luckies colon', const Color(0xFF2A1B14), [
    _clk(_hour, 'Luckies.ttf', 3.2, const Color(0xFFF6E7D3), dx: -36, dy: -150),
    _clk(_dot, 'Luckies.ttf', 3.2, const Color(0xFFFF8A3D), dy: -152),
    _clk(_min, 'Luckies.ttf', 3.2, const Color(0xFFFF8A3D), dx: 36, dy: -150),
    _txt('EEEE  /  d MMM', 9, const Color(0x99F6E7D3), dy: -102),
  ]),
  _set('outplay-stagger', 'Outplay stagger', const Color(0xFF0D1B2A), [
    _clk(_hour, 'Outplay.otf', 3.0, _white, dx: -34, dy: -172),
    _clk(_min, 'Outplay.otf', 3.0, const Color(0xFF7DD3FC), dx: 34, dy: -106),
    _txt('EEEE', 10, const Color(0xCCFFFFFF), dx: -34, dy: -126),
    _txt('MMM d', 10, const Color(0xFF7DD3FC), dx: 34, dy: -162),
  ]),
  _set('calendar-card', 'Calendar card', const Color(0xFFF4EFE4), [
    _clk(_week, 'Further.otf', 1.2, const Color(0xFFB33A2E), dy: -224),
    _clk(_date, 'Further.otf', 3.0, const Color(0xFF1F1B16), dy: -162),
    _clk(_month, 'Further.otf', 1.2, const Color(0xFFB33A2E), dy: -108),
    _clk(_hour, 'Further.otf', 1.1, const Color(0xFF1F1B16), dx: -22, dy: -70),
    _clk(_min, 'Further.otf', 1.1, const Color(0xFFB33A2E), dx: 22, dy: -70),
  ]),
  _set('editorial-caps', 'Editorial caps', const Color(0xFFF3EDE0), [
    _clk(_hour, 'SixCaps.ttf', 2.6, const Color(0xFF14110F), dy: -160),
    _clk(_min, 'SixCaps.ttf', 2.6, const Color(0xFFC8372D), dy: -92),
    _txt('EEEE, MMMM d', 13, const Color(0xFF14110F), dy: -40),
  ]),
  _set('fight-night', 'Fight night', const Color(0xFF0A0A0A), [
    _clk(_hour, 'ROTHEFIGHT.otf', 2.6, _white, dy: -160),
    _clk(_min, 'ROTHEFIGHT.otf', 2.6, const Color(0xFFE63946), dy: -84),
    _txt('EEEE  /  MMM d', 9.5, const Color(0xAAFFFFFF), dy: -34),
  ]),
  _set('moubaru-pop', 'Moubaru pop', const Color(0xFF2D1B4E), [
    _clk(_hour, 'Moubaru.ttf', 2.0, const Color(0xFFFFE066), dy: -162),
    _clk(
      _min,
      'Moubaru.ttf',
      2.0,
      const Color(0xFFFF7AC8),
      to: const Color(0xFFB45CFF),
      dy: -100,
      down: true,
    ),
    _clk(_week, 'Moubaru.ttf', .9, const Color(0xCCFFFFFF), dy: -54),
    _txt('MMM d', 10, const Color(0x99FFFFFF), dy: -32),
  ]),
  _set('swinger-slant', 'Swinger slant', const Color(0xFF073B4C), [
    _clk(
      _hour,
      'Swinger.ttf',
      3.0,
      const Color(0xFFFFD166),
      dx: -36,
      dy: -152,
      angle: 8,
    ),
    _clk(_min, 'Swinger.ttf', 3.0, _white, dx: 36, dy: -146, angle: 8),
    _txt('EEEE  /  d MMM', 9.5, const Color(0xFF06D6A0), dy: -98),
  ]),
  _set('mostang-hairline', 'Hairline', const Color(0xFF0B0B0B), [
    _clk(_hour, 'Mostang.ttf', 3.0, _white, dx: -40, dy: -150),
    _clk(_dot, 'Mostang.ttf', 3.0, const Color(0x99FFFFFF), dy: -152),
    _clk(_min, 'Mostang.ttf', 3.0, _white, dx: 40, dy: -150),
    _clk(_date, 'Mostang.ttf', 1.3, const Color(0xCCFFFFFF), dy: -100),
  ]),
  _set('region-block', 'Region block', const Color(0xFF0A1F2B), [
    _clk(
      _hour,
      'Region.ttf',
      2.8,
      const Color(0xFF4DF3FF),
      to: const Color(0xFF2F6BFF),
      dx: -28,
      dy: -150,
      down: true,
    ),
    _clk(
      _min,
      'Region.ttf',
      2.8,
      const Color(0xFF2F6BFF),
      to: const Color(0xFF7C4DFF),
      dx: 28,
      dy: -150,
      down: true,
    ),
    _clk(_week, 'Region.ttf', 1.0, _white, dy: -106, short: true),
    _clk(
      _month,
      'Region.ttf',
      .9,
      const Color(0xAAFFFFFF),
      dx: -22,
      dy: -76,
      short: true,
    ),
    _clk(_date, 'Region.ttf', .9, const Color(0xAAFFFFFF), dx: 22, dy: -76),
  ]),
  _set('biscora-ampm', 'Biscora ampm', const Color(0xFF1E1B2E), [
    _clk(_hour, 'Biscora.ttf', 2.4, const Color(0xFFF8F1E0), dx: -46, dy: -150),
    _clk(_min, 'Biscora.ttf', 2.4, const Color(0xFFFF8FAB), dx: 46, dy: -150),
    _clk(_ampm, 'Biscora.ttf', 1.0, const Color(0xFFFF8FAB), dy: -102),
    _txt('EEEE, MMM d', 10, const Color(0xCCFFFFFF), dy: -78),
  ]),
  _set('two-face', 'Two-face', const Color(0xFF1F2A44), [
    _clk(_hour, 'Barber.ttf', 2.4, const Color(0xFFFFC857), dy: -160),
    _clk(_min, 'Region.ttf', 2.4, _white, dy: -94),
    _txt('EEEE', 11, const Color(0xCCFFFFFF), dy: -48),
  ]),
];
