import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';

// Suraj's weather and battery sets. Each is a handful of live text elements
// framed by geometry shapes. Positions (dx, dy) are lockscreen units from the
// centre of the 276.92 x 600 canvas; shape sizes are theme pixels, so the
// helpers below take lockscreen units and convert.

const _ratio = 2340 / 600;

/// Shapes a set draws carry this instanceId prefix, so applying another set
/// can tell them from shapes the designer added.
const weatherSetIdPrefix = 'wx';
const batterySetIdPrefix = 'bt';

const weatherSetElementTypes = <ElementType>{
  ElementType.weatherIconClock,
  ElementType.weatherTemp,
  ElementType.weatherDesc,
  ElementType.weatherCity,
  ElementType.weatherTemperatureRange,
  ElementType.weatherAqi,
  ElementType.weatherHumidity,
};

const batterySetElementTypes = <ElementType>{
  ElementType.batteryText,
  ElementType.batteryLevel,
};

/// Whether [e] belongs to a weather set (its text or its shapes).
bool isWeatherSetElement(LockElement e) =>
    weatherSetElementTypes.contains(e.type) ||
    (e.type.isShape && e.instanceId.startsWith(weatherSetIdPrefix));

/// Whether [e] belongs to a battery set (its text or its shapes).
bool isBatterySetElement(LockElement e) =>
    batterySetElementTypes.contains(e.type) ||
    ((e.type.isShape || e.type.isNormalText) &&
        e.instanceId.startsWith(batterySetIdPrefix));

class _Build {
  _Build(this.prefix, this.shift, [this.k = 1, this.fontK = 1.08]);
  final String prefix;
  final double shift;

  /// Uniform scale of a design drawn at full size; text shrinks a little less.
  final double k;
  final double fontK;
  final elements = <LockElement>[];
  var _n = 0;

  String get _id => '$prefix${++_n}';
  double _s(double v) => v * k;
  double _f(double size) => k == 1 ? size : math.max(7, size * k * fontK);

  void rect(
    double dx,
    double dy,
    double w,
    double h, {
    double r = 0,
    Color fill = const Color(0x00000000),
    Color line = const Color(0x00000000),
    double lineW = 0,
    double angle = 0,
  }) => elements.add(
    LockElement(
      type: ElementType.rectangleShape,
      instanceId: _id,
      dx: _s(dx),
      dy: _s(dy) + shift,
      width: _s(w) * _ratio,
      height: _s(h) * _ratio,
      radius: _s(r) * _ratio,
      color: line,
      colorSecondary: fill,
      shapeStrokeWidth: _s(lineW) * _ratio,
      angle: angle,
    ),
  );

  void disc(
    double dx,
    double dy,
    double d, {
    Color fill = const Color(0x00000000),
    Color line = const Color(0x00000000),
    double lineW = 0,
  }) => elements.add(
    LockElement(
      type: ElementType.circleShape,
      instanceId: _id,
      dx: _s(dx),
      dy: _s(dy) + shift,
      width: _s(d) * _ratio,
      height: _s(d) * _ratio,
      color: line,
      colorSecondary: fill,
      shapeStrokeWidth: _s(lineW) * _ratio,
    ),
  );

  /// A ring or part of one; [source] fills it live, none draws it whole.
  void arc(
    double dx,
    double dy,
    double d,
    double w, {
    required Color color,
    Color? track,
    double start = -90,
    double sweep = 360,
    ArcProgressSource source = ArcProgressSource.battery,
  }) => elements.add(
    LockElement(
      type: ElementType.arcShape,
      instanceId: _id,
      dx: _s(dx),
      dy: _s(dy) + shift,
      width: _s(d) * _ratio,
      height: _s(d) * _ratio,
      shapeStrokeWidth: _s(w) * _ratio,
      startAngle: start,
      sweepAngle: sweep,
      progressSource: source,
      color: color,
      colorSecondary: track ?? color.withValues(alpha: .22),
    ),
  );

  /// A pill that fills left to right with [source].
  void bar(
    double dx,
    double dy,
    double w,
    double h, {
    required Color color,
    Color? track,
    ArcProgressSource source = ArcProgressSource.battery,
  }) => elements.add(
    LockElement(
      type: ElementType.rectangleShape,
      instanceId: _id,
      dx: _s(dx),
      dy: _s(dy) + shift,
      width: _s(w) * _ratio,
      height: _s(h) * _ratio,
      radius: _s(h) / 2 * _ratio,
      shapeStrokeWidth: 0,
      progressSource: source,
      color: color,
      colorSecondary: track ?? color.withValues(alpha: .25),
    ),
  );

  void text(
    ElementType type,
    double dx,
    double dy,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w600,
    String instanceId = '',
  }) => elements.add(
    LockElement(
      type: type,
      instanceId: instanceId,
      dx: _s(dx),
      dy: _s(dy) + shift,
      fontSize: _f(size),
      fontWeight: weight,
      color: color,
    ),
  );

  void label(
    String value,
    double dx,
    double dy,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w600,
  }) => elements.add(
    LockElement(
      type: ElementType.normalText1,
      instanceId: _id,
      text: value,
      dx: _s(dx),
      dy: _s(dy) + shift,
      fontSize: _f(size),
      fontWeight: weight,
      color: color,
    ),
  );

  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    double stroke,
    Color color,
  ) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    elements.add(
      LockElement(
        type: ElementType.lineShape,
        instanceId: _id,
        dx: _s((x1 + x2) / 2),
        dy: _s((y1 + y2) / 2) + shift,
        width: _s(math.sqrt(dx * dx + dy * dy)) * _ratio,
        height: _s(stroke) * _ratio,
        shapeStrokeWidth: _s(stroke) * _ratio,
        color: color,
        angle: -math.atan2(dy, dx) * 180 / math.pi,
      ),
    );
  }

  void icon(double dx, double dy, double scale) => elements.add(
    LockElement(
      type: ElementType.weatherIconClock,
      dx: _s(dx),
      dy: _s(dy) + shift,
      scale: _s(scale),
    ),
  );
}

ClockSetPreset _weather(
  String slug,
  String name,
  Color background,
  void Function(_Build b) design,
) {
  final b = _Build(weatherSetIdPrefix, 40, .7);
  design(b);
  return ClockSetPreset(
    id: 'weather-set-suraj-$slug',
    name: name,
    user: 'suraj',
    background: background,
    elements: b.elements,
  );
}

ClockSetPreset _battery(
  String slug,
  String name,
  Color background,
  void Function(_Build b) design,
) {
  final b = _Build(batterySetIdPrefix, 140, .5, .85);
  design(b);
  return ClockSetPreset(
    id: 'battery-set-suraj-$slug',
    name: name,
    user: 'suraj',
    background: background,
    elements: b.elements,
  );
}

const _temp = ElementType.weatherTemp;
const _desc = ElementType.weatherDesc;
const _city = ElementType.weatherCity;
const _range = ElementType.weatherTemperatureRange;
const _aqi = ElementType.weatherAqi;
const _humid = ElementType.weatherHumidity;
const _pct = ElementType.batteryText;
const _white = Color(0xFFFFFFFF);

final surajWeatherSets = <ClockSetPreset>[
  _weather('sun-disc', 'Sun disc', const Color(0xFF1B2A4A), (b) {
    b.disc(
      0,
      0,
      104,
      fill: const Color(0x1FFFFFFF),
      line: const Color(0x55FFFFFF),
      lineW: 1.2,
    );
    b.icon(0, -8, 1.55);
    b.text(_temp, 0, 78, 30, _white, weight: FontWeight.w700);
    b.text(_desc, 0, 100, 11, const Color(0xE6FFFFFF));
    b.text(_city, 0, 116, 9, const Color(0xAAFFFFFF), weight: FontWeight.w500);
  }),
  _weather('glass-pill', 'Glass pill', const Color(0xFF30415C), (b) {
    b.rect(
      0,
      0,
      214,
      56,
      r: 28,
      fill: const Color(0x24FFFFFF),
      line: const Color(0x40FFFFFF),
      lineW: 1,
    );
    b.icon(-76, 0, 1);
    b.text(_temp, -6, -7, 24, _white, weight: FontWeight.w700);
    b.text(_desc, -6, 12, 9, const Color(0xCCFFFFFF));
    b.rect(46, 0, 1, 26, fill: const Color(0x40FFFFFF));
    b.text(_humid, 74, 0, 15, _white);
  }),
  _weather('stacked-mono', 'Stacked mono', const Color(0xFF111111), (b) {
    b.text(_desc, 0, -50, 11, const Color(0xCCFFFFFF), weight: FontWeight.w500);
    b.text(_temp, 0, 0, 66, _white, weight: FontWeight.w200);
    b.rect(0, 46, 120, 1.2, fill: const Color(0x80FFFFFF));
    b.text(_city, -46, 62, 10, _white, weight: FontWeight.w700);
    b.text(_range, 46, 62, 10, const Color(0xBBFFFFFF));
  }),
  _weather('thermometer', 'Thermometer', const Color(0xFF0E2A33), (b) {
    b.text(_temp, -58, -18, 40, _white, weight: FontWeight.w700);
    b.text(_desc, -58, 14, 11, const Color(0xCCFFFFFF));
    b.text(
      _range,
      62,
      -18,
      14,
      const Color(0xFFFFC857),
      weight: FontWeight.w700,
    );
    b.text(_humid, 62, 4, 13, const Color(0xFF7FDBFF));
    b.rect(0, 44, 200, 10, r: 5, fill: const Color(0x33FFFFFF));
    b.rect(-36, 44, 128, 10, r: 5, fill: const Color(0xFFFFC857));
    b.disc(28, 44, 18, fill: _white, line: const Color(0xFFFFC857), lineW: 2.5);
  }),
  _weather('ticket-card', 'Ticket card', const Color(0xFF3A2E24), (b) {
    b.rect(0, 0, 210, 90, r: 16, fill: const Color(0xFFFAF3E6));
    b.text(
      _temp,
      -56,
      -8,
      34,
      const Color(0xFF2B2118),
      weight: FontWeight.w800,
    );
    b.text(_desc, -56, 22, 10, const Color(0xFF8A7560));
    b.rect(8, 0, 1.2, 60, fill: const Color(0x33000000));
    b.text(
      _city,
      58,
      -18,
      11,
      const Color(0xFF2B2118),
      weight: FontWeight.w700,
    );
    b.text(_range, 58, 0, 10, const Color(0xFF8A7560));
    b.text(
      _humid,
      58,
      18,
      12,
      const Color(0xFFD2553A),
      weight: FontWeight.w700,
    );
  }),
  _weather('orbit', 'Orbit', const Color(0xFF14122E), (b) {
    b.arc(
      0,
      0,
      124,
      3,
      color: const Color(0xFFFFC857),
      start: -60,
      sweep: 300,
      source: ArcProgressSource.none,
    );
    b.arc(
      0,
      0,
      104,
      2,
      color: const Color(0x88FFFFFF),
      start: 120,
      sweep: 200,
      source: ArcProgressSource.none,
    );
    b.icon(0, -2, 1.25);
    b.text(_temp, 0, 76, 22, _white, weight: FontWeight.w700);
    b.text(_desc, 0, 96, 10, const Color(0xCCFFFFFF));
  }),
  _weather('sunset-banner', 'Sunset banner', const Color(0xFF1A1033), (b) {
    b.rect(0, 0, 214, 72, r: 20, fill: const Color(0xFF2A1B4D));
    b.disc(74, 0, 44, fill: const Color(0xFFFF8A4C));
    b.disc(74, 0, 62, line: const Color(0x66FFB86B), lineW: 1.5);
    b.text(_temp, -48, -9, 30, _white, weight: FontWeight.w800);
    b.text(_desc, -48, 17, 10, const Color(0xCCFFD9A8));
  }),
  _weather('compact-strip', 'Compact strip', const Color(0xFF1F2A3A), (b) {
    b.rect(0, 0, 222, 44, r: 22, fill: const Color(0x2EFFFFFF));
    b.icon(-86, 0, .75);
    b.text(_temp, -40, 0, 16, _white, weight: FontWeight.w700);
    b.rect(-8, 0, 1, 20, fill: const Color(0x55FFFFFF));
    b.text(_humid, 22, 0, 14, _white);
    b.rect(46, 0, 1, 20, fill: const Color(0x55FFFFFF));
    b.text(_aqi, 78, 0, 11, const Color(0xFFB9F27C));
  }),
  _weather('big-city', 'Big city', const Color(0xFF241B16), (b) {
    b.text(_city, 0, -48, 12, const Color(0xFFFF9F43), weight: FontWeight.w700);
    b.text(_temp, 0, 0, 78, _white, weight: FontWeight.w900);
    b.rect(0, 50, 46, 4, r: 2, fill: const Color(0xFFFF9F43));
    b.text(_desc, 0, 68, 12, const Color(0xCCFFFFFF), weight: FontWeight.w500);
  }),
  _weather('bubbles', 'Bubbles', const Color(0xFF12263A), (b) {
    b.disc(
      -20,
      0,
      86,
      fill: const Color(0x33FFFFFF),
      line: const Color(0x66FFFFFF),
      lineW: 1,
    );
    b.text(_temp, -20, -4, 26, _white, weight: FontWeight.w800);
    b.text(_desc, -20, 16, 9, const Color(0xCCFFFFFF));
    b.disc(44, -30, 46, fill: const Color(0xFF5CC8FF));
    b.text(
      _humid,
      44,
      -30,
      12,
      const Color(0xFF0B1B2B),
      weight: FontWeight.w700,
    );
    b.disc(44, 22, 46, fill: const Color(0xFFB9F27C));
    b.text(_aqi, 44, 22, 9.5, const Color(0xFF0B1B2B), weight: FontWeight.w700);
  }),
  _weather('neon-outline', 'Neon outline', const Color(0xFF0B0B1A), (b) {
    b.rect(0, 0, 222, 94, r: 26, line: const Color(0x334DF3FF), lineW: 5);
    b.rect(0, 0, 214, 86, r: 22, line: const Color(0xFF4DF3FF), lineW: 2);
    b.text(
      _temp,
      -42,
      -6,
      32,
      const Color(0xFF4DF3FF),
      weight: FontWeight.w300,
    );
    b.text(_desc, -42, 20, 10, const Color(0xAA4DF3FF));
    b.text(
      _humid,
      58,
      -12,
      16,
      const Color(0xFFFF4DDA),
      weight: FontWeight.w700,
    );
    b.text(_aqi, 58, 12, 10, const Color(0xFFFF4DDA));
  }),
  _weather('tile-grid', 'Tile grid', const Color(0xFF202638), (b) {
    const tile = Color(0x26FFFFFF);
    b.rect(-34, -34, 62, 62, r: 16, fill: tile);
    b.rect(34, -34, 62, 62, r: 16, fill: const Color(0xFFFFC857));
    b.rect(-34, 34, 62, 62, r: 16, fill: tile);
    b.rect(34, 34, 62, 62, r: 16, fill: tile);
    b.icon(-34, -34, .9);
    b.text(
      _temp,
      34,
      -34,
      17,
      const Color(0xFF2B2118),
      weight: FontWeight.w800,
    );
    b.text(_humid, -34, 34, 15, _white);
    b.text(_aqi, 34, 34, 10, const Color(0xFFB9F27C));
  }),
  _weather('horizon-line', 'Horizon line', const Color(0xFF0F1B2D), (b) {
    const amber = Color(0xFFFFC857);
    b.text(_temp, -46, -20, 46, _white, weight: FontWeight.w800);
    b.text(_desc, -46, 18, 10, const Color(0xCCFFFFFF));
    b.disc(70, -22, 22, fill: amber);
    b.disc(70, -22, 36, line: const Color(0x66FFC857), lineW: 1.2);
    b.line(-100, 36, 100, 36, 1, const Color(0x55FFFFFF));
    b.text(_city, -58, 50, 9, _white, weight: FontWeight.w700);
    b.text(_range, 58, 50, 9, const Color(0xBBFFFFFF));
  }),
  _weather('twin-pills', 'Twin pills', const Color(0xFF1D2B3A), (b) {
    const ink = Color(0xFF2B2118);
    b.rect(0, -26, 176, 40, r: 20, fill: const Color(0x2EFFFFFF));
    b.icon(-62, -26, .75);
    b.text(_temp, -6, -26, 22, _white, weight: FontWeight.w700);
    b.text(_desc, 52, -26, 9, const Color(0xCCFFFFFF));
    b.rect(0, 24, 176, 40, r: 20, fill: const Color(0xFFFFC857));
    b.text(_humid, -44, 24, 14, ink, weight: FontWeight.w800);
    b.text(_aqi, 44, 24, 11, ink, weight: FontWeight.w700);
  }),
  _weather('sky-arch', 'Sky arch', const Color(0xFF0E1A33), (b) {
    b.arc(
      0,
      18,
      150,
      6,
      color: const Color(0xFFFFC857),
      track: const Color(0x26FFFFFF),
      start: 180,
      sweep: 180,
      source: ArcProgressSource.none,
    );
    b.icon(0, -2, 1.1);
    b.text(_temp, 0, 42, 30, _white, weight: FontWeight.w800);
    b.text(_desc, 0, 68, 10, const Color(0xCCFFFFFF));
  }),
  _weather('postcard', 'Postcard', const Color(0xFF2A3B3A), (b) {
    const ink = Color(0xFF2B2118);
    b.rect(0, 0, 196, 104, r: 6, fill: const Color(0xFFF6EFDF));
    b.rect(0, 0, 188, 96, r: 4, line: const Color(0x552B2118), lineW: 1);
    b.rect(
      62,
      -16,
      50,
      58,
      r: 3,
      fill: const Color(0xFF2B2118),
      line: const Color(0xFFD2553A),
      lineW: 1.4,
    );
    b.icon(62, -16, .85);
    b.text(_temp, -34, -18, 38, ink, weight: FontWeight.w800);
    b.text(
      _city,
      -34,
      20,
      11,
      const Color(0xFFD2553A),
      weight: FontWeight.w700,
    );
    b.line(-92, 34, 20, 34, .8, const Color(0x332B2118));
    b.text(_range, 62, 30, 8, ink);
  }),
  _weather('side-tab', 'Side tab', const Color(0xFF16181F), (b) {
    b.rect(0, 0, 190, 76, r: 14, fill: const Color(0xFF242833));
    b.rect(-78, 0, 34, 76, r: 14, fill: const Color(0xFF7C83FF));
    b.icon(-78, 0, .7);
    b.text(_temp, -10, -12, 34, _white, weight: FontWeight.w800);
    b.text(_desc, -10, 18, 9, const Color(0xCCFFFFFF));
    b.text(_humid, 58, -12, 13, const Color(0xFF8EC5FF));
    b.text(_aqi, 58, 10, 10, const Color(0xFFB9F27C));
  }),
  _weather('dial-ring', 'Dial ring', const Color(0xFF101820), (b) {
    const cyan = Color(0xFF4DF3FF);
    b.arc(
      0,
      0,
      128,
      2,
      color: const Color(0x55FFFFFF),
      source: ArcProgressSource.none,
    );
    b.arc(
      0,
      0,
      128,
      6,
      color: cyan,
      track: const Color(0x00000000),
      start: -90,
      sweep: 220,
      source: ArcProgressSource.none,
    );
    b.text(_temp, 0, -8, 34, _white, weight: FontWeight.w300);
    b.text(_desc, 0, 18, 9, const Color(0xCCFFFFFF));
    b.text(_city, 0, 34, 8, cyan, weight: FontWeight.w700);
  }),
  _weather('sticky-note', 'Sticky note', const Color(0xFF2B2B33), (b) {
    const ink = Color(0xFF3B3320);
    b.rect(4, 4, 150, 112, r: 4, fill: const Color(0x55000000));
    b.rect(0, 0, 150, 112, r: 4, fill: const Color(0xFFFFE066));
    b.disc(0, -48, 10, fill: const Color(0xFFD2553A));
    b.text(_temp, 0, -14, 42, ink, weight: FontWeight.w800);
    b.text(_desc, 0, 20, 11, ink, weight: FontWeight.w600);
    b.line(-50, 34, 50, 34, .8, const Color(0x443B3320));
    b.text(_city, 0, 46, 9, ink, weight: FontWeight.w700);
  }),
  _weather('slim-column', 'Slim column', const Color(0xFF0A0A0A), (b) {
    b.icon(0, -54, 1.1);
    b.text(_temp, 0, -6, 48, _white, weight: FontWeight.w300);
    b.rect(0, 28, 26, 2, fill: const Color(0xFFFF9F43));
    b.text(_desc, 0, 44, 10, const Color(0xCCFFFFFF));
    b.text(_city, 0, 60, 8.5, const Color(0x99FFFFFF));
  }),
  _weather('capsule-stats', 'Capsule stats', const Color(0xFF1B1030), (b) {
    b.rect(0, -30, 180, 44, r: 22, fill: const Color(0xFF2E1F52));
    b.icon(-64, -30, .8);
    b.text(_temp, -8, -30, 24, _white, weight: FontWeight.w700);
    b.text(_desc, 54, -30, 9, const Color(0xCCD9C8FF));
    b.rect(-46, 22, 84, 30, r: 15, fill: const Color(0x33B9A1FF));
    b.text(_humid, -46, 22, 12, const Color(0xFFD9C8FF));
    b.rect(46, 22, 84, 30, r: 15, fill: const Color(0x33B9F27C));
    b.text(_aqi, 46, 22, 10, const Color(0xFFB9F27C));
  }),
  _weather('radar-ping', 'Radar ping', const Color(0xFF04140F), (b) {
    const green = Color(0xFF39FF88);
    b.disc(0, 0, 132, line: const Color(0x4439FF88), lineW: 1);
    b.disc(0, 0, 90, line: const Color(0x3339FF88), lineW: 1);
    b.disc(0, 0, 48, fill: const Color(0x2239FF88), line: green, lineW: 1);
    b.line(-66, 0, 66, 0, .8, const Color(0x3339FF88));
    b.line(0, -66, 0, 66, .8, const Color(0x3339FF88));
    b.text(_temp, 0, 0, 17, green, weight: FontWeight.w700);
    b.text(_city, 0, -78, 8.5, green, weight: FontWeight.w700);
    b.text(_desc, 0, 78, 9, const Color(0xCC39FF88));
  }),
];

final surajBatterySets = <ClockSetPreset>[
  _battery('twin-rings', 'Twin rings', const Color(0xFF0E1A2B), (b) {
    b.arc(0, 0, 120, 9, color: const Color(0xFF4DF3A8));
    b.arc(
      0,
      0,
      92,
      9,
      color: const Color(0xFFFFC857),
      source: ArcProgressSource.steps,
    );
    b.text(_pct, 0, 0, 20, _white, weight: FontWeight.w800);
  }),
  _battery('half-gauge', 'Half gauge', const Color(0xFF2B1620), (b) {
    b.arc(
      0,
      37,
      150,
      10,
      color: const Color(0xFFFF6B6B),
      track: const Color(0x33FFFFFF),
      start: 180,
      sweep: 180,
    );
    b.text(_pct, 0, 18, 26, _white, weight: FontWeight.w800);
  }),
  _battery('pill-meter', 'Pill meter', const Color(0xFF10231F), (b) {
    b.text(_pct, 0, -16, 30, _white, weight: FontWeight.w800);
    b.bar(
      0,
      18,
      200,
      20,
      color: const Color(0xFF7CFFB2),
      track: const Color(0x30FFFFFF),
    );
  }),
  _battery('battery-glyph', 'Battery glyph', const Color(0xFF1A1A24), (b) {
    b.rect(0, 0, 120, 56, r: 14, line: _white, lineW: 2.5);
    b.rect(66, 0, 8, 22, r: 4, fill: _white);
    b.bar(
      0,
      0,
      108,
      44,
      color: const Color(0xFF7CFFB2),
      track: const Color(0x1AFFFFFF),
    );
    b.text(_pct, 0, 48, 14, const Color(0xE6FFFFFF), weight: FontWeight.w700);
  }),
  _battery('speedometer', 'Speedometer', const Color(0xFF1E1410), (b) {
    b.arc(
      0,
      0,
      140,
      9,
      color: const Color(0xFFFF9F43),
      track: const Color(0x2EFFFFFF),
      start: 135,
      sweep: 270,
    );
    b.arc(
      0,
      0,
      112,
      2,
      color: const Color(0x55FFFFFF),
      start: 135,
      sweep: 270,
      source: ArcProgressSource.none,
    );
    b.text(_pct, 0, -2, 30, _white, weight: FontWeight.w800);
  }),
  _battery('dot-orbit', 'Dot orbit', const Color(0xFF17142B), (b) {
    b.arc(0, 0, 112, 3, color: _white, track: const Color(0x30FFFFFF));
    b.disc(0, 0, 78, fill: const Color(0x26FFFFFF));
    for (final (x, y) in const [
      (0.0, -56.0),
      (56.0, 0.0),
      (0.0, 56.0),
      (-56.0, 0.0),
    ]) {
      b.disc(x, y, 6, fill: const Color(0xCCFFFFFF));
    }
    b.text(_pct, 0, 0, 22, _white, weight: FontWeight.w700);
  }),
  _battery('brackets', 'Brackets', const Color(0xFF14152B), (b) {
    b.arc(
      0,
      0,
      130,
      6,
      color: const Color(0xFF8E7DFF),
      track: const Color(0x26FFFFFF),
      start: 120,
      sweep: 120,
    );
    b.arc(
      0,
      0,
      130,
      6,
      color: const Color(0xFFFF7AC8),
      track: const Color(0x26FFFFFF),
      start: -60,
      sweep: 120,
    );
    b.text(_pct, 0, 0, 28, _white, weight: FontWeight.w800);
  }),
  _battery('big-number', 'Big number', const Color(0xFF111111), (b) {
    b.text(_pct, 0, -8, 64, _white, weight: FontWeight.w900);
    b.bar(0, 40, 140, 5, color: _white, track: const Color(0x40FFFFFF));
  }),
  _battery('thick-donut', 'Thick donut', const Color(0xFF1E1633), (b) {
    b.arc(
      0,
      0,
      124,
      34,
      color: const Color(0xFFFF5A8A),
      track: const Color(0x26FFFFFF),
    );
    b.disc(0, 0, 70, fill: const Color(0xFF1E1633));
    b.text(_pct, 0, 0, 18, _white, weight: FontWeight.w800);
  }),
  _battery('activity-rings', 'Activity rings', const Color(0xFF000000), (b) {
    b.arc(0, 0, 132, 10, color: const Color(0xFFFF375F));
    b.arc(
      0,
      0,
      108,
      10,
      color: const Color(0xFFA8FF3E),
      source: ArcProgressSource.steps,
    );
    b.arc(
      0,
      0,
      84,
      10,
      color: const Color(0xFF2DD4FF),
      source: ArcProgressSource.hour,
    );
    b.text(_pct, 0, 0, 15, _white, weight: FontWeight.w800);
  }),
  _battery('stack-bars', 'Stack bars', const Color(0xFF111A24), (b) {
    b.text(_pct, 0, -52, 16, _white, weight: FontWeight.w800);
    b.bar(0, -22, 180, 8, color: const Color(0xFF7CFFB2));
    b.bar(
      0,
      0,
      180,
      8,
      color: const Color(0xFFFFC857),
      source: ArcProgressSource.steps,
    );
    b.bar(
      0,
      22,
      180,
      8,
      color: const Color(0xFF8EC5FF),
      source: ArcProgressSource.hour,
    );
  }),
  _battery('glass-card', 'Glass card', const Color(0xFF2A3345), (b) {
    b.rect(
      0,
      0,
      206,
      64,
      r: 22,
      fill: const Color(0x26FFFFFF),
      line: const Color(0x40FFFFFF),
      lineW: 1,
    );
    b.arc(-70, 0, 46, 6, color: _white, track: const Color(0x40FFFFFF));
    b.text(_pct, 22, -9, 22, _white, weight: FontWeight.w800);
    b.bar(22, 14, 104, 6, color: const Color(0xFF7CFFB2));
  }),
  _battery('ruler-bar', 'Ruler bar', const Color(0xFF0F1A22), (b) {
    const mint = Color(0xFF7CFFB2);
    b.text(_pct, 0, -26, 28, _white, weight: FontWeight.w800);
    b.bar(0, 8, 180, 14, color: mint, track: const Color(0x2EFFFFFF));
    for (var i = 0; i <= 10; i++) {
      b.line(-90.0 + i * 18, 24, -90.0 + i * 18, i.isEven ? 34 : 30, 1, mint);
    }
  }),
  _battery('phone-outline', 'Phone outline', const Color(0xFF1B1B26), (b) {
    b.rect(0, 0, 66, 120, r: 14, line: _white, lineW: 2.5);
    b.rect(0, -48, 20, 3, r: 1.5, fill: const Color(0x99FFFFFF));
    b.text(_pct, 0, -6, 18, _white, weight: FontWeight.w800);
    b.bar(
      0,
      30,
      44,
      6,
      color: const Color(0xFFFFC857),
      track: const Color(0x33FFFFFF),
    );
  }),
  _battery('dual-half', 'Dual half', const Color(0xFF14102B), (b) {
    b.arc(
      0,
      0,
      124,
      8,
      color: const Color(0xFFFF7AC8),
      track: const Color(0x26FFFFFF),
      start: 180,
      sweep: 180,
    );
    b.arc(
      0,
      0,
      124,
      8,
      color: const Color(0xFF7DD3FC),
      track: const Color(0x26FFFFFF),
      start: 0,
      sweep: 180,
      source: ArcProgressSource.steps,
    );
    b.text(_pct, 0, 0, 24, _white, weight: FontWeight.w800);
  }),
  _battery('bolt-badge', 'Bolt badge', const Color(0xFF1A1426), (b) {
    const yellow = Color(0xFFFFD60A);
    b.arc(0, -14, 108, 6, color: yellow, track: const Color(0x26FFFFFF));
    b.line(5, -40, -10, -12, 4, yellow);
    b.line(-10, -12, 8, -12, 4, yellow);
    b.line(8, -12, -6, 16, 4, yellow);
    b.text(_pct, 0, 68, 22, _white, weight: FontWeight.w800);
  }),
  _battery('hairline-ring', 'Hairline ring', const Color(0xFF0A0A0A), (b) {
    b.arc(0, 0, 132, 1.6, color: _white, track: const Color(0x33FFFFFF));
    b.text(_pct, 0, -4, 30, _white, weight: FontWeight.w200);
    b.label('BATTERY', 0, 24, 8, const Color(0x99FFFFFF));
  }),
  _battery('capsule-meter', 'Capsule meter', const Color(0xFF10201C), (b) {
    const mint = Color(0xFF5CE6B0);
    b.rect(-14, 0, 156, 46, r: 23, line: const Color(0x66FFFFFF), lineW: 1.5);
    b.bar(-14, 0, 144, 34, color: mint, track: const Color(0x1AFFFFFF));
    b.disc(82, 0, 44, fill: _white);
    b.text(_pct, 82, 0, 12, const Color(0xFF10201C), weight: FontWeight.w800);
  }),
  _battery('solar-disc', 'Solar disc', const Color(0xFF241408), (b) {
    b.arc(0, 0, 126, 5, color: const Color(0xFFFF9F43));
    b.disc(0, 0, 92, fill: const Color(0xFFFFE9C8));
    b.text(_pct, 0, 0, 22, const Color(0xFF3B2210), weight: FontWeight.w900);
  }),
  _battery('tab-meter', 'Tab meter', const Color(0xFF1B2230), (b) {
    b.rect(0, 0, 170, 62, r: 12, fill: const Color(0xFF2A3447));
    b.rect(-72, 0, 26, 62, r: 12, fill: const Color(0xFF6C7BFF));
    b.label('BATT', -14, -18, 8, const Color(0xAAFFFFFF));
    b.text(_pct, -14, 4, 20, _white, weight: FontWeight.w800);
    b.bar(
      50,
      0,
      56,
      6,
      color: const Color(0xFF6C7BFF),
      track: const Color(0x33FFFFFF),
    );
  }),
  _battery('gap-dial', 'Gap dial', const Color(0xFF1C0F1E), (b) {
    const pink = Color(0xFFFF4DDA);
    b.arc(
      0,
      0,
      116,
      9,
      color: pink,
      track: const Color(0x2EFFFFFF),
      start: 150,
      sweep: 240,
    );
    b.text(_pct, 0, -6, 26, _white, weight: FontWeight.w800);
    b.label('CHARGE', 0, 16, 8, pink);
  }),
  _battery('charge-heart', 'Charge heart', const Color(0xFF2B1220), (b) {
    const rose = Color(0xFFFF6B8F);
    b.arc(0, 0, 118, 6, color: rose, track: const Color(0x33FFFFFF));
    _heart(b, 0, -6, 34, rose);
    b.text(_pct, 0, 26, 14, _white, weight: FontWeight.w800);
  }),
];

ClockSetPreset _annapurnaBattery(
  String slug,
  String name,
  Color background,
  void Function(_Build builder) design,
) {
  final builder = _Build('$batterySetIdPrefix-annapurna-$slug-', 140);
  design(builder);
  return ClockSetPreset(
    id: 'battery-set-annapurna-$slug',
    name: name,
    user: 'annapurna',
    background: background,
    elements: builder.elements,
  );
}

void _phoneOutline(
  _Build builder,
  double x,
  double y,
  double size,
  Color color,
) {
  builder.rect(
    x,
    y,
    size * .58,
    size,
    r: size * .12,
    line: color,
    lineW: size * .075,
  );
  builder.line(
    x - size * .09,
    y - size * .34,
    x + size * .09,
    y - size * .34,
    size * .055,
    color,
  );
  builder.disc(x, y + size * .34, size * .07, fill: color);
}

void _heart(_Build builder, double x, double y, double size, Color color) {
  builder.rect(
    x,
    y + size * .12,
    size * .57,
    size * .57,
    fill: color,
    angle: 45,
  );
  builder.disc(x - size * .2, y - size * .12, size * .58, fill: color);
  builder.disc(x + size * .2, y - size * .12, size * .58, fill: color);
}

final annapurnaBatterySets = <ClockSetPreset>[
  _annapurnaBattery('my-phone', 'My Phone', const Color(0xFFF9FAF9), (builder) {
    const mint = Color(0xFF78C9B6);
    const ink = Color(0xFF20252F);
    builder.rect(0, 0, 200, 88, r: 44, fill: const Color(0xFFE9ECEB));
    builder.arc(-62, 0, 55, 6, color: mint, track: const Color(0xFFB7DFD4));
    _phoneOutline(builder, -62, 0, 25, mint);
    builder.label('My Phone', 31, -17, 16, ink, weight: FontWeight.w800);
    builder.text(_pct, 31, 16, 25, ink, weight: FontWeight.w900);
  }),
  _annapurnaBattery('green-badge', 'Battery badge', const Color(0xFFF6F4ED), (
    builder,
  ) {
    const white = Color(0xFFF4FFF6);
    builder.rect(
      0,
      0,
      112,
      174,
      r: 26,
      fill: const Color(0xFF9EDFA8),
      line: const Color(0xFF3F5E43),
      lineW: 3.5,
    );
    builder.arc(0, -44, 58, 5, color: white, track: const Color(0x88F4FFF6));
    _phoneOutline(builder, 0, -44, 31, white);
    builder.line(-3, -48, 2, -48, 1.8, white);
    builder.line(2, -48, -2, -41, 1.8, white);
    builder.line(-2, -41, 3, -41, 1.8, white);
    builder.label('Battery', 0, 13, 17, white, weight: FontWeight.w800);
    builder.text(_pct, 0, 53, 26, white, weight: FontWeight.w800);
  }),
  _annapurnaBattery('electric-type', 'electric', const Color(0xFFB78D70), (
    builder,
  ) {
    const outline = Color(0xFF96735F);
    const paper = Color(0xFFF4DFC8);
    for (final offset in const [
      Offset(-1, -1),
      Offset(1, -1),
      Offset(-1, 1),
      Offset(1, 1),
    ]) {
      builder.label(
        'electric:',
        -40 + offset.dx,
        offset.dy + 1,
        24,
        outline,
        weight: FontWeight.w800,
      );
      builder.text(
        _pct,
        36 + offset.dx,
        offset.dy + 1,
        24,
        outline,
        weight: FontWeight.w800,
        instanceId: builder._id,
      );
    }
    for (final offset in const [
      Offset(-.7, 0),
      Offset(.7, 0),
      Offset(0, -.7),
      Offset(0, .7),
    ]) {
      builder.label(
        'electric:',
        -40 + offset.dx,
        offset.dy,
        24,
        paper,
        weight: FontWeight.w800,
      );
      builder.text(
        _pct,
        36 + offset.dx,
        offset.dy,
        24,
        paper,
        weight: FontWeight.w800,
        instanceId: builder._id,
      );
    }
    builder.label(
      'electric:',
      -40,
      0,
      24,
      const Color(0xFFC29B80),
      weight: FontWeight.w800,
    );
    builder.text(
      _pct,
      36,
      0,
      24,
      const Color(0xFFC29B80),
      weight: FontWeight.w800,
    );
  }),
  _annapurnaBattery('happy-cell', 'Happy battery', const Color(0xFF8F9DA8), (
    builder,
  ) {
    const white = Color(0xFFF8FBF7);
    const ink = Color(0xFF8F9DA8);
    builder.rect(0, 0, 68, 160, r: 10, line: white, lineW: 3);
    builder.rect(0, -84, 22, 8, r: 2, line: white, lineW: 2.5);
    for (final x in [-22.5, -7.5, 7.5, 22.5]) {
      builder.rect(x, -40, 8, 39, r: 1.5, fill: white);
    }
    builder.text(_pct, 0, -1, 16, white, weight: FontWeight.w500);
    builder.disc(0, 43, 36, fill: white);
    builder.disc(-7, 38, 4, fill: ink);
    builder.disc(7, 38, 4, fill: ink);
    builder.arc(
      0,
      43,
      21,
      2.5,
      color: ink,
      track: const Color(0x00000000),
      start: 20,
      sweep: 140,
      source: ArcProgressSource.none,
    );
  }),
  _annapurnaBattery(
    'pastel-capsules',
    'Gluttony value',
    const Color(0xFFFFFFFF),
    (builder) {
      const ink = Color(0xFF252A29);
      builder.rect(
        0,
        -19,
        112,
        38,
        r: 16,
        fill: const Color(0xFFFFFFFF),
        line: ink,
        lineW: 3,
      );
      const shades = [
        Color(0xFFA8D4DE),
        Color(0xFFEAB19D),
        Color(0xFFEACF81),
        Color(0xFFF0C3AC),
        Color(0xFF91B5A5),
      ];
      for (final (index, shade) in shades.indexed) {
        builder.rect(-40 + index * 20, -19, 11, 25, r: 5.5, fill: shade);
      }
      builder.label(
        'Gluttony value',
        -38,
        38,
        20,
        ink,
        weight: FontWeight.w600,
      );
      builder.text(_pct, 96, 38, 20, ink, weight: FontWeight.w600);
    },
  ),
  _annapurnaBattery('flower-cell', 'Flower battery', const Color(0xFFFFFCF6), (
    builder,
  ) {
    const rose = Color(0xFFC38E85);
    builder.rect(
      0,
      -17,
      126,
      40,
      r: 13,
      fill: const Color(0xFFFFFCF6),
      line: rose,
      lineW: 2.5,
    );
    builder.rect(66, -17, 4, 13, r: 2, fill: rose);
    for (final x in [-44.0, -15.0, 15.0, 44.0]) {
      for (var petal = 0; petal < 5; petal++) {
        final angle = -math.pi / 2 + petal * 2 * math.pi / 5;
        builder.disc(
          x + 6 * math.cos(angle),
          -17 + 6 * math.sin(angle),
          4.5,
          fill: rose,
        );
      }
      builder.disc(x, -17, 3, fill: const Color(0xFFE6B7A5));
    }
    builder.text(_pct, 0, 36, 25, rose, weight: FontWeight.w400);
  }),
  _annapurnaBattery('heart-ribbon', 'Heart ribbon', const Color(0xFFD6805D), (
    builder,
  ) {
    const white = Color(0xFFFFF8E8);
    builder.rect(0, 0, 244, 44, r: 22, line: white, lineW: 2.5);
    final points = [
      for (var vertex = 0; vertex < 10; vertex++)
        Offset(
          -93 +
              (vertex.isEven ? 12 : 5.5) *
                  math.cos(-math.pi / 2 + vertex * math.pi / 5),
          (vertex.isEven ? 12 : 5.5) *
              math.sin(-math.pi / 2 + vertex * math.pi / 5),
        ),
    ];
    for (var vertex = 0; vertex < points.length; vertex++) {
      final start = points[vertex];
      final end = points[(vertex + 1) % points.length];
      builder.line(start.dx, start.dy, end.dx, end.dy, 2, white);
    }
    builder.text(_pct, -53, 0, 15, white, weight: FontWeight.w500);
    for (final x in [-10.0, 13.0, 36.0, 59.0, 82.0, 105.0]) {
      _heart(builder, x, 0, 13, white);
    }
  }),
];
