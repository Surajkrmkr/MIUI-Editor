import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../config/mtz_settings.dart';

class MtzPackException implements Exception {
  const MtzPackException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Packs a staged folder into an .mtz using the same layout as the theme
/// editor: files and [flatDirs] stay at the root, every other folder becomes an
/// extensionless nested zip with no folder name at its root.
class MtzPackService {
  const MtzPackService({this.flatDirs = MtzSettings.flatDirs});

  final Set<String> flatDirs;

  /// Writes the archive to [outputPath] and returns it.
  Future<String> pack({
    required String stagingDir,
    required String outputPath,
  }) async {
    final source = Directory(stagingDir);
    if (!source.existsSync()) {
      throw const MtzPackException('Nothing staged yet. Drop files first.');
    }
    final entries = source
        .listSync(followLinks: false)
        .where((e) => !_ignored(e.path))
        .toList();
    if (entries.isEmpty) {
      throw const MtzPackException('Nothing staged yet. Drop files first.');
    }

    final temp = await Directory.systemTemp.createTemp('mtz_pack_');
    final out = File(outputPath);
    ZipFileEncoder? encoder;
    try {
      if (out.existsSync()) await out.delete();
      await out.parent.create(recursive: true);
      encoder = ZipFileEncoder()..create(outputPath);

      for (final entry in entries) {
        final name = p.basename(entry.path);
        if (entry is File) {
          await encoder.addFile(entry, name);
        } else if (entry is Directory && flatDirs.contains(name)) {
          await _addTree(encoder, entry, prefix: name);
        } else if (entry is Directory) {
          final sub = p.join(temp.path, name);
          final subEnc = ZipFileEncoder()..create(sub);
          await _addTree(subEnc, entry);
          await subEnc.close();
          await encoder.addFile(File(sub), name);
        }
      }
      await encoder.close();
      encoder = null;
      return outputPath;
    } catch (e) {
      await encoder?.close();
      if (out.existsSync()) await out.delete();
      throw MtzPackException('Pack failed: $e');
    } finally {
      await temp.delete(recursive: true);
    }
  }

  Future<void> _addTree(
    ZipFileEncoder enc,
    Directory dir, {
    String prefix = '',
  }) async {
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (_ignored(e.path)) continue;
      final rel = p.posix.joinAll(p.split(p.relative(e.path, from: dir.path)));
      final name = prefix.isEmpty ? rel : '$prefix/$rel';
      if (e is File) {
        await enc.addFile(e, name);
      } else if (e is Directory) {
        enc.addArchiveFile(ArchiveFile.directory(name));
      }
    }
  }

  bool _ignored(String path) => p.basename(path) == '.DS_Store';
}
