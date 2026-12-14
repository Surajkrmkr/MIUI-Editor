import 'package:flutter/material.dart';
import 'package:theme_core/theme_core.dart' show ClockMaterial, IconTexture;

import '../../core/utils/local_fonts.dart';
import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';

// Suraj's clock sets, set in the faces from his local fonts folder. Each is a
// tight lockup: digits are normalised to one height (24 units per scale) so
// rows and columns can be placed from the numbers below rather than by eye.

const _fontDir = '/Users/surajkrmkr/Storage/Xiaomi Contract/THEMES/fonts';

/// Digit height / em, per face.
const _digitEm = {
  'Degolan.otf': .77,
  'Further.otf': .70,
  'Moubaru.ttf': .72,
  'ROTHEFIGHT.otf': 1.58,
  'SixCaps.ttf': .88,
  'Zingende.otf': .77,
};

/// Width of a two-digit pair / em, per face.
const _pairEm = {
  'Barber.ttf': .52,
  'Biscora.ttf': .52,
  'Crusher.ttf': .32,
  'Degolan.otf': .50,
  'Further.otf': .32,
  'Harmera.ttf': .38,
  'Luckies.ttf': .28,
  'Mosport.ttf': .32,
  'Mostang.ttf': .36,
  'Moubaru.ttf': .60,
  'Outplay.otf': .26,
  'ROTHEFIGHT.otf': .90,
  'Region.ttf': .38,
  'Repetic.ttf': .28,
  'SixCaps.ttf': .40,
  'Swinger.ttf': .28,
  'Wakers.ttf': .30,
  'Zingende.otf': .74,
};

/// How far the digits sit above the middle of their line box, / em.
const _liftEm = {
  'Moubaru.ttf': -.055,
  'Degolan.otf': .11,
  'Zingende.otf': 0.0,
  'SixCaps.ttf': -.025,
  'ROTHEFIGHT.otf': -.095,
};

double _fit(String file) => .69 / (_digitEm[file] ?? .69);
double _em(String file, double s) => 35 * s * _fit(file);
double _hgt(double s) => 24.15 * s;
double _wid(String file, double s) => (_pairEm[file] ?? .4) * _em(file, s);

/// Glyph centres (dy) of hour over minute, centred on [c].
(double, double) _rows(double c, double s, double gap) {
  final d = (_hgt(s) + gap) / 2;
  return (c - d, c + d);
}

/// Glyph centres (dx) of hour beside minute, [gap] apart.
(double, double) _cols(String file, double s, double gap) {
  final d = (_wid(file, s) + gap) / 2;
  return (-d, d);
}

double _top(double c, double s, double gap) => c - _hgt(s) - gap / 2;
double _bottom(double c, double s, double gap) => c + _hgt(s) + gap / 2;

String _lf(String file) => LocalFonts.storageKey('$_fontDir/$file');

/// A clock text whose digits are centred on [dy].
LockElement _clk(
  ElementType type,
  String file,
  double scale,
  Color color, {
  double dx = 0,
  double dy = 0,
  Color? to,
  bool short = false,
  double stroke = 0,
  Color? strokeColor,
  bool down = false,
  bool diagonal = false,
  IconTexture texture = IconTexture.none,
  double textureOpacity = .55,
  bool glass = false,
  double glassBlur = 14,
  double glassTint = .22,
  double glassRim = .8,
  ClockMaterial material = ClockMaterial.none,
  String recipe = '',
}) => LockElement(
  type: type,
  dx: dx,
  dy: dy + (_liftEm[file] ?? .09) * _em(file, scale),
  isShort: short,
  scale: scale * _fit(file),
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
  glassBlur: glassBlur,
  glassTint: glassTint,
  glassRim: glassRim,
  clockMaterial: material,
  materialRecipe: recipe,
);

/// Date text draws in a face from the font-api folder.
const _dateFontDir = '/Users/surajkrmkr/Github/font-api/fonts';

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
  font: LocalFonts.storageKey('$_dateFontDir/Eurostile.ttf'),
);

ClockSetPreset _set(
  String slug,
  String name,
  Color background,
  List<LockElement> Function() build,
) => ClockSetPreset(
  id: 'clock-set-suraj-$slug',
  name: name,
  user: 'suraj',
  background: background,
  elements: build(),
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

final _baseClockSets = <ClockSetPreset>[
  _set('halftone-slab', 'Barber slab', const Color(0xFF14161A), () {
    const f = 'Barber.ttf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _txt(
        'EEEE  /  MMM d',
        10,
        const Color(0xCCFFFFFF),
        dy: _top(c, s, 3) - 12,
      ),
      _clk(_hour, f, s, _white, dy: h),
      _clk(
        _min,
        f,
        s,
        const Color(0xFFFF8A3D),
        dy: m,
        texture: IconTexture.halftone,
        textureOpacity: .65,
      ),
    ];
  }),
  _set('biscora-ampm', 'Biscora ampm', const Color(0xFFF1E9DA), () {
    const f = 'Biscora.ttf', s = 2.8, c = -150.0;
    final (hx, mx) = _cols(f, s, 8);
    return [
      _clk(_hour, f, s, const Color(0xFF2B2118), dx: hx, dy: c),
      _clk(_min, f, s, const Color(0xFFD2553A), dx: mx, dy: c),
      _clk(
        _ampm,
        f,
        .9,
        const Color(0xFFD2553A),
        dx: mx + _wid(f, s) / 2 + 14,
        dy: c + _hgt(s) / 2 - _hgt(.9) / 2,
      ),
      _txt(
        'EEEE, MMM d',
        10,
        const Color(0xFF8A7560),
        dy: c + _hgt(s) / 2 + 14,
      ),
    ];
  }),
  _set('outline-duo', 'Outline duo', const Color(0xFF140B2E), () {
    const f = 'Degolan.otf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 2);
    return [
      _clk(
        _hour,
        f,
        s,
        const Color(0xFFB9A1FF),
        to: const Color(0xFF6E4BD6),
        dy: h,
      ),
      _clk(
        _min,
        f,
        s,
        const Color(0xFFFF7AC8),
        to: const Color(0xFFB45CFF),
        dy: m,
        down: true,
      ),
      _txt(
        'yyyy  /  MM  /  dd',
        9.5,
        const Color(0xAAFFFFFF),
        dy: _bottom(c, s, 2) + 13,
      ),
    ];
  }),
  _set('meridian-serif', 'Meridian', const Color(0xFF0F2A2A), () {
    const f = 'Moubaru.ttf', s = 2.2, c = -150.0;
    final dx = _wid(f, s) / 2 + 9;
    const cream = Color(0xFFF4E9CF), mint = Color(0xFF7FE0C0);
    return [
      _clk(_hour, f, s, cream, dx: -dx, dy: c),
      _clk(_dot, f, s, mint, dy: c),
      _clk(_min, f, s, mint, dx: dx, dy: c),
      _clk(_week, f, .95, cream, dy: c + _hgt(s) / 2 + 17),
      _clk(
        _month,
        f,
        .8,
        const Color(0xAAF4E9CF),
        dx: -22,
        dy: c + _hgt(s) / 2 + 44,
        short: true,
      ),
      _clk(
        _date,
        f,
        .8,
        const Color(0xAAF4E9CF),
        dx: 22,
        dy: c + _hgt(s) / 2 + 44,
      ),
    ];
  }),
  _set('terminal-mono', 'Terminal', const Color(0xFF0A0F0A), () {
    const f = 'Repetic.ttf', s = 2.6, c = -140.0;
    const green = Color(0xFF39FF88);
    final (h, m) = _rows(c, s, 2);
    final secY = _bottom(c, s, 2) + 4 + _hgt(1) / 2;
    return [
      _clk(_hour, f, s, green, dy: h),
      _clk(_min, f, s, _white, dy: m),
      _clk(_sec, f, 1.0, const Color(0x8039FF88), dy: secY),
      _txt('yyyy-MM-dd  EEE', 9, green, dy: secY + 24),
    ];
  }),
  _set('neon-duo', 'Neon duo', const Color(0xFF0B0014), () {
    const f = 'Crusher.ttf', s = 2.8, c = -140.0;
    const pink = Color(0xFFFF4FD8), cyan = Color(0xFF00E5FF);
    final (h, m) = _rows(c, s, 4);
    return [
      _clk(_hour, f, s, pink, to: const Color(0xFFFF2BD6), dy: h),
      _clk(_min, f, s, cyan, to: const Color(0xFF00B8D4), dy: m),
      _txt('EEE  /  MMM d', 9.5, pink, dy: _bottom(c, s, 4) + 13),
    ];
  }),
  _set('date-first', 'Date first', const Color(0xFF1A1A2E), () {
    const f = 'Zingende.otf', s = 2.4, c = -150.0;
    const yellow = Color(0xFFFFD60A);
    final side = _hgt(s) / 2 + _hgt(1) / 2 + 9;
    final tY = c + side + _hgt(1) / 2 + 8 + _hgt(1.2) / 2;
    final tx = _wid('Region.ttf', 1.2) / 2 + 4;
    return [
      _clk(_week, f, 1.0, _white, dy: c - side, short: true),
      _clk(_date, f, s, yellow, dy: c),
      _clk(_month, f, 1.0, _white, dy: c + side, short: true),
      _clk(_hour, 'Region.ttf', 1.2, const Color(0xAAFFFFFF), dx: -tx, dy: tY),
      _clk(_min, 'Region.ttf', 1.2, yellow, dx: tx, dy: tY),
    ];
  }),
  _set('liquid-pair', 'Liquid glass pair', const Color(0xFF3A5A8C), () {
    const f = 'Zingende.otf', s = 2.4, c = -140.0;
    final (h, m) = _rows(c, s, 2);
    return [
      _clk(_hour, f, s, _white, dy: h, down: true, glass: true),
      _clk(_min, f, s, _white, dy: m, down: true, glass: true),
      _txt('EEEE', 10, const Color(0xCCFFFFFF), dy: _bottom(c, s, 2) + 13),
    ];
  }),
  _set('sunrise-gradient', 'Sunrise gradient', const Color(0xFF1C1033), () {
    const f = 'Harmera.ttf', s = 3.0, c = -150.0;
    final (hx, mx) = _cols(f, s, 6);
    return [
      _clk(
        _hour,
        f,
        s,
        const Color(0xFFFFC371),
        to: const Color(0xFFFF5F6D),
        dx: hx,
        dy: c,
        diagonal: true,
      ),
      _clk(
        _min,
        f,
        s,
        const Color(0xFF7B5CFF),
        to: const Color(0xFF00E5FF),
        dx: mx,
        dy: c,
        diagonal: true,
      ),
      _txt(
        'EEEE   /   MMM d',
        9.5,
        const Color(0xCCFFFFFF),
        dy: c + _hgt(s) / 2 + 13,
      ),
    ];
  }),
  _set('striped-block', 'Striped block', const Color(0xFFFFE9D6), () {
    const f = 'Mosport.ttf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(
        _hour,
        f,
        s,
        const Color(0xFF1B2A6B),
        dy: h,
        texture: IconTexture.stripes,
      ),
      _clk(_min, f, s, const Color(0xFFFF5A5F), dy: m),
      _txt(
        'MM / dd  /  EEE',
        9,
        const Color(0xFF1B2A6B),
        dy: _bottom(c, s, 3) + 13,
      ),
    ];
  }),
  _set('wakers-tower', 'Wakers tower', const Color(0xFF101418), () {
    const f = 'Wakers.ttf', s = 2.4, c = -140.0;
    const teal = Color(0xFF4DD6C1);
    final (h, m) = _rows(c, s, 3);
    return [
      _txt('EEEE', 10, const Color(0xCCFFFFFF), dy: _top(c, s, 3) - 12),
      _clk(_hour, f, s, _white, dy: h),
      _clk(_min, f, s, teal, dy: m),
      _clk(
        _sec,
        f,
        1.0,
        const Color(0x994DD6C1),
        dy: _bottom(c, s, 3) + 4 + _hgt(1) / 2,
      ),
    ];
  }),
  _set('luckies-colon', 'Luckies colon', const Color(0xFF2A1B14), () {
    const f = 'Luckies.ttf', s = 3.2, c = -150.0;
    final dx = _wid(f, s) / 2 + 8;
    const orange = Color(0xFFFF8A3D);
    return [
      _clk(_hour, f, s, const Color(0xFFF6E7D3), dx: -dx, dy: c),
      _clk(_dot, f, s, orange, dy: c),
      _clk(_min, f, s, orange, dx: dx, dy: c),
      _txt(
        'EEEE  /  d MMM',
        9,
        const Color(0x99F6E7D3),
        dy: c + _hgt(s) / 2 + 13,
      ),
    ];
  }),
  _set('outplay-split', 'Outplay split', const Color(0xFF0D1B2A), () {
    const f = 'Outplay.otf', s = 3.2, c = -150.0;
    const sky = Color(0xFF7DD3FC);
    final (hx, mx) = _cols(f, s, 6);
    return [
      _clk(_hour, f, s, _white, dx: hx, dy: c),
      _clk(_min, f, s, sky, dx: mx, dy: c),
      _txt('EEEE  d MMM', 9.5, sky, dy: c + _hgt(s) / 2 + 13),
    ];
  }),
  _set('calendar-card', 'Calendar card', const Color(0xFFF4EFE4), () {
    const f = 'Further.otf', s = 2.8, c = -150.0;
    const red = Color(0xFFB33A2E), ink = Color(0xFF1F1B16);
    final tY = c + _hgt(s) / 2 + 8 + _hgt(1.3) / 2;
    final tx = _wid(f, 1.3) / 2 + 4;
    return [
      _clk(_date, f, s, ink, dx: -22, dy: c),
      _txt('EEE', 10, red, dx: 26, dy: c - 11),
      _txt('MMM', 10, ink, dx: 26, dy: c + 11),
      _clk(_hour, f, 1.3, ink, dx: -tx, dy: tY),
      _clk(_min, f, 1.3, red, dx: tx, dy: tY),
    ];
  }),
  _set('editorial-caps', 'Editorial caps', const Color(0xFFF3EDE0), () {
    const f = 'SixCaps.ttf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(_hour, f, s, const Color(0xFF14110F), dy: h),
      _clk(_min, f, s, const Color(0xFFC8372D), dy: m),
      _txt(
        'EEEE, MMMM d',
        12,
        const Color(0xFF14110F),
        dy: _bottom(c, s, 3) + 14,
      ),
    ];
  }),
  _set('fight-night', 'Fight night', const Color(0xFF0A0A0A), () {
    const f = 'ROTHEFIGHT.otf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(_hour, f, s, _white, dy: h),
      _clk(_min, f, s, const Color(0xFFE63946), dy: m),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xAAFFFFFF),
        dy: _bottom(c, s, 3) + 13,
      ),
    ];
  }),
  _set('moubaru-pop', 'Moubaru pop', const Color(0xFF2D1B4E), () {
    const f = 'Moubaru.ttf', s = 2.2, c = -145.0;
    final (h, m) = _rows(c, s, 3);
    final wY = _bottom(c, s, 3) + 6 + _hgt(.85) / 2;
    return [
      _clk(_hour, f, s, const Color(0xFFFFE066), dy: h),
      _clk(
        _min,
        f,
        s,
        const Color(0xFFFF7AC8),
        to: const Color(0xFFB45CFF),
        dy: m,
        down: true,
      ),
      _clk(_week, f, .85, const Color(0xCCFFFFFF), dy: wY),
      _txt('MMM d', 10, const Color(0x99FFFFFF), dy: wY + 20),
    ];
  }),
  _set('swinger-line', 'Swinger line', const Color(0xFF073B4C), () {
    const f = 'Swinger.ttf', s = 3.0, c = -150.0;
    final (hx, mx) = _cols(f, s, 6);
    return [
      _clk(_hour, f, s, const Color(0xFFFFD166), dx: hx, dy: c),
      _clk(_min, f, s, _white, dx: mx, dy: c),
      _txt(
        'EEEE  /  d MMM',
        9.5,
        const Color(0xFF06D6A0),
        dy: c + _hgt(s) / 2 + 13,
      ),
    ];
  }),
  _set('mostang-hairline', 'Hairline', const Color(0xFF0B0B0B), () {
    const f = 'Mostang.ttf', s = 3.2, c = -150.0;
    final dx = _wid(f, s) / 2 + 9;
    return [
      _clk(_hour, f, s, _white, dx: -dx, dy: c),
      _clk(_dot, f, s, const Color(0x99FFFFFF), dy: c),
      _clk(_min, f, s, _white, dx: dx, dy: c),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0x99FFFFFF),
        dy: c + _hgt(s) / 2 + 13,
      ),
    ];
  }),
  _set('region-block', 'Region block', const Color(0xFF0A1F2B), () {
    const f = 'Region.ttf', s = 2.8, c = -150.0;
    final (hx, mx) = _cols(f, s, 6);
    return [
      _clk(
        _hour,
        f,
        s,
        const Color(0xFF4DF3FF),
        to: const Color(0xFF2F6BFF),
        dx: hx,
        dy: c,
        down: true,
      ),
      _clk(
        _min,
        f,
        s,
        const Color(0xFF2F6BFF),
        to: const Color(0xFF7C4DFF),
        dx: mx,
        dy: c,
        down: true,
      ),
      _txt(
        'EEE    MMM    dd',
        10,
        const Color(0xAAFFFFFF),
        dy: c + _hgt(s) / 2 + 13,
      ),
    ];
  }),
  _set('two-face', 'Two-face', const Color(0xFF1F2A44), () {
    const s = 2.8, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(_hour, 'Barber.ttf', s, const Color(0xFFFFC857), dy: h),
      _clk(_min, 'Region.ttf', s, _white, dy: m),
      _txt('EEEE', 10, const Color(0xCCFFFFFF), dy: _bottom(c, s, 3) + 13),
    ];
  }),
  _set('big-hour', 'Big hour', const Color(0xFF1E1B2E), () {
    const f = 'Biscora.ttf', big = 3.4, small = 1.5, c = -150.0;
    const pink = Color(0xFFFF8FAB);
    final total = _wid(f, big) + 6 + _wid(f, small);
    final hx = -total / 2 + _wid(f, big) / 2;
    final mx = total / 2 - _wid(f, small) / 2;
    final mY = c + _hgt(big) / 2 - _hgt(small) / 2;
    return [
      _clk(_hour, f, big, const Color(0xFFF8F1E0), dx: hx, dy: c),
      _clk(_min, f, small, pink, dx: mx, dy: mY),
      _clk(
        _ampm,
        f,
        .8,
        pink,
        dx: mx,
        dy: mY - _hgt(small) / 2 - 4 - _hgt(.8) / 2,
      ),
      _txt(
        'EEEE, MMM d',
        10,
        const Color(0xCCFFFFFF),
        dy: c + _hgt(big) / 2 + 13,
      ),
    ];
  }),
  _set('gold-foil', 'Gold foil', const Color(0xFF0E1424), () {
    const f = 'Zingende.otf', s = 2.4, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(_hour, f, s, _white, dy: h, material: ClockMaterial.gold),
      _clk(_min, f, s, _white, dy: m, material: ClockMaterial.gold),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFFE8C877),
        dy: _bottom(c, s, 3) + 13,
      ),
    ];
  }),
  _set('felt-plush', 'Felt plush', const Color(0xFFF3D9E2), () {
    const f = 'Barber.ttf', s = 2.7, c = -140.0;
    final (h, m) = _rows(c, s, 4);
    return [
      _clk(_hour, f, s, _white, dy: h, material: ClockMaterial.felt),
      _clk(_min, f, s, _white, dy: m, material: ClockMaterial.felt),
      _txt(
        'EEEE, MMM d',
        10,
        const Color(0xFF8A4B62),
        dy: _bottom(c, s, 4) + 13,
      ),
    ];
  }),
  _set('embroidery', 'Embroidery', const Color(0xFFE9E1D0), () {
    const f = 'Biscora.ttf', s = 2.9, c = -150.0;
    final dx = _wid(f, s) / 2 + 10;
    return [
      _clk(_hour, f, s, _white, dx: -dx, dy: c, material: ClockMaterial.stitch),
      _clk(_dot, f, s, _white, dy: c, material: ClockMaterial.stitch),
      _clk(_min, f, s, _white, dx: dx, dy: c, material: ClockMaterial.stitch),
      _txt(
        'EEEE  /  d MMM',
        9.5,
        const Color(0xFF5A4636),
        dy: c + _hgt(s) / 2 + 14,
      ),
    ];
  }),
  _set('comic-pop', 'Comic pop', const Color(0xFFFFE066), () {
    const f = 'Region.ttf', s = 2.8, c = -140.0;
    final (h, m) = _rows(c, s, 5);
    return [
      _clk(_hour, f, s, _white, dy: h, material: ClockMaterial.comic),
      _clk(_min, f, s, _white, dy: m, material: ClockMaterial.comic),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFF1B1B2F),
        dy: _bottom(c, s, 5) + 20,
      ),
    ];
  }),
  _set('crayon-kraft', 'Crayon kraft', const Color(0xFFD9C3A0), () {
    const f = 'Swinger.ttf', s = 3.0, c = -150.0;
    final (hx, mx) = _cols(f, s, 8);
    return [
      _clk(_hour, f, s, _white, dx: hx, dy: c, material: ClockMaterial.crayon),
      _clk(_min, f, s, _white, dx: mx, dy: c, material: ClockMaterial.crayon),
      _txt(
        'EEEE  /  d MMM',
        9.5,
        const Color(0xFF4A3A2A),
        dy: c + _hgt(s) / 2 + 15,
      ),
    ];
  }),
  _set('retro-poster', 'Retro poster', const Color(0xFFF2E6C9), () {
    const f = 'Degolan.otf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 4);
    return [
      _clk(_hour, f, s, _white, dy: h, material: ClockMaterial.retro),
      _clk(_min, f, s, _white, dy: m, material: ClockMaterial.retro),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFF3B2A1E),
        dy: _bottom(c, s, 4) + 26,
      ),
    ];
  }),
  _set('watercolor', 'Watercolor wash', const Color(0xFFF7F3EA), () {
    const f = 'Mosport.ttf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 4);
    return [
      _clk(
        _hour,
        f,
        s,
        _white,
        dy: h,
        material: ClockMaterial.custom,
        recipe: 'watercolor/rough/shadow/none/2E7DD7,9AD0F5,16324F,E8416B',
      ),
      _clk(
        _min,
        f,
        s,
        _white,
        dy: m,
        material: ClockMaterial.custom,
        recipe: 'watercolor/rough/shadow/none/E8416B,F7A8B8,5A1A2B,2E7DD7',
      ),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFF16324F),
        dy: _bottom(c, s, 4) + 14,
      ),
    ];
  }),
  _set('neon-bevel', 'Neon bevel', const Color(0xFF0A0A1A), () {
    const f = 'Outplay.otf', s = 3.2, c = -150.0;
    final (hx, mx) = _cols(f, s, 8);
    return [
      _clk(
        _hour,
        f,
        s,
        _white,
        dx: hx,
        dy: c,
        material: ClockMaterial.custom,
        recipe: 'gradient/double/glow/bevel/FF4DDA,7C4DFF,FFFFFF,FF4DDA',
      ),
      _clk(
        _min,
        f,
        s,
        _white,
        dx: mx,
        dy: c,
        material: ClockMaterial.custom,
        recipe: 'gradient/double/glow/bevel/4DF3FF,2F6BFF,FFFFFF,4DF3FF',
      ),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFF4DF3FF),
        dy: c + _hgt(s) / 2 + 15,
      ),
    ];
  }),
  _set('glass-tube', 'Glass tube', const Color(0xFF2F4B7A), () {
    const f = 'Luckies.ttf', s = 3.2, c = -150.0;
    final dx = _wid(f, s) / 2 + 9;
    return [
      _clk(
        _hour,
        f,
        s,
        _white,
        dx: -dx,
        dy: c,
        down: true,
        glass: true,
        glassBlur: 18,
        glassTint: .3,
        glassRim: 1.2,
      ),
      _clk(
        _dot,
        f,
        s,
        _white,
        dy: c,
        down: true,
        glass: true,
        glassBlur: 18,
        glassTint: .3,
        glassRim: 1.2,
      ),
      _clk(
        _min,
        f,
        s,
        _white,
        dx: dx,
        dy: c,
        down: true,
        glass: true,
        glassBlur: 18,
        glassTint: .3,
        glassRim: 1.2,
      ),
      _txt(
        'EEEE  /  d MMM',
        9.5,
        const Color(0xCCFFFFFF),
        dy: c + _hgt(s) / 2 + 14,
      ),
    ];
  }),
  _set('glass-foil', 'Glass and foil', const Color(0xFF1B2540), () {
    const f = 'Barber.ttf', s = 2.6, c = -140.0;
    final (h, m) = _rows(c, s, 3);
    return [
      _clk(_hour, f, s, _white, dy: h, down: true, glass: true),
      _clk(_min, f, s, _white, dy: m, material: ClockMaterial.gold),
      _txt(
        'EEEE  /  MMM d',
        9.5,
        const Color(0xFFE8C877),
        dy: _bottom(c, s, 3) + 13,
      ),
    ];
  }),
];

const _clockTypes = {_hour, _min, _sec, _dot, _week, _month, _date, _ampm};

/// Every clock texture in turn, so each one shows on Suraj's faces.
final _textureCycle = [
  for (final t in IconTexture.values)
    if (t != IconTexture.none) t,
];

ClockSetPreset _textured(ClockSetPreset set, int index) {
  final texture = _textureCycle[index % _textureCycle.length];
  return ClockSetPreset(
    id: set.id,
    name: set.name,
    user: set.user,
    background: set.background,
    elements: [
      for (final e in set.elements)
        if (_clockTypes.contains(e.type) &&
            e.surfaceTexture == IconTexture.none)
          e.copyWith(
            surfaceTexture: texture,
            textureScale: 1.3,
            textureOpacity: .55,
          )
        else
          e,
    ],
  );
}

final surajClockSets = [
  for (final (i, set) in _baseClockSets.indexed) _textured(set, i),
];
