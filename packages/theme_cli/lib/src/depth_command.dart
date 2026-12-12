import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import 'depth.dart';
import 'exit_codes.dart';

/// `theme depth <wallpaper> --assets-dir <dir>`: writes
/// `<dir>/depth/depthLayer.png`, the subject cut out of the wallpaper.
class DepthCommand extends Command<int> {
  DepthCommand(this._out, this._err, this._cwd) {
    argParser
      ..addOption('assets-dir', abbr: 'a', help: 'The lockscreen assetsDir; receives depth/depthLayer.png.')
      ..addOption('preview', help: 'Also write the cutout over magenta here, to judge it.')
      ..addOption('root', help: 'Designer root (for isnet-general-use.onnx). Defaults to \$THEME_ROOT.')
      ..addFlag('json', negatable: false, help: 'Print JSON.');
  }

  final StringSink _out, _err;
  final Directory _cwd;

  @override
  String get name => 'depth';

  @override
  String get description =>
      'Cut the subject out of a wallpaper for a depthLayer (needs tool/setup_depth.sh once).';

  @override
  String get invocation => 'theme depth <wallpaper> --assets-dir <dir> [options]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1 || args['assets-dir'] == null) {
      usageException('Give one wallpaper and --assets-dir.');
    }
    String abs(String s) => p.normalize(p.absolute(_cwd.path, s));
    final wall = abs(args.rest.single);
    if (!File(wall).existsSync()) {
      _err.writeln('No such file: $wall');
      return ExitCodes.io;
    }
    final out = p.join(abs(args['assets-dir'] as String), 'depth', 'depthLayer.png');
    final preview = args['preview'] == null ? null : abs(args['preview'] as String);
    try {
      final r = await DepthRunner(
        rootPath: (args['root'] as String?) ?? Platform.environment['THEME_ROOT'],
      ).cut(wall, out, preview: preview);
      if (args['json'] as bool) {
        _out.writeln(jsonEncode(r.toJson()));
      } else {
        _out.writeln('wrote $out (subject covers ${(r.coverage * 100).round()}% of the picture)');
        if (preview != null) _out.writeln('check picture: $preview');
      }
      return ExitCodes.ok;
    } on DepthException catch (e) {
      _err.writeln(e);
      return ExitCodes.io;
    }
  }
}
