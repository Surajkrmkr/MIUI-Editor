import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import 'mtz_pack_service.dart';

/// Unpacks an .mtz into a folder, expanding each extensionless module zip so
/// the folder can be edited and packed again by [MtzPackService].
class MtzExtractService {
  const MtzExtractService();

  /// Replaces [outDir] with the contents of [mtzPath].
  Future<void> extract(String mtzPath, String outDir) async {
    if (!await _isZip(File(mtzPath))) {
      throw MtzPackException('${p.basename(mtzPath)} is not a valid .mtz.');
    }
    final dir = Directory(outDir);
    if (dir.existsSync()) await dir.delete(recursive: true);
    try {
      await dir.create(recursive: true);
      await _unzip(mtzPath, outDir);
      for (final e in dir.listSync(followLinks: false)) {
        if (e is! File || p.basename(e.path).contains('.')) continue;
        if (!await _isZip(e)) continue;
        final moved = '${e.path}.extracting';
        await e.rename(moved);
        await _unzip(moved, e.path);
        await File(moved).delete();
      }
    } catch (e) {
      throw MtzPackException('Could not extract ${p.basename(mtzPath)}: $e');
    }
  }

  Future<void> _unzip(String zipPath, String outDir) async {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeStream(input);
      await extractArchiveToDisk(archive, outDir);
      await archive.clear();
    } finally {
      await input.close();
    }
  }

  Future<bool> _isZip(File f) async {
    final head = await f.openRead(0, 4).expand((b) => b).toList();
    return head.length == 4 &&
        head[0] == 0x50 &&
        head[1] == 0x4B &&
        head[2] == 0x03 &&
        head[3] == 0x04;
  }
}
