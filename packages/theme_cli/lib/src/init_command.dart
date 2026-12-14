import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import 'exit_codes.dart';
import 'root_config.dart';
import 'root_option.dart';
import 'ui/terminal_ui.dart';

/// `theme init`: asks the session questions, saves THEMES/Week<n>/session.json
/// and prints the starting prompt for the AI agent.
class InitCommand extends Command<int> {
  InitCommand(this._out, this._err, this._cwd, this._ui) {
    argParser
      ..addOption(
        'week',
        valueHelp: 'n',
        help: 'Week number. Themes go to <root>/THEMES/Week<n>.',
      )
      ..addOption(
        'wall',
        valueHelp: 'n',
        help: 'Wallpaper folder number, <root>/Wall/<n>.',
      )
      ..addOption(
        'designer',
        valueHelp: 'name',
        help: 'Designer name, written as meta.designer in every spec.',
      )
      ..addOption(
        'batch',
        valueHelp: 'n',
        help: 'Themes to design in this session.',
      )
      ..addFlag(
        'preview',
        defaultsTo: true,
        help: 'Show a preview and wait for approval before each save.',
      )
      ..addFlag('json', negatable: false, help: 'Print the session as JSON.');
    addRootOption(argParser);
  }

  final StringSink _out, _err;
  final Directory _cwd;
  final TerminalUi _ui;

  @override
  String get name => 'init';

  @override
  String get description =>
      'Ask the week, wall, designer, batch size and approval mode, then '
      'write the session file and the AI agent prompt.';

  @override
  String get invocation =>
      'theme init [--week <n> --wall <n> --designer <name> --batch <n>] '
      '[--root <dir>] [--no-preview]';

  @override
  Future<int> run() async {
    final args = argResults!;
    final json = args['json'] as bool;
    final interactive = !json && _ui.canPrompt;

    var root = rootOf(args, _cwd);
    var week = args['week'] as String?;
    var wall = args['wall'] as String?;
    var designer = args['designer'] as String?;
    var batch = args['batch'] as String?;
    var preview = args['preview'] as bool;

    if (interactive) {
      if (root == null) {
        final answer = _ui
            .prompt('Work folder (with Wall/ and THEMES/)')
            .trim();
        if (answer.isNotEmpty) root = ThemeRoot(p.absolute(_cwd.path, answer));
      }
      week ??= _ui.prompt('Week number');
      wall ??= _ui.prompt('Wall folder number');
      designer ??= _ui.prompt('Designer name');
      batch ??= _ui.prompt('Batch size', defaultValue: '10');
      if (!args.wasParsed('preview')) {
        preview = _ui.confirm('Preview before approval?');
      }
    }

    if (root == null) {
      _err.writeln('Give --root <dir> or set THEME_ROOT.');
      return ExitCodes.usage;
    }

    final weekNo = week?.trim() ?? '';
    final wallNo = wall?.trim() ?? '';
    final name = designer?.trim() ?? '';
    final batchSize = int.tryParse(batch?.trim() ?? '') ?? 0;
    final errors = [
      if (!isSafeSegment(weekNo))
        'Week must use letters, digits, _ or - (e.g. 3).',
      if (!isSafeSegment(wallNo))
        'Wall must use letters, digits, _ or - (e.g. 2).',
      if (name.isEmpty) 'Designer name is required.',
      if (batchSize < 1) 'Batch size must be a whole number of at least 1.',
    ];
    if (errors.isNotEmpty) {
      for (final e in errors) {
        _err.writeln(e);
      }
      return ExitCodes.usage;
    }

    final session = {
      'week': weekNo,
      'wall': wallNo,
      'designer': name,
      'batchSize': batchSize,
      'previewBeforeApproval': preview,
    };
    final file = File(p.join(root.weekDir(weekNo), 'session.json'));
    await file.parent.create(recursive: true);
    await file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(session)}\n',
    );

    if (json) {
      _out.writeln(jsonEncode({...session, 'file': file.path}));
      return ExitCodes.ok;
    }
    _out.writeln(
      agentPrompt(
        root: root,
        week: weekNo,
        wall: wallNo,
        designer: name,
        batchSize: batchSize,
        preview: preview,
        sessionFile: file.path,
      ),
    );
    _out.writeln(_ui.dim('Saved ${file.path}'));
    return ExitCodes.ok;
  }
}

/// The starting prompt for an AI agent running one design session.
String agentPrompt({
  required ThemeRoot root,
  required String week,
  required String wall,
  required String designer,
  required int batchSize,
  required bool preview,
  required String sessionFile,
}) {
  final approval = preview
      ? 'For each theme, build it with a preview, show the lockscreen and home '
            'pictures, and wait for the designer to approve before saving the '
            'spec. Start the next theme only after approval.'
      : 'Build each theme and save its spec without waiting for approval.';
  return '''
Design $batchSize themes for $designer.
- Session file: $sessionFile
- Wallpapers: ${root.wallFolder(wall)} (set workspace.week to "$week" and workspace.folder to "$wall").
- Save themes to: ${root.weekDir(week)}
- Before designing, call get_rules and follow the designer's rules.
- $approval
- Stop after $batchSize themes and report what was saved.''';
}
