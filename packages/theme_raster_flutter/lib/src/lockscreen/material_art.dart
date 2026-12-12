import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:theme_core/theme_core.dart';
import 'package:theme_core/lockscreen_layout.dart' show AnalogClockType;

import 'font_text_style.dart';
import 'lock_element.dart';

/// The digital clock elements that can be painted in a material.
bool supportsClockMaterial(ElementType type) =>
    type.isClock && !type.isAnalog && type != ElementType.weatherIconClock;

/// The corner icons that can be painted as a material button.
MaterialGlyph? materialGlyphOf(ElementType type) => switch (type) {
  ElementType.themeIcon => MaterialGlyph.themes,
  ElementType.cameraIcon => MaterialGlyph.camera,
  ElementType.settingIcon => MaterialGlyph.settings,
  _ => null,
};

bool usesClockMaterial(LockElement el) =>
    el.clockMaterial != ClockMaterial.none &&
    (supportsClockMaterial(el.type) || materialGlyphOf(el.type) != null);

/// The text the editor canvas shows for a clock element.
String clockSampleText(LockElement el) => switch (el.type) {
  ElementType.hourClock => '02',
  ElementType.minClock => '36',
  ElementType.secClock => '55',
  ElementType.dotClock || ElementType.dotClock2 => ':',
  ElementType.amPmClock => 'AM',
  ElementType.weekClock =>
    el.isShort
        ? 'Wed'
        : el.isWrap
        ? 'Wed\nnesday'
        : 'Wednesday',
  ElementType.monthClock => el.isShort ? 'Feb' : 'February',
  ElementType.dateClock => '08',
  _ => '',
};

TextStyle materialTextStyle(LockElement el) => fontTextStyle(
  font: el.font,
  fontSize: 35,
  fontWeight: el.fontWeight,
  height: 1,
  color: const Color(0xFFFFFFFF),
);

int _toneOf(LockElement el) {
  if (el.materialTone > 0) return el.materialTone - 1;
  return el.type == ElementType.minClock || el.type == ElementType.secClock
      ? 1
      : 0;
}

int? _colorOf(LockElement el) => el.materialColor.a == 0
    ? null
    : el.materialColor.toARGB32() & 0xFFFFFF;

bool _isColon(ElementType type) =>
    type == ElementType.dotClock || type == ElementType.dotClock2;

/// A painted picture and how it sits around the plain glyphs.
class MaterialSprite {
  const MaterialSprite(this.image, this.textSize, this.pixelsPerUnit);

  final ui.Image image;

  /// Canvas size of the plain text the picture replaces.
  final Size textSize;
  final double pixelsPerUnit;
}

/// Paints clocks and buttons in a material, for the canvas and for export.
abstract final class MaterialArt {
  static final _ready = <String, MaterialSprite>{};
  static final _pending = <String, Future<MaterialSprite>>{};

  static String _key(LockElement el, String text) => jsonEncode([
    el.type.name,
    text,
    el.clockMaterial.name,
    _toneOf(el),
    _colorOf(el),
    el.materialRecipe,
    el.font,
    el.fontWeight.value,
    el.scale,
    if (materialGlyphOf(el.type) != null) ...[
      el.color.toARGB32(),
      el.colorSecondary.toARGB32(),
    ],
  ]);

  static MaterialSprite? cached(LockElement el, String text) =>
      _ready[_key(el, text)];

  /// The picture of one element showing [text] (ignored for buttons).
  static Future<MaterialSprite> load(LockElement el, String text) {
    final key = _key(el, text);
    final done = _ready[key];
    if (done != null) return Future.value(done);
    return _pending[key] ??= () async {
      try {
        final sprite = materialGlyphOf(el.type) != null
            ? await _button(el)
            : await _glyphs(el, text);
        if (_ready.length >= 80) _ready.remove(_ready.keys.first);
        return _ready[key] = sprite;
      } finally {
        unawaited(Future(() => _pending.remove(key)));
      }
    }();
  }

  /// Paints everything a still preview needs before it is captured.
  static Future<void> preload(Iterable<LockElement> elements) async {
    for (final el in elements) {
      if (el.isVisible && usesClockMaterial(el)) {
        await load(el, clockSampleText(el));
      }
    }
  }

  static Future<MaterialSprite> _glyphs(LockElement el, String text) async {
    // Same resolution as the exported file: 6 pixels per canvas unit.
    final ppu = 6 * el.scale.clamp(.2, 10).toDouble();
    final painter = TextPainter(
      text: TextSpan(text: text, style: materialTextStyle(el)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    const pad = materialPadding;
    final width = (painter.width * ppu).ceil() + 2 * pad;
    final height = (painter.height * ppu).ceil() + 2 * pad;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(pad.toDouble(), pad.toDouble())
      ..scale(ppu);
    painter.paint(canvas, Offset.zero);
    final size = painter.size;
    painter.dispose();
    final picture = recorder.endRecording();
    final plain = await picture.toImage(width, height);
    picture.dispose();
    final data = await plain.toByteData(format: ui.ImageByteFormat.rawRgba);
    plain.dispose();
    final mask = _alphaOf(data!.buffer.asUint8List(), width, 0, 0, width, height);
    final rgba = await _paint(el, mask, width, height, 0, 0);
    return MaterialSprite(
      await _image(_premultiply(rgba), width, height),
      size,
      ppu,
    );
  }

  static Future<MaterialSprite> _button(LockElement el) async {
    final glyph = materialGlyphOf(el.type)!;
    final material = el.clockMaterial;
    final tone = _toneOf(el);
    final color = _colorOf(el);
    final recipe = el.materialRecipe;
    final ink = el.color.toARGB32() & 0xFFFFFF;
    final shadow = el.colorSecondary.toARGB32() & 0xFFFFFF;
    final rgba = await Isolate.run(
      () => paintMaterialButton(
        material: material,
        glyph: glyph,
        ink: ink,
        inkShadow: shadow,
        tone: tone,
        color: color,
        recipe: recipe,
      ),
    );
    const n = materialButtonSize;
    return MaterialSprite(
      await _image(_premultiply(rgba), n, n),
      Size.zero,
      1,
    );
  }

  /// The exported PNG of a corner button, at the element's size.
  static Future<Uint8List> buttonPng(LockElement el) async {
    final sprite = await load(el, '');
    final w = el.width.round(), h = el.height.round();
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      sprite.image,
      Rect.fromLTWH(
        0,
        0,
        sprite.image.width.toDouble(),
        sprite.image.height.toDouble(),
      ),
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    picture.dispose();
    return _png(image);
  }

  /// Turns a full-screen capture of plain white digits, taken at twice the
  /// export size, into the exported material frame at half that size.
  static Future<Uint8List> framePng(LockElement el, Uint8List capture) async {
    final codec = await ui.instantiateImageCodec(capture);
    final source = (await codec.getNextFrame()).image;
    codec.dispose();
    final sw = source.width, sh = source.height;
    final data = await source.toByteData(format: ui.ImageByteFormat.rawRgba);
    source.dispose();
    final pixels = data!.buffer.asUint8List();
    final outW = sw ~/ 2, outH = sh ~/ 2;
    final out = Uint8List(outW * outH * 4);

    var left = sw, top = sh, right = -1, bottom = -1;
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        if (pixels[(y * sw + x) * 4 + 3] > 8) {
          left = min(left, x);
          right = max(right, x);
          top = min(top, y);
          bottom = max(bottom, y);
        }
      }
    }
    if (right >= 0) {
      // Even bounds, so halving lines up with the screen.
      left = max(0, left - materialPadding) & ~1;
      top = max(0, top - materialPadding) & ~1;
      right = min(sw, right + materialPadding) & ~1;
      bottom = min(sh, bottom + materialPadding) & ~1;
      final w = right - left, h = bottom - top;
      final mask = _alphaOf(pixels, sw, left, top, w, h);
      final rgba = _premultiply(await _paint(el, mask, w, h, left, top));
      for (var y = 0; y < h ~/ 2; y++) {
        for (var x = 0; x < w ~/ 2; x++) {
          final from = (y * 2 * w + x * 2) * 4;
          final to = ((top ~/ 2 + y) * outW + left ~/ 2 + x) * 4;
          for (var k = 0; k < 4; k++) {
            out[to + k] =
                (rgba[from + k] +
                    rgba[from + 4 + k] +
                    rgba[from + w * 4 + k] +
                    rgba[from + w * 4 + 4 + k] +
                    2) >>
                2;
          }
        }
      }
    }
    return _png(await _image(out, outW, outH));
  }

  static Future<Uint8List> _paint(
    LockElement el,
    Float32List mask,
    int w,
    int h,
    int x,
    int y,
  ) {
    final material = el.clockMaterial;
    final tone = _toneOf(el);
    final color = _colorOf(el);
    final colon = _isColon(el.type);
    return _paintInBackground(
      mask, w, h, material, tone, color, el.materialRecipe, colon, x, y, //
    );
  }

  // Separate so the isolate's closure captures only these plain values.
  static Future<Uint8List> _paintInBackground(
    Float32List mask,
    int w,
    int h,
    ClockMaterial material,
    int tone,
    int? color,
    String recipe,
    bool colon,
    int x,
    int y,
  ) => Isolate.run(
    () => paintMaterial(
      mask: mask,
      width: w,
      height: h,
      material: material,
      tone: tone,
      color: color,
      recipe: recipe,
      isColon: colon,
      originX: x,
      originY: y,
    ),
  );

  static Float32List _alphaOf(
    Uint8List rgba,
    int stride,
    int left,
    int top,
    int w,
    int h,
  ) {
    final mask = Float32List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        mask[y * w + x] = rgba[((top + y) * stride + left + x) * 4 + 3] / 255;
      }
    }
    return mask;
  }

  static Uint8List _premultiply(Uint8List rgba) {
    for (var i = 0; i < rgba.length; i += 4) {
      final a = rgba[i + 3];
      rgba[i] = (rgba[i] * a + 127) ~/ 255;
      rgba[i + 1] = (rgba[i + 1] * a + 127) ~/ 255;
      rgba[i + 2] = (rgba[i + 2] * a + 127) ~/ 255;
    }
    return rgba;
  }

  static Future<ui.Image> _image(Uint8List premultiplied, int w, int h) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      premultiplied,
      w,
      h,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  static Future<Uint8List> _png(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }
}

/// A clock or corner button on the editor canvas, painted in its material.
class MaterialElementView extends StatefulWidget {
  const MaterialElementView({
    super.key,
    required this.element,
    this.text = '',
  });

  final LockElement element;
  final String text;

  @override
  State<MaterialElementView> createState() => _MaterialElementViewState();
}

class _MaterialElementViewState extends State<MaterialElementView> {
  /// The last picture shown, kept while a changed one is being painted.
  MaterialSprite? _last;

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    var sprite = MaterialArt.cached(el, widget.text);
    if (sprite == null) {
      MaterialArt.load(el, widget.text).then((_) {
        if (mounted) setState(() {});
      });
      sprite = _last;
    }
    _last = sprite;

    if (materialGlyphOf(el.type) != null) {
      final w = el.width / lockscreenScreenRatio;
      final h = el.height / lockscreenScreenRatio;
      return SizedBox(
        width: w,
        height: h,
        child: sprite == null
            ? null
            : RawImage(image: sprite.image, fit: BoxFit.fill),
      );
    }
    if (sprite == null) {
      return Text(widget.text, style: materialTextStyle(el));
    }
    final pad = materialPadding / sprite.pixelsPerUnit;
    return SizedBox.fromSize(
      size: sprite.textSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -pad,
            top: -pad,
            width: sprite.image.width / sprite.pixelsPerUnit,
            height: sprite.image.height / sprite.pixelsPerUnit,
            child: RawImage(image: sprite.image, fit: BoxFit.fill),
          ),
        ],
      ),
    );
  }
}
