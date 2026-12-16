import 'dart:io';

import 'package:image/image.dart' as img;

/// How busy (0 calm .. 1 crowded) each part of a wallpaper is, from edge
/// strength; the clock goes where it is calm.
class WallpaperLayout {
  WallpaperLayout({required this.bands, required this.sides});

  /// Busyness of the top, middle and bottom third of the screen.
  final Map<String, double> bands;

  /// Busyness of the left and right half, per third: `top.left` and so on.
  final Map<String, double> sides;

  /// The calmest third, preferring the top when it is within 15 percent.
  String get calmBand {
    final best = bands.entries.reduce((a, b) => a.value <= b.value ? a : b);
    if (best.key != 'top' && bands['top']! <= best.value * 1.15 + .02) {
      return 'top';
    }
    return best.key;
  }

  /// The busier half over the whole picture: where a subject likely is;
  /// `none` when both halves are alike.
  String get busySide {
    double side(String s) =>
        (sides['top.$s']! + sides['middle.$s']! + sides['bottom.$s']!) / 3;
    final l = side('left'), r = side('right');
    if ((l - r).abs() < .12 * (l + r) / 2 + .01) return 'none';
    return l > r ? 'left' : 'right';
  }

  Map<String, Object?> toJson() => {
    'busyness': {
      for (final e in bands.entries)
        e.key: double.parse(e.value.toStringAsFixed(2)),
    },
    'calm_band': calmBand,
    'busier_side': busySide,
    'sides': {
      for (final e in sides.entries)
        e.key: double.parse(e.value.toStringAsFixed(2)),
    },
  };
}

WallpaperLayout analyzeLayout(img.Image source) {
  final small = img.copyResize(
    source,
    width: 72,
    interpolation: img.Interpolation.average,
  );
  final w = small.width, h = small.height;
  final lum = List.generate(h, (y) {
    return List<double>.generate(w, (x) {
      final px = small.getPixel(x, y);
      return (.2126 * px.r + .7152 * px.g + .0722 * px.b) / px.maxChannelValue;
    });
  });
  final sums = <String, double>{};
  final counts = <String, int>{};
  for (var y = 0; y < h - 1; y++) {
    for (var x = 0; x < w - 1; x++) {
      final g =
          ((lum[y][x + 1] - lum[y][x]).abs() +
              (lum[y + 1][x] - lum[y][x]).abs()) /
          2;
      final band = y < h / 3
          ? 'top'
          : y < 2 * h / 3
          ? 'middle'
          : 'bottom';
      final side = x < w / 2 ? 'left' : 'right';
      for (final k in [band, '$band.$side']) {
        sums[k] = (sums[k] ?? 0) + g;
        counts[k] = (counts[k] ?? 0) + 1;
      }
    }
  }
  // About 0.12 mean gradient is a crowded picture at this size.
  double busy(String k) => ((sums[k] ?? 0) / (counts[k] ?? 1) * 8).clamp(0, 1);
  return WallpaperLayout(
    bands: {
      for (final b in ['top', 'middle', 'bottom']) b: busy(b),
    },
    sides: {
      for (final b in ['top', 'middle', 'bottom'])
        for (final s in ['left', 'right']) '$b.$s': busy('$b.$s'),
    },
  );
}

/// Where the subject of a depth cutout sits, as fractions of the picture.
class SubjectBox {
  const SubjectBox(this.left, this.top, this.right, this.bottom);

  final double left, top, right, bottom;

  double get centreX => (left + right) / 2;

  /// `left`, `right` or `centre` by where the box's middle is.
  String get side => centreX < .4
      ? 'left'
      : centreX > .6
      ? 'right'
      : 'centre';

  Map<String, Object?> toJson() => {
    'left': double.parse(left.toStringAsFixed(3)),
    'top': double.parse(top.toStringAsFixed(3)),
    'right': double.parse(right.toStringAsFixed(3)),
    'bottom': double.parse(bottom.toStringAsFixed(3)),
    'side': side,
  };

  /// Whether the point ([dx], [dy]) of the 277x600 lockscreen canvas is on it.
  bool covers(double dx, double dy, {double margin = 0}) {
    final x = dx / 277 + .5, y = dy / 600 + .5;
    final m = margin / 277;
    return x >= left - m && x <= right + m && y >= top && y <= bottom;
  }
}

/// [subjectBoxOf] for a path; null when there is no such file.
SubjectBox? subjectBoxOfPath(String path) {
  final f = File(path);
  return f.existsSync() ? subjectBoxOf(f) : null;
}

/// The box around the visible pixels of the cutout [png]; null when it is
/// empty or unreadable. Sampled, so it is cheap on a 1440x3200 picture.
SubjectBox? subjectBoxOf(File png) {
  final image = img.decodePng(png.readAsBytesSync());
  if (image == null || !image.hasAlpha) return null;
  var l = image.width, t = image.height, r = -1, b = -1;
  const step = 8;
  for (var y = 0; y < image.height; y += step) {
    for (var x = 0; x < image.width; x += step) {
      if (image.getPixel(x, y).a > image.maxChannelValue * .5) {
        if (x < l) l = x;
        if (x > r) r = x;
        if (y < t) t = y;
        if (y > b) b = y;
      }
    }
  }
  if (r < 0) return null;
  return SubjectBox(
    l / image.width,
    t / image.height,
    (r + step) / image.width,
    (b + step) / image.height,
  );
}
