/// Material clocks: paints a glyph shape as gold foil, embroidery, crayon,
/// comic 3D, felt or a retro poster. Pure Dart, so the app, the CLI and tests
/// share it.
///
/// All sizes are in pixels of a 1662 px wide screen (the lockscreen drawn at
/// twice its exported size). Paint at that size and scale the result down.
library;

import 'dart:math';
import 'dart:typed_data';

import 'element_enums.dart';

/// How the face of a custom material is filled.
enum MaterialTexture {
  flat, gradient, cel, watercolor, ink, gouache, riso, carved, stripes, //
  tiles, crackle, dots,
}

/// What runs around the shape.
enum MaterialEdge { none, outline, double, sticker, rough }

/// What the shape casts or stands on.
enum MaterialDepth { flat, shadow, offset, extrude, long, glow }

/// Decoration drawn on the face.
enum MaterialDetail { none, inline, stitches, beads, gloss, bevel }

/// A material mixed from parts, so a new art style needs no new code.
///
/// Written as `texture/edge/depth/detail/fill,second,line,shade`, for example
/// `watercolor/rough/shadow/none/2E7DD7,9AD0F5,16324F,E8416B`.
class MaterialRecipe {
  const MaterialRecipe({
    this.texture = MaterialTexture.gradient,
    this.edge = MaterialEdge.outline,
    this.depth = MaterialDepth.shadow,
    this.detail = MaterialDetail.none,
    this.fill = 0xFFD23F,
    this.second = 0xFF8A1F,
    this.line = 0x16203A,
    this.shade = 0xE8416B,
  });

  /// Missing or unreadable parts keep their defaults.
  factory MaterialRecipe.parse(String text) {
    const base = MaterialRecipe();
    final parts = text.split('/');
    String part(int i) => i < parts.length ? parts[i].trim() : '';
    final colors = part(4).split(',');
    int color(int i, int fallback) =>
        (i < colors.length
            ? int.tryParse(colors[i].trim().replaceFirst('#', ''), radix: 16)
            : null) ??
        fallback;
    return MaterialRecipe(
      texture: MaterialTexture.values.asNameMap()[part(0)] ?? base.texture,
      edge: MaterialEdge.values.asNameMap()[part(1)] ?? base.edge,
      depth: MaterialDepth.values.asNameMap()[part(2)] ?? base.depth,
      detail: MaterialDetail.values.asNameMap()[part(3)] ?? base.detail,
      fill: color(0, base.fill),
      second: color(1, base.second),
      line: color(2, base.line),
      shade: color(3, base.shade),
    );
  }

  final MaterialTexture texture;
  final MaterialEdge edge;
  final MaterialDepth depth;
  final MaterialDetail detail;

  /// 0xRRGGBB: the face, its second colour, edge lines and depth.
  final int fill, second, line, shade;

  MaterialRecipe copyWith({
    MaterialTexture? texture,
    MaterialEdge? edge,
    MaterialDepth? depth,
    MaterialDetail? detail,
    int? fill,
    int? second,
    int? line,
    int? shade,
  }) => MaterialRecipe(
    texture: texture ?? this.texture,
    edge: edge ?? this.edge,
    depth: depth ?? this.depth,
    detail: detail ?? this.detail,
    fill: fill ?? this.fill,
    second: second ?? this.second,
    line: line ?? this.line,
    shade: shade ?? this.shade,
  );

  @override
  String toString() {
    String hex(int v) => v.toRadixString(16).padLeft(6, '0').toUpperCase();
    return '${texture.name}/${edge.name}/${depth.name}/${detail.name}/'
        '${[fill, second, line, shade].map(hex).join(',')}';
  }
}

/// Corner buttons that can be drawn in a material.
enum MaterialGlyph { themes, camera, settings }

/// Width of the screen the material sizes are measured on.
const int materialCanvasWidth = 1662;

/// Empty border a mask needs so shadows and stacked layers are not clipped.
const int materialPadding = 120;

/// Side of a corner button picture, and the radius of its disc.
const int materialButtonSize = 480;
const double _buttonRadius = 94;

/// Paints [mask] (coverage 0-1, [width] x [height]) in [material] and returns
/// straight RGBA bytes of the same size.
///
/// [tone] 0 is the first colour of a material (hours), 1 the second (minutes).
/// [color] (0xRRGGBB) replaces the material's own main colour. [isColon]
/// marks a mask that holds the colon dots. [originX] and [originY] place the
/// mask on the screen, so hour and minute patterns line up.
Uint8List paintMaterial({
  required Float32List mask,
  required int width,
  required int height,
  required ClockMaterial material,
  int tone = 0,
  int? color,
  String recipe = '',
  bool isColon = false,
  int originX = 0,
  int originY = 0,
}) {
  final c = _Canvas(width, height, originX, originY);
  final a = _Plane(width, height, mask);
  final override = color == null ? null : _Rgb.hex(color);
  final colon = isColon ? a : _Plane.zero(width, height);
  switch (material) {
    case ClockMaterial.none:
      c.put(a, (_) => override ?? const _Rgb(255, 255, 255));
    case ClockMaterial.gold:
      _gold(c, a, override);
    case ClockMaterial.stitch:
      _stitch(c, a, tone, override, colon);
    case ClockMaterial.crayon:
      _crayon(c, a, tone, override);
    case ClockMaterial.comic:
      _comic(c, a, tone, override);
    case ClockMaterial.felt:
      _felt(c, a, tone, override);
    case ClockMaterial.retro:
      _retro(c, a, override, colon);
    case ClockMaterial.custom:
      _custom(c, a, MaterialRecipe.parse(recipe), override);
  }
  return c.bytes();
}

/// A round corner button in [material] with an icon on it, as straight RGBA of
/// [materialButtonSize] squared.
Uint8List paintMaterialButton({
  required ClockMaterial material,
  required MaterialGlyph glyph,
  required int ink,
  required int inkShadow,
  int tone = 0,
  int? color,
  String recipe = '',
}) {
  const n = materialButtonSize;
  const mid = n / 2;
  final disc = _Plane.zero(n, n);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final r = _hypot(x + .5 - mid, y + .5 - mid);
      disc.d[y * n + x] = (_buttonRadius - r + .5).clamp(0, 1).toDouble();
    }
  }
  final rgba = paintMaterial(
    mask: disc.d,
    width: n,
    height: n,
    material: material,
    tone: tone,
    color: color,
    recipe: recipe,
  );
  final c = _Canvas.from(n, n, rgba);

  // Icon coverage, 3x3 samples per pixel; one unit is 1.95 px.
  final icon = _Plane.zero(n, n);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      if ((x - mid).abs() > 70 || (y - mid).abs() > 70) continue;
      var hits = 0;
      for (var sy = 0; sy < 3; sy++) {
        for (var sx = 0; sx < 3; sx++) {
          final u = (x + (sx + .5) / 3 - mid) / 1.95;
          final v = (y + (sy + .5) / 3 - mid) / 1.95;
          if (_inGlyph(glyph, u, v)) hits++;
        }
      }
      icon.d[y * n + x] = hits / 9;
    }
  }
  final shadow = _Rgb.hex(inkShadow);
  final soft = icon.shift(2, 6).blur(4);
  c.put(soft.map((v) => v * .55), (_) => shadow);
  final inkColor = _Rgb.hex(ink);
  c.put(icon, (_) => inkColor);

  // Fade to nothing before the edge so no shadow is ever cut by the box.
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final r = _hypot(x + .5 - mid, y + .5 - mid);
      c.a[y * n + x] *= ((mid - 6 - r) / 44).clamp(0, 1).toDouble();
    }
  }
  return c.bytes();
}

bool _inGlyph(MaterialGlyph glyph, double x, double y) {
  bool rounded(double l, double t, double r, double b, double rad) {
    if (x < l || x > r || y < t || y > b) return false;
    final dx = max(max(l + rad - x, x - (r - rad)), 0.0);
    final dy = max(max(t + rad - y, y - (b - rad)), 0.0);
    return dx * dx + dy * dy <= rad * rad;
  }

  switch (glyph) {
    case MaterialGlyph.camera:
      final body =
          rounded(-24, -13, 24, 19, 7) && !rounded(-19, -8, 19, 14, 3);
      final r = _hypot(x, y - 3);
      return body || rounded(-10, -21, 10, -11, 3) || (r <= 10 && r >= 5);
    case MaterialGlyph.settings:
      final r = _hypot(x, y);
      final teeth = cos(atan2(y, x) * 8) > .2 ? 23.0 : 17.0;
      return r <= teeth && r >= 8;
    case MaterialGlyph.themes:
      // A paint brush tilted 45 degrees.
      final px = (x + y) * sqrt1_2, py = (y - x) * sqrt1_2;
      bool inside(List<double> p) {
        var odd = false;
        for (var i = 0, j = p.length - 2; i < p.length; j = i, i += 2) {
          if ((p[i + 1] > py) != (p[j + 1] > py) &&
              px <
                  (p[j] - p[i]) * (py - p[i + 1]) / (p[j + 1] - p[i + 1]) +
                      p[i]) {
            odd = !odd;
          }
        }
        return odd;
      }
      return inside(const [-4, -26, 4, -26, 5, -6, -5, -6]) ||
          _hypot(px, py + 26) <= 4 ||
          inside(const [-12, -6, 12, -6, 12, 3, -12, 3]) ||
          inside(const [
            -12, 7, 12, 7, 11, 16, 6, 23, 0, 27, -3, 21, -9, 17, -12, 12, //
          ]);
  }
}

// ── materials ───────────────────────────────────────────────────────────────

void _gold(_Canvas c, _Plane a, _Rgb? own) {
  _Rgb pick(int hex, double toWhite, double toBlack) => own == null
      ? _Rgb.hex(hex)
      : own.mix(_white, toWhite).mix(_black, toBlack);

  c.shadow(a, 6, 18, 20, _black, .85);
  final glow = pick(0xE9B94B, 0, 0);
  c.put(a.grow(6).blur(20).map((v) => v * .28), (_) => glow);
  final rim = pick(0x4A2E05, 0, .7);
  c.put(a.grow(4), (_) => rim);
  final p = _puff(a, 20);
  final base = _ramp(a, [
    (0, pick(0xFFF3C0, .7, 0)),
    (.28, pick(0xF0C75C, .25, 0)),
    (.5, pick(0xB98524, 0, .25)),
    (.58, pick(0xFFE9A0, .55, 0)),
    (.8, pick(0xD3A13A, 0, .08)),
    (1, pick(0x8F6212, 0, .4)),
  ]);
  final grain = c.noise(.7, .7);
  final w = a.w;
  c.put(a, (i) {
    final x = i % w + c.ox, y = i ~/ w + c.oy;
    final s = ((x * .8 + y * .6) % 520 - 260) / 55.0;
    final add =
        pow(p.spec.d[i], 40) * 170 + exp(-s * s) * 34 + grain.d[i] * 5;
    return base(i ~/ w).scale(.66 + .5 * p.diff.d[i]).add(add);
  });
  final edgeLight = pick(0xFFF8DC, .85, 0);
  c.put(
    _Plane.generate(a.w, a.h, (i) {
      final band = (1 - (p.dist.d[i] - 3.5).abs() / 1.6).clamp(0, 1);
      return band * a.d[i] * (p.diff.d[i] * 1.3).clamp(0, 1);
    }),
    (_) => edgeLight,
  );

  // Two star glints on top edges.
  var area = 0.0;
  for (final v in a.d) {
    area += v;
  }
  if (area <= 20000) return;
  final above = a.shift(0, 9);
  final points = <(int, int)>[];
  for (var x = 0; x < a.w; x++) {
    for (var y = 0; y < a.h; y++) {
      final i = y * a.w + x;
      if (a.d[i] > .5 && above.d[i] < .5) points.add((x, y));
    }
  }
  if (points.isEmpty) return;
  final glint = _Plane.zero(a.w, a.h);
  for (final q in const [.07, .63]) {
    final (px, py) = points[(points.length * q).floor()];
    for (var y = max(0, py - 34); y <= min(a.h - 1, py + 34); y++) {
      for (var x = max(0, px - 34); x <= min(a.w - 1, px + 34); x++) {
        final dx = (x - px).abs(), dy = (y - py).abs();
        for (final (len, wide) in const [(34, 3), (13, 8)]) {
          if (dx / len + dy / (wide / 2) <= 1 ||
              dy / len + dx / (wide / 2) <= 1) {
            glint.d[y * a.w + x] = 1;
          }
        }
      }
    }
  }
  final halo = pick(0xFFF1B0, .6, 0);
  c.put(glint.blur(7).map((v) => v * 1.6), (_) => halo);
  c.put(glint.blur(.8), (_) => _white);
}

void _stitch(_Canvas c, _Plane a, int tone, _Rgb? own, _Plane colon) {
  final main = own ?? _Rgb.hex(tone == 0 ? 0xD92B1C : 0x1560A8);
  final dark = own?.mix(_black, .4) ?? _Rgb.hex(tone == 0 ? 0x8E130C : 0x083360);
  final edge = _Rgb.hex(0xF6B21B), edgeDark = _Rgb.hex(0x9A5E05);
  final w = a.w;
  c.shadow(a, 6, 14, 9, _Rgb.hex(0x4A2A12), .5);
  final outer = a.grow(15);
  final p = _puff(outer, 30);
  final wig = c.noise(14, 14);
  final random = List<double>.generate(4000, (_) => c.gaussian());

  (double, double, double) threads(int i, double angle, double pitch) {
    final x = i % w + c.ox, y = i ~/ w + c.oy;
    final u = x * cos(angle) + y * sin(angle) + wig.d[i] * 1.3;
    final v = -x * sin(angle) + y * cos(angle);
    final t = 2 * ((u / pitch) % 1) - 1;
    return (sqrt(max(0, 1 - t * t)), random[(u / pitch).floor() % 4000], v);
  }

  final angle = (tone == 0 ? -38 : 38) * pi / 180;
  c.put(outer, (i) {
    final (prof, rnd, v) = threads(i, angle, 12);
    final wave = sin(v / 30 + rnd * 4);
    final light = (.22 + .72 * prof + rnd * .1 + .16 * wave).clamp(0.0, 1.0);
    final shine =
        pow(prof, 8) * pow(p.spec.d[i], 6) * 90 +
        pow(prof, 12) * max(0, wave) * 55;
    return dark.mix(main, light).add(shine).scale(.72 + .38 * p.diff.d[i]);
  });
  // Couched border thread.
  final ring = _Plane.generate(a.w, a.h, (i) => outer.d[i] * (1 - a.d[i]));
  c.put(ring, (i) {
    final (prof, _, _) = threads(i, 48 * pi / 180, 10);
    return edgeDark.mix(edge, .25 + .75 * prof).scale(.75 + .35 * p.diff.d[i]);
  });
  // Running stitches inside.
  final inner = a.innerDistance();
  final keep = colon.grow(20);
  final line = _Plane.generate(a.w, a.h, (i) {
    final x = i % w + c.ox, y = i ~/ w + c.oy;
    if (sin((x + y) / 7.0) + sin((x - y) / 7.0) <= -.15) return 0;
    return (1 - (inner.d[i] - 16).abs() / 3.2).clamp(0, 1) * (1 - keep.d[i]);
  });
  final under = _Rgb.hex(0x3A1608), cream = _Rgb.hex(0xFFF4DA);
  c.put(line.shift(2, 3).map((v) => v * .45), (_) => under);
  c.put(line, (_) => cream);
  if (!colon.isEmpty) {
    // The colon becomes two French knots.
    final knot = colon.grow(15);
    final k = _puff(knot, 24);
    final jitter = c.noise(5, 5);
    final low = _Rgb.hex(0xC98A08), high = _Rgb.hex(0xFFD04A);
    c.put(knot, (i) {
      final x = i % w + c.ox, y = i ~/ w + c.oy;
      final twist =
          .5 +
          .5 *
              sin(
                _hypot(x - materialCanvasWidth / 2, y.toDouble()) / 2.0 +
                    jitter.d[i] * 1.5,
              );
      return low
          .mix(high, twist)
          .scale(.6 + .55 * k.diff.d[i])
          .add(pow(k.spec.d[i], 20) * 90);
    });
  }
}

void _crayon(_Canvas c, _Plane shape, int tone, _Rgb? own) {
  final col = own ?? _Rgb.hex(tone == 0 ? 0xFF7A1A : 0xFFD21F);
  final dim = own?.mix(_black, .15) ?? _Rgb.hex(tone == 0 ? 0xE0560A : 0xF29A00);
  final a = c.wobble(shape, 1.3, 9);
  final sticker = c.wobble(a.grow(28), 1.4, 12);
  c.shadow(sticker, 8, 18, 12, _Rgb.hex(0x1D4A63), .35);
  final paper = _Rgb.hex(0xFFFDF4);
  final tooth = c.noise(1.2, 1.2);
  c.put(sticker, (i) => paper.add(tooth.d[i] * 5));
  final outline = _Rgb.hex(0x2A5B2E);
  c.put(c.wobble(a.grow(9), 1.1, 6), (_) => outline);

  // Streaks at 38 degrees: stretched noise, sampled turned.
  final side = _hypot(a.w.toDouble(), a.h.toDouble()).ceil() + 2;
  final field = c.noiseOf(side, side, 1.6, 22);
  const turn = 38 * pi / 180;
  final s = _Plane.generate(a.w, a.h, (i) {
    final x = (i % a.w) - a.w / 2, y = (i ~/ a.w) - a.h / 2;
    return field.sample(
      x * cos(turn) - y * sin(turn) + side / 2,
      x * sin(turn) + y * cos(turn) + side / 2,
    );
  });
  c.put(a, (i) {
    final v = s.d[i].clamp(-2.0, 2.0);
    return _Rgb(col.r + v * 14, col.g + v * 20, col.b + v * 8);
  });
  final light = _Rgb.hex(0xFFF6D8);
  c.put(
    _Plane.generate(
      a.w,
      a.h,
      (i) => a.d[i] * ((s.d[i] - 1.05) * 1.3).clamp(0, 1) * .85,
    ),
    (_) => light,
  );
  c.put(
    _Plane.generate(
      a.w,
      a.h,
      (i) => a.d[i] * (-s.d[i] - .9).clamp(0, 1) * .7,
    ),
    (_) => dim,
  );
  final grain = c.noise(.9, .9);
  c.put(
    _Plane.generate(
      a.w,
      a.h,
      (i) => a.d[i] * (grain.d[i] - 1.5).clamp(0, 1) * .8,
    ),
    (_) => _white,
  );
}

void _comic(_Canvas c, _Plane a, int tone, _Rgb? own) {
  final top = own?.mix(_white, .35) ?? _Rgb.hex(tone == 0 ? 0xFFFFFF : 0xFFE03A);
  final bottom = own ?? _Rgb.hex(tone == 0 ? 0xCBEFFA : 0xFF9D0A);
  final dot =
      own?.mix(_black, .15) ?? _Rgb.hex(tone == 0 ? 0x7FD4EE : 0xFF6A2B);
  final ink = _Rgb.hex(0x111018), side = _Rgb.hex(0xE8416B);
  final o = a.grow(12);
  final extruded = o.copy();
  for (var i = 2; i < 34; i += 2) {
    extruded.maxWith(o.shift((i * .8).round(), i));
  }
  c.shadow(extruded, 10, 20, 14, _Rgb.hex(0x06374A), .45);
  c.put(extruded.grow(9), (_) => ink);
  c.put(extruded, (_) => side);
  c.put(a.grow(21), (_) => ink);
  final (first, last) = a.rows();
  final span = max(last - first, 1);
  final w = a.w;
  c.put(a, (i) => top.mix(bottom, ((i ~/ w - first) / span).clamp(0.0, 1.0)));
  c.put(
    _Plane.generate(a.w, a.h, (i) {
      final x = i % w + c.ox, y = i ~/ w + c.oy;
      final u = (x + y) * sqrt1_2, v = (x - y) * sqrt1_2;
      final r = _hypot(u % 17 - 8.5, v % 17 - 8.5);
      final t = ((i ~/ w - first) / span).clamp(0.0, 1.0);
      return (t * 10.5 - 3.2 - r + .5).clamp(0, 1) * a.d[i];
    }),
    (_) => dot,
  );
  final inner = a.innerDistance();
  final outside = a.map((v) => 1 - v).shift(16, 20);
  c.put(
    _Plane.generate(a.w, a.h, (i) {
      final band = (1 - (inner.d[i] - 17).abs() / 4.5).clamp(0, 1);
      return band * a.d[i] * outside.d[i].clamp(0, 1);
    }).blur(1.5),
    (_) => _white,
  );
}

void _felt(_Canvas c, _Plane a, int tone, _Rgb? own) {
  final col = own ?? _Rgb.hex(tone == 0 ? 0xFFE6C4 : 0xE9741F);
  final hi = own?.mix(_white, .5) ?? _Rgb.hex(tone == 0 ? 0xFFF8EC : 0xFFB870);
  final base = a.grow(12);
  final fuzz = c.wobble(base, 3.2, 1.3);
  final loose = c.wobble(a.grow(17), 5.5, 1.1).blur(.8);
  final speck = c.noise(.8, .8);
  final halo = _Plane.generate(
    a.w,
    a.h,
    (i) => speck.d[i] > .35 ? loose.d[i].clamp(0, 1) * .8 : 0,
  );
  final warm = _Rgb.hex(0x7A3A10);
  c.shadow(base, 12, 32, 24, warm, .7);
  c.shadow(base, 3, 8, 7, warm, .4);
  final p = _puff(base, 52);
  final fine = c.noise(.7, 1.6), coarse = c.noise(4, 4);
  final cream = own == null && tone == 0;
  _Rgb body(int i) {
    final shade = (.62 + .5 * p.diff.d[i]).clamp(0.0, 1.12);
    final gloss = pow(p.spec.d[i], 10) * .8;
    final fibre = fine.d[i] * 12 + coarse.d[i] * 5;
    var r = col.r * shade + gloss * (hi.r - col.r) + fibre;
    var g = col.g * shade + gloss * (hi.g - col.g) + fibre;
    var b = col.b * shade + gloss * (hi.b - col.b) + fibre;
    if (cream) {
      r -= (1 - shade) * 4;
      g -= (1 - shade) * 34;
      b -= (1 - shade) * 62;
    }
    return _Rgb(r, g, b);
  }

  c.put(halo, body);
  c.put(fuzz, body);

  // Loose fibres, half lighter and half darker.
  final solid = <int>[
    for (var i = 0; i < base.d.length; i++)
      if (base.d[i] > .5) i,
  ];
  if (solid.isEmpty) return;
  final light = _Plane.zero(a.w, a.h), shadow = _Plane.zero(a.w, a.h);
  for (var n = 0; n < solid.length ~/ 55; n++) {
    final at = solid[c.random.nextInt(solid.length)];
    final angle = c.random.nextDouble() * 2 * pi;
    final length = 7 + c.random.nextDouble() * 10;
    final target = n.isEven ? light : shadow;
    for (var t = 0.0; t <= length; t += .7) {
      final x = (at % a.w + cos(angle) * t).round();
      final y = (at ~/ a.w + sin(angle) * t).round();
      for (var dy = 0; dy < 2; dy++) {
        for (var dx = 0; dx < 2; dx++) {
          if (x + dx >= 0 && x + dx < a.w && y + dy >= 0 && y + dy < a.h) {
            target.d[(y + dy) * a.w + x + dx] = 190 / 255;
          }
        }
      }
    }
  }
  c.put(light.map((v) => v * .75), (i) => body(i).add(38));
  c.put(shadow.map((v) => v * .75), (i) => body(i).add(-34));
}

void _retro(_Canvas c, _Plane a, _Rgb? own, _Plane colon) {
  final top = own ?? _Rgb.hex(0xFFF0CC);
  final bottom = own?.mix(_black, .1) ?? _Rgb.hex(0xFFD98A);
  final ink = _Rgb.hex(0x0C1828), red = _Rgb.hex(0xC23B1C);
  const layers = [0x7A1F14, 0xC23B1C, 0xEE6C1B, 0xF8A81F];
  final o = a.grow(5);
  _Plane stack(int depth, int step) {
    final m = o.copy();
    for (var i = step; i <= depth; i += step) {
      m.maxWith(o.shift((-i * .55).round(), i));
    }
    return m;
  }

  final full = stack(56, 4);
  c.shadow(full, -10, 22, 20, _black, .55);
  c.put(full.grow(7), (_) => ink);
  for (var k = 0; k < layers.length; k++) {
    final layer = _Rgb.hex(layers[k]);
    c.put(stack(56 - k * 14, 2), (_) => layer);
  }
  c.put(a.grow(8), (_) => ink);
  final (first, last) = a.rows();
  final span = max(last - first, 1);
  final grain = c.noise(1, 1);
  c.put(
    a,
    (i) => top
        .mix(bottom, ((i ~/ a.w - first) / span).clamp(0.0, 1.0))
        .add(grain.d[i] * 9),
  );
  final inner = a.innerDistance();
  final keep = colon.grow(3);
  c.put(
    _Plane.generate(a.w, a.h, (i) {
      final band = (1 - (inner.d[i] - 13).abs() / 2.2).clamp(0, 1);
      return band * a.d[i] * (1 - keep.d[i]);
    }),
    (_) => red,
  );
}

// ── custom mix ──────────────────────────────────────────────────────────────

void _custom(_Canvas c, _Plane shape, MaterialRecipe m, _Rgb? own) {
  final fill = own ?? _Rgb.hex(m.fill);
  final second = _Rgb.hex(m.second);
  final line = _Rgb.hex(m.line);
  final shade = _Rgb.hex(m.shade);
  final w = shape.w;
  final a = m.edge == MaterialEdge.rough ? c.wobble(shape, 2.6, 4) : shape;
  final sticker = m.edge == MaterialEdge.sticker
      ? c.wobble(a.grow(28), 1.2, 12)
      : null;
  final outer =
      sticker ??
      switch (m.edge) {
        MaterialEdge.none => a,
        MaterialEdge.double => a.grow(23),
        _ => a.grow(10),
      };

  _Plane stacked(int depth, double dx) {
    final out = outer.copy();
    for (var i = 2; i <= depth; i += 2) {
      out.maxWith(outer.shift((i * dx).round(), i));
    }
    return out;
  }

  switch (m.depth) {
    case MaterialDepth.flat:
      break;
    case MaterialDepth.shadow:
      c.shadow(outer, 8, 20, 15, _black, .45);
    case MaterialDepth.offset:
      final back = outer.shift(18, 20);
      c.put(back.grow(5), (_) => line);
      c.put(back, (_) => shade);
    case MaterialDepth.extrude:
      final block = stacked(34, .7);
      c.shadow(block, 8, 16, 14, _black, .35);
      c.put(block.grow(7), (_) => line);
      c.put(block, (_) => shade);
    case MaterialDepth.long:
      for (var step = 5; step >= 1; step--) {
        final cast = stacked(step * 22, 1);
        c.put(cast.map((v) => v * .22), (_) => shade);
      }
    case MaterialDepth.glow:
      c.put(outer.grow(14).blur(24).map((v) => v * .9), (_) => shade);
  }

  if (sticker != null) {
    c.put(sticker, (_) => _white);
  } else if (m.edge == MaterialEdge.double) {
    c.put(a.grow(23), (_) => line);
    c.put(a.grow(16), (_) => second);
    c.put(a.grow(8), (_) => line);
  } else if (m.edge != MaterialEdge.none) {
    c.put(outer, (_) => line);
  }

  final (first, last) = a.rows();
  final span = max(last - first, 1);
  double down(int i) => ((i ~/ w - first) / span).clamp(0.0, 1.0);
  int px(int i) => i % w + c.ox;
  int py(int i) => i ~/ w + c.oy;
  final inner = a.innerDistance();

  switch (m.texture) {
    case MaterialTexture.flat:
      c.put(a, (_) => fill);
    case MaterialTexture.gradient:
      c.put(a, (i) => fill.mix(second, down(i)));
    case MaterialTexture.cel:
      c.put(a, (i) {
        final edge = down(i) + sin(px(i) / 90) * .06 - .56;
        return fill.mix(second, (edge * 60).clamp(0.0, 1.0));
      });
    case MaterialTexture.watercolor:
      final wash = c.noise(22, 22), blot = c.noise(7, 7);
      final grain = c.noise(.8, .8);
      c.put(a, (i) {
        final t = (.45 + wash.d[i] * .42 + blot.d[i] * .12).clamp(0.0, 1.0);
        final pool = max(0.0, 1 - inner.d[i] / 12);
        return fill.mix(second, t).scale(1 - pool * .28).add(grain.d[i] * 8);
      });
    case MaterialTexture.ink:
      final streak = c.noise(1.3, 34), cloud = c.noise(16, 16);
      c.put(a, (i) => fill.mix(second, (cloud.d[i] * .3).clamp(0.0, 1.0)));
      c.put(
        _Plane.generate(w, a.h, (i) {
          final dry = ((streak.d[i] - .9) * 1.4).clamp(0, 1);
          return a.d[i] * dry * (.35 + .65 * down(i));
        }),
        (_) => second,
      );
    case MaterialTexture.gouache:
      final daub = c.noise(3, 9), grain = c.noise(1.1, 1.1);
      c.put(
        a,
        (i) => fill
            .mix(second, (down(i) * .8 + daub.d[i] * .16).clamp(0.0, 1.0))
            .add(grain.d[i] * 11),
      );
    case MaterialTexture.riso:
      final speck = c.noise(.9, .9);
      c.put(a, (i) => fill.add(speck.d[i] * 7));
      c.put(
        _Plane.generate(w, a.h, (i) {
          final u = (px(i) + py(i)) * sqrt1_2, v = (px(i) - py(i)) * sqrt1_2;
          final r = _hypot(u % 13 - 6.5, v % 13 - 6.5);
          return (down(i) * 8.5 - 1.6 - r + .5).clamp(0, 1) * a.d[i];
        }),
        (_) => second,
      );
      c.put(
        _Plane.generate(
          w,
          a.h,
          (i) => a.d[i] * (speck.d[i] - 1.7).clamp(0, 1),
        ),
        (_) => _white,
      );
    case MaterialTexture.carved:
      final jitter = c.noise(6, 6);
      c.put(a, (_) => fill);
      c.put(
        _Plane.generate(w, a.h, (i) {
          final wave = sin(
            (py(i) + 9 * sin(px(i) / 48) + jitter.d[i] * 3) * 2 * pi / 17,
          );
          return ((wave - .45 + down(i) * .5) * 4).clamp(0, 1) * a.d[i];
        }),
        (_) => second,
      );
    case MaterialTexture.stripes:
      c.put(a, (i) {
        final wave = sin((px(i) + py(i)) * 2 * pi / 34);
        return fill.mix(second, (wave * 5 + .5).clamp(0.0, 1.0));
      });
    case MaterialTexture.tiles:
      final tone = List<double>.generate(997, (_) => c.random.nextDouble());
      c.put(a, (i) {
        final tx = px(i) ~/ 30, ty = py(i) ~/ 30;
        if (px(i) % 30 < 3 || py(i) % 30 < 3) return line;
        return fill.mix(second, tone[(tx * 131 + ty * 71) % 997]);
      });
    case MaterialTexture.crackle:
      final tone = List<double>.generate(2003, (_) => c.random.nextDouble());
      const cell = 46;
      final cloud = c.noise(9, 9);
      c.put(a, (i) {
        final x = px(i) + cloud.d[i] * 3, y = py(i) + cloud.d[i] * 3;
        final gx = x ~/ cell, gy = y ~/ cell;
        var near = 1e9, next = 1e9;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final k = ((gx + dx) * 389 + (gy + dy) * 977) % 2003;
            final d = _hypot(
              x - (gx + dx + tone[k]) * cell,
              y - (gy + dy + tone[(k + 701) % 2003]) * cell,
            );
            if (d < near) {
              next = near;
              near = d;
            } else if (d < next) {
              next = d;
            }
          }
        }
        final vein = (1 - (next - near) / 3.5).clamp(0.0, 1.0);
        return fill
            .scale(1 + cloud.d[i] * .06)
            .mix(second, vein);
      });
    case MaterialTexture.dots:
      c.put(a, (i) {
        final row = py(i) ~/ 26;
        final r = _hypot(
          (px(i) + (row.isOdd ? 13 : 0)) % 26 - 13.0,
          py(i) % 26 - 13.0,
        );
        return fill.mix(second, (6.5 - r).clamp(0.0, 1.0));
      });
  }

  // A light second colour reads on a dark edge colour and the other way round.
  switch (m.detail) {
    case MaterialDetail.none:
      break;
    case MaterialDetail.inline:
      c.put(
        _Plane.generate(w, a.h, (i) {
          return (1 - (inner.d[i] - 13).abs() / 2.6).clamp(0, 1) * a.d[i];
        }),
        (_) => line,
      );
    case MaterialDetail.stitches:
      c.put(
        _Plane.generate(w, a.h, (i) {
          if (sin((px(i) + py(i)) / 6) + sin((px(i) - py(i)) / 6) <= -.15) {
            return 0;
          }
          return (1 - (inner.d[i] - 15).abs() / 3).clamp(0, 1) * a.d[i];
        }),
        (_) => line,
      );
    case MaterialDetail.beads:
      c.put(
        _Plane.generate(w, a.h, (i) {
          final r = _hypot(px(i) % 15 - 7.5, py(i) % 15 - 7.5);
          return (inner.d[i] - 15).abs() < 7
              ? (5.2 - r).clamp(0, 1) * a.d[i]
              : 0;
        }),
        (_) => line,
      );
    case MaterialDetail.gloss:
      final away = a.map((v) => 1 - v).shift(16, 20);
      c.put(
        _Plane.generate(w, a.h, (i) {
          final band = (1 - (inner.d[i] - 16).abs() / 5).clamp(0, 1);
          return band * a.d[i] * away.d[i].clamp(0, 1) * .9;
        }).blur(1.5),
        (_) => _white,
      );
    case MaterialDetail.bevel:
      final p = _puff(a, 24);
      c.put(
        _Plane.generate(
          w,
          a.h,
          (i) => a.d[i] * ((p.diff.d[i] - .55) * 1.5).clamp(0, 1),
        ),
        (_) => _white,
      );
      c.put(
        _Plane.generate(
          w,
          a.h,
          (i) => a.d[i] * ((.5 - p.diff.d[i]) * 1.3).clamp(0, .75),
        ),
        (_) => line,
      );
  }
}

// ── image maths ─────────────────────────────────────────────────────────────

double _hypot(double x, double y) => sqrt(x * x + y * y);

const _white = _Rgb(255, 255, 255);
const _black = _Rgb(0, 0, 0);

class _Rgb {
  const _Rgb(this.r, this.g, this.b);
  _Rgb.hex(int v)
    : r = ((v >> 16) & 0xFF).toDouble(),
      g = ((v >> 8) & 0xFF).toDouble(),
      b = (v & 0xFF).toDouble();

  final double r, g, b;

  _Rgb scale(double k) => _Rgb(r * k, g * k, b * k);
  _Rgb add(num v) => _Rgb(r + v, g + v, b + v);
  _Rgb mix(_Rgb o, double t) =>
      _Rgb(r + (o.r - r) * t, g + (o.g - g) * t, b + (o.b - b) * t);
}

/// Colour of each row, from stops placed over the shape's height.
_Rgb Function(int row) _ramp(_Plane a, List<(double, _Rgb)> stops) {
  final (first, last) = a.rows();
  final span = max(last - first, 1);
  final rows = [
    for (var y = 0; y < a.h; y++)
      () {
        final t = ((y - first) / span).clamp(0.0, 1.0);
        for (var i = 1; i < stops.length; i++) {
          final (p0, c0) = stops[i - 1];
          final (p1, c1) = stops[i];
          if (t <= p1) return c0.mix(c1, (t - p0) / (p1 - p0));
        }
        return stops.last.$2;
      }(),
  ];
  return (y) => rows[y];
}

/// One channel of floats.
class _Plane {
  _Plane(this.w, this.h, this.d);
  _Plane.zero(this.w, this.h) : d = Float32List(w * h);
  _Plane.generate(this.w, this.h, num Function(int i) f)
    : d = Float32List(w * h) {
    for (var i = 0; i < d.length; i++) {
      d[i] = f(i).toDouble();
    }
  }

  final int w, h;
  final Float32List d;

  _Plane copy() => _Plane(w, h, Float32List.fromList(d));
  _Plane map(double Function(double v) f) =>
      _Plane.generate(w, h, (i) => f(d[i]));
  bool get isEmpty => !d.any((v) => v > 0);

  void maxWith(_Plane o) {
    for (var i = 0; i < d.length; i++) {
      if (o.d[i] > d[i]) d[i] = o.d[i];
    }
  }

  /// First and last row holding the shape.
  (int, int) rows() {
    var first = -1, last = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (d[y * w + x] > .5) {
          if (first < 0) first = y;
          last = y;
          break;
        }
      }
    }
    return (max(first, 0), last);
  }

  _Plane shift(int dx, int dy) => _Plane.generate(w, h, (i) {
    final x = i % w - dx, y = i ~/ w - dy;
    return x < 0 || y < 0 || x >= w || y >= h ? 0 : d[y * w + x];
  });

  double sample(double x, double y) {
    final cx = x.clamp(0.0, w - 1.001), cy = y.clamp(0.0, h - 1.001);
    final x0 = cx.floor(), y0 = cy.floor();
    final fx = cx - x0, fy = cy - y0;
    final i = y0 * w + x0;
    final top = d[i] + (d[i + 1] - d[i]) * fx;
    final low = d[i + w] + (d[i + w + 1] - d[i + w]) * fx;
    return top + (low - top) * fy;
  }

  /// Gaussian blur; wide ones are three box blurs.
  _Plane blur(double sigmaX, [double? sigmaY]) {
    final out = copy();
    _blurAxis(out.d, sigmaX, w, h, 1, w);
    _blurAxis(out.d, sigmaY ?? sigmaX, h, w, w, 1);
    return out;
  }

  static void _blurAxis(
    Float32List data,
    double sigma,
    int length,
    int lines,
    int step,
    int lineStep,
  ) {
    if (sigma <= 0) return;
    final line = Float64List(length), out = Float64List(length);
    List<double>? kernel;
    var box = 0;
    if (sigma <= 4) {
      final r = (sigma * 3 + .5).floor();
      kernel = [
        for (var i = -r; i <= r; i++) exp(-i * i / (2 * sigma * sigma)),
      ];
      final total = kernel.reduce((a, b) => a + b);
      kernel = [for (final k in kernel) k / total];
    } else {
      box = ((sqrt(4 * sigma * sigma + 1) - 1) / 2).round();
    }
    for (var n = 0; n < lines; n++) {
      final start = n * lineStep;
      for (var i = 0; i < length; i++) {
        line[i] = data[start + i * step];
      }
      int at(int i) => i < 0
          ? min(-i - 1, length - 1)
          : (i >= length ? max(2 * length - i - 1, 0) : i);
      if (kernel != null) {
        final r = kernel.length ~/ 2;
        for (var i = 0; i < length; i++) {
          var sum = 0.0;
          for (var k = -r; k <= r; k++) {
            sum += line[at(i + k)] * kernel[k + r];
          }
          out[i] = sum;
        }
      } else {
        for (var pass = 0; pass < 3; pass++) {
          var sum = 0.0;
          for (var k = -box; k <= box; k++) {
            sum += line[at(k)];
          }
          for (var i = 0; i < length; i++) {
            out[i] = sum / (2 * box + 1);
            sum += line[at(i + box + 1)] - line[at(i - box)];
          }
          line.setAll(0, out);
        }
      }
      for (var i = 0; i < length; i++) {
        data[start + i * step] = out[i];
      }
    }
  }

  /// The shape made [px] pixels fatter, with a soft edge.
  _Plane grow(double px) {
    final dist = _distance((i) => d[i] >= .5);
    return _Plane.generate(w, h, (i) => (px - dist.d[i] + .5).clamp(0, 1));
  }

  /// For each pixel inside the shape, how far it is from the edge.
  _Plane innerDistance() => _distance((i) => d[i] <= .5);

  /// Exact Euclidean distance to the nearest pixel where [isTarget].
  _Plane _distance(bool Function(int i) isTarget) {
    const far = 1e12;
    final g = Float64List(w * h);
    for (var i = 0; i < g.length; i++) {
      g[i] = isTarget(i) ? 0 : far;
    }
    final n = max(w, h);
    final f = Float64List(n), z = Float64List(n + 1);
    final v = Int32List(n);
    void pass(int start, int step, int length) {
      for (var q = 0; q < length; q++) {
        f[q] = g[start + q * step];
      }
      var k = 0;
      v[0] = 0;
      z[0] = -double.infinity;
      z[1] = double.infinity;
      for (var q = 1; q < length; q++) {
        double cross() =>
            ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2 * q - 2 * v[k]);
        var s = cross();
        while (s <= z[k]) {
          k--;
          s = cross();
        }
        k++;
        v[k] = q;
        z[k] = s;
        z[k + 1] = double.infinity;
      }
      k = 0;
      for (var q = 0; q < length; q++) {
        while (z[k + 1] < q) {
          k++;
        }
        final dq = q - v[k];
        g[start + q * step] = dq * dq + f[v[k]];
      }
    }

    for (var x = 0; x < w; x++) {
      pass(x, w, h);
    }
    for (var y = 0; y < h; y++) {
      pass(y * w, 1, w);
    }
    return _Plane.generate(w, h, (i) => sqrt(g[i]));
  }
}

/// A rounded relief over a shape, lit from the top left.
({_Plane dist, _Plane diff, _Plane spec}) _puff(_Plane a, double radius) {
  final dist = a.innerDistance();
  final height = _Plane.generate(a.w, a.h, (i) {
    final t = (dist.d[i] / radius).clamp(0.0, 1.0);
    return sqrt(1 - (1 - t) * (1 - t)) * radius;
  }).blur(3);
  final len = sqrt(.45 * .45 + .7 * .7 + .55 * .55);
  final lx = -.45 / len, ly = -.7 / len, lz = .55 / len;
  final hl = sqrt(lx * lx + ly * ly + (lz + 1) * (lz + 1));
  final hx = lx / hl, hy = ly / hl, hz = (lz + 1) / hl;
  final diff = _Plane.zero(a.w, a.h), spec = _Plane.zero(a.w, a.h);
  final w = a.w, h = a.h, d = height.d;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      final gx = (d[x < w - 1 ? i + 1 : i] - d[x > 0 ? i - 1 : i]) / 2;
      final gy = (d[y < h - 1 ? i + w : i] - d[y > 0 ? i - w : i]) / 2;
      final n = sqrt(gx * gx + gy * gy + 1);
      diff.d[i] = ((-gx * lx - gy * ly + lz) / n).clamp(0.0, 1.0);
      spec.d[i] = ((-gx * hx - gy * hy + hz) / n).clamp(0.0, 1.0);
    }
  }
  return (dist: dist, diff: diff, spec: spec);
}

/// The picture being painted, plus a seeded random source so every frame of a
/// clock gets the same grain.
class _Canvas {
  _Canvas(this.w, this.h, this.ox, this.oy)
    : r = Float32List(w * h),
      g = Float32List(w * h),
      b = Float32List(w * h),
      a = Float32List(w * h);

  factory _Canvas.from(int w, int h, Uint8List rgba) {
    final c = _Canvas(w, h, 0, 0);
    for (var i = 0; i < w * h; i++) {
      c.r[i] = rgba[i * 4].toDouble();
      c.g[i] = rgba[i * 4 + 1].toDouble();
      c.b[i] = rgba[i * 4 + 2].toDouble();
      c.a[i] = rgba[i * 4 + 3] / 255;
    }
    return c;
  }

  final int w, h, ox, oy;
  final Float32List r, g, b, a;
  final random = Random(7);

  /// Paints [color] over the picture with [alpha] as coverage.
  void put(_Plane alpha, _Rgb Function(int i) color) {
    for (var i = 0; i < a.length; i++) {
      final top = alpha.d[i].clamp(0.0, 1.0);
      if (top <= 0) continue;
      final under = a[i] * (1 - top);
      final out = top + under;
      final c = color(i);
      r[i] = (c.r.clamp(0, 255) * top + r[i] * under) / out;
      g[i] = (c.g.clamp(0, 255) * top + g[i] * under) / out;
      b[i] = (c.b.clamp(0, 255) * top + b[i] * under) / out;
      a[i] = out;
    }
  }

  void shadow(_Plane s, int dx, int dy, double blur, _Rgb color, double o) =>
      put(s.shift(dx, dy).blur(blur).map((v) => v * o), (_) => color);

  double gaussian() =>
      sqrt(-2 * log(1 - random.nextDouble())) *
      cos(2 * pi * random.nextDouble());

  /// Smooth noise with a standard deviation of 1.
  _Plane noise(double sigmaY, double sigmaX) => noiseOf(w, h, sigmaY, sigmaX);

  _Plane noiseOf(int width, int height, double sigmaY, double sigmaX) {
    final n = _Plane.generate(
      width,
      height,
      (_) => gaussian(),
    ).blur(sigmaX, sigmaY);
    var mean = 0.0, square = 0.0;
    for (final v in n.d) {
      mean += v;
      square += v * v;
    }
    mean /= n.d.length;
    final sd = sqrt(max(square / n.d.length - mean * mean, 1e-12));
    return n.map((v) => v / sd);
  }

  /// Roughens a shape's edges by moving pixels about with smooth noise.
  _Plane wobble(_Plane s, double amount, double sigma) {
    final dy = noise(sigma, sigma), dx = noise(sigma, sigma);
    return _Plane.generate(
      s.w,
      s.h,
      (i) => s.sample(i % s.w + dx.d[i] * amount, i ~/ s.w + dy.d[i] * amount),
    );
  }

  Uint8List bytes() {
    final out = Uint8List(w * h * 4);
    for (var i = 0; i < w * h; i++) {
      out[i * 4] = r[i].clamp(0, 255).round();
      out[i * 4 + 1] = g[i].clamp(0, 255).round();
      out[i * 4 + 2] = b[i].clamp(0, 255).round();
      out[i * 4 + 3] = (a[i].clamp(0, 1) * 255).round();
    }
    return out;
  }
}
