import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Cuts the subject out of a wallpaper for a `depthLayer` element, by running
/// `tool/make_depth.py` in a private Python environment (see
/// `tool/setup_depth.sh`).
class DepthRunner {
  DepthRunner({this.rootPath, this.projectPath});

  /// The designer's root folder, where `isnet-general-use.onnx` may live.
  final String? rootPath;

  /// The editor checkout, which holds `packages/theme_cli/tool/`.
  final String? projectPath;

  static String? get _home =>
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];

  String? findPython() {
    final env = Platform.environment['THEME_DEPTH_PYTHON'];
    final home = _home;
    for (final c in [
      if (env != null && env.isNotEmpty) env,
      if (home != null) p.join(home, '.theme-cli', 'depth-venv', 'bin', 'python'),
    ]) {
      if (File(c).existsSync()) return c;
    }
    return null;
  }

  String? findModel() {
    final env = Platform.environment['THEME_DEPTH_MODEL'];
    final home = _home;
    for (final c in [
      if (env != null && env.isNotEmpty) env,
      if (rootPath != null) p.join(rootPath!, 'isnet-general-use.onnx'),
      if (home != null) p.join(home, '.theme-cli', 'isnet-general-use.onnx'),
    ]) {
      if (File(c).existsSync()) return c;
    }
    return null;
  }

  String? findScript() {
    final c = <String>[
      if (projectPath != null)
        p.join(projectPath!, 'packages', 'theme_cli', 'tool', 'make_depth.py'),
      p.join(
        p.dirname(p.dirname(Platform.script.toFilePath())),
        'tool',
        'make_depth.py',
      ),
    ];
    for (final f in c) {
      if (File(f).existsSync()) return f;
    }
    return null;
  }

  /// Writes the cutout to [out] (and a magenta-backed check picture to
  /// [preview]). Throws [DepthException] with a fix hint when it cannot.
  Future<DepthResult> cut(String wallpaper, String out, {String? preview}) async {
    final python = findPython();
    if (python == null) {
      throw const DepthException(
        'No Python environment for depth cutouts. Run '
        'packages/theme_cli/tool/setup_depth.sh once.',
      );
    }
    final model = findModel();
    if (model == null) {
      throw const DepthException(
        'isnet-general-use.onnx not found. Put it in the root folder, in '
        '~/.theme-cli/, or set THEME_DEPTH_MODEL.',
      );
    }
    final script = findScript();
    if (script == null) throw const DepthException('tool/make_depth.py not found.');
    await Directory(p.dirname(out)).create(recursive: true);
    final r = await Process.run(python, [
      script,
      wallpaper,
      out,
      '--model',
      model,
      if (preview != null) ...['--preview', preview],
    ]);
    if (r.exitCode != 0) {
      throw DepthException('Cutout failed: ${'${r.stderr}'.trim().split('\n').last}');
    }
    final json = jsonDecode('${r.stdout}'.trim().split('\n').last) as Map;
    return DepthResult(
      out: out,
      preview: preview,
      width: json['width'] as int,
      height: json['height'] as int,
      coverage: (json['coverage'] as num).toDouble(),
      top: (json['top'] as num?)?.toDouble(),
      bottom: (json['bottom'] as num?)?.toDouble(),
    );
  }
}

class DepthResult {
  const DepthResult({
    required this.out,
    required this.preview,
    required this.width,
    required this.height,
    required this.coverage,
    required this.top,
    required this.bottom,
  });

  final String out;
  final String? preview;
  final int width, height;

  /// Share of the picture the subject covers (0..1).
  final double coverage;

  /// First and last rows of the subject as fractions of the height.
  final double? top, bottom;

  Map<String, Object?> toJson() => {
    'depth_png': out,
    if (preview != null) 'check_preview': preview,
    'width': width,
    'height': height,
    'subject_coverage': coverage,
    'subject_top': top,
    'subject_bottom': bottom,
    'element': {
      'type': 'depthLayer',
      'width': 1440,
      'height': 3200,
      'path': '',
      'isLocked': true,
    },
  };
}

class DepthException implements Exception {
  const DepthException(this.message);
  final String message;
  @override
  String toString() => message;
}
