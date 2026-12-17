import 'dart:io';

import 'package:path/path.dart' as p;

class StagingService {
  const StagingService();

  static const defaultName = 'temp';

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  static String sanitizeName(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return defaultName;
    }
    return cleaned;
  }

  String stagingDir(String root, String name) =>
      p.join(root, sanitizeName(name));

  /// Theme folders under [root], with the default name always first.
  List<String> listThemes(String root) {
    final dir = Directory(root);
    final names = <String>{defaultName};
    if (dir.existsSync()) {
      for (final e in dir.listSync(followLinks: false)) {
        final name = p.basename(e.path);
        if (e is Directory && !name.startsWith('.')) names.add(name);
      }
    }
    final rest = names.where((n) => n != defaultName).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [defaultName, ...rest];
  }

  /// Copies [sources] into [stagingDir], overwriting same-named files.
  /// Sources that are missing or contain the staging folder are skipped.
  Future<({int copied, int skipped})> copyInto(
    String stagingDir,
    List<String> sources,
  ) async {
    await Directory(stagingDir).create(recursive: true);
    var copied = 0;
    var skipped = 0;
    for (final src in sources) {
      final type = FileSystemEntity.typeSync(src, followLinks: false);
      final isSelfRelated =
          p.equals(src, stagingDir) ||
          p.isWithin(src, stagingDir) ||
          p.isWithin(stagingDir, src);
      if (type == FileSystemEntityType.notFound || isSelfRelated) {
        skipped++;
        continue;
      }
      final dest = p.join(stagingDir, p.basename(src));
      if (type == FileSystemEntityType.directory) {
        await _copyDir(Directory(src), Directory(dest));
      } else {
        await File(src).copy(dest);
      }
      copied++;
    }
    return (copied: copied, skipped: skipped);
  }

  /// Names of the top-level entries, folders first.
  List<StagedEntry> list(String stagingDir) {
    final dir = Directory(stagingDir);
    if (!dir.existsSync()) return const [];
    final entries = [
      for (final e in dir.listSync(followLinks: false))
        if (p.basename(e.path) != '.DS_Store')
          StagedEntry(
            name: p.basename(e.path),
            isDirectory: e is Directory,
            bytes: _sizeOf(e),
          ),
    ];
    entries.sort((a, b) {
      if (a.isDirectory != b.isDirectory) return a.isDirectory ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return entries;
  }

  Future<void> remove(String stagingDir, String entryName) async {
    final path = p.join(stagingDir, entryName);
    final type = FileSystemEntity.typeSync(path, followLinks: false);
    if (type == FileSystemEntityType.directory) {
      await Directory(path).delete(recursive: true);
    } else if (type != FileSystemEntityType.notFound) {
      await File(path).delete();
    }
  }

  Future<void> clear(String stagingDir) async {
    final dir = Directory(stagingDir);
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  Future<void> _copyDir(Directory from, Directory to) async {
    await to.create(recursive: true);
    await for (final e in from.list(followLinks: false)) {
      final dest = p.join(to.path, p.basename(e.path));
      if (e is Directory) {
        await _copyDir(e, Directory(dest));
      } else if (e is File) {
        await e.copy(dest);
      }
    }
  }

  int _sizeOf(FileSystemEntity e) {
    if (e is File) return e.lengthSync();
    if (e is! Directory) return 0;
    var total = 0;
    for (final f in e.listSync(recursive: true, followLinks: false)) {
      if (f is File) total += f.lengthSync();
    }
    return total;
  }
}

class StagedEntry {
  const StagedEntry({
    required this.name,
    required this.isDirectory,
    required this.bytes,
  });

  final String name;
  final bool isDirectory;
  final int bytes;
}
