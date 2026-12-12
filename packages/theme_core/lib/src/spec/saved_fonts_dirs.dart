import 'dart:io';

import 'package:path/path.dart' as p;

/// The font folders the designer chose once (in the editor, or through the
/// `set_fonts_dir` tool), kept in `~/.theme-cli/fonts_dirs.txt`, one per line.
File? _file() {
  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  return home == null || home.isEmpty
      ? null
      : File(p.join(home, '.theme-cli', 'fonts_dirs.txt'));
}

/// The saved folders that still exist; empty when none was saved.
List<String> savedFontsDirs() {
  final f = _file();
  if (f == null || !f.existsSync()) return const [];
  return [
    for (final line in f.readAsLinesSync())
      if (line.trim().isNotEmpty && Directory(line.trim()).existsSync())
        p.normalize(line.trim()),
  ];
}

/// Saves [folder] as the font folder, in front of the folders saved before.
/// Returns false when it is not a folder or the file cannot be written.
bool saveFontsDir(String folder) {
  final f = _file();
  final dir = p.normalize(p.absolute(folder));
  if (f == null || !Directory(dir).existsSync()) return false;
  try {
    f.parent.createSync(recursive: true);
    final rest = savedFontsDirs().where((d) => d != dir);
    f.writeAsStringSync('${[dir, ...rest].join('\n')}\n');
    return true;
  } on FileSystemException {
    return false;
  }
}

/// [dirs] followed by the saved folders, without repeats.
List<String> withSavedFontsDirs(Iterable<String> dirs) => {
  ...dirs,
  ...savedFontsDirs(),
}.toList();
