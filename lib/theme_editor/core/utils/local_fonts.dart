import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:theme_core/theme_core.dart'
    show FontRef, findFontFile, savedFontsDirs;

import 'remote_fonts.dart';

abstract final class LocalFonts {
  static final _loads = <String, Future<void>>{};
  static final _named = <String, Future<void>>{};

  /// Loads a plain family name the way the theme CLI resolves it: a file of
  /// that name in the saved fonts folders, else the font API's font.
  static void ensureNamed(String family) {
    _named.putIfAbsent(family, () async {
      final file = findFontFile(family, savedFontsDirs());
      if (file == null) return RemoteFonts.ensureApiFont(family);
      try {
        final loader = FontLoader(family);
        loader.addFont(File(file).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      } catch (error) {
        debugPrint('Could not load font $family from $file: $error');
        RemoteFonts.ensureApiFont(family);
      }
    });
  }

  static String storageKey(String filePath) =>
      'lf:${Uri.file(path.normalize(path.absolute(filePath)))}';

  static Uri? parse(String key) {
    if (!key.startsWith('lf:')) return null;
    final uri = Uri.tryParse(key.substring(3));
    return uri != null &&
            uri.scheme == 'file' &&
            uri.host.isEmpty &&
            uri.path.startsWith('/')
        ? uri
        : null;
  }

  static String family(Uri uri) => FontRef.parse('lf:$uri').family;

  static String displayName(Uri uri) =>
      path.basenameWithoutExtension(uri.toFilePath());

  static Future<List<String>> scan(String folder) async {
    final files = <String>[];
    await for (final entity in Directory(
      folder,
    ).list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final extension = path.extension(entity.path).toLowerCase();
      if (extension == '.ttf' || extension == '.otf') {
        files.add(path.normalize(path.absolute(entity.path)));
      }
    }
    files.sort((first, second) => first.compareTo(second));
    return files;
  }

  static Future<void> ensureKey(String key) {
    final uri = parse(key);
    if (uri == null) {
      return Future.error(const FormatException('Invalid local font'));
    }
    return _loads.putIfAbsent(key, () async {
      try {
        final bytes = await File.fromUri(uri).readAsBytes();
        final loader = FontLoader(family(uri));
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
      } catch (_) {
        _loads.remove(key);
        rethrow;
      }
    });
  }

  static void ensurePreview(String key) {
    unawaited(
      ensureKey(key).catchError((Object error) {
        debugPrint('Could not load local font: $error');
      }),
    );
  }
}
