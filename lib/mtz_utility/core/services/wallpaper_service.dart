import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'mtz_pack_service.dart';

/// Replaces the home and lock wallpapers inside a staged theme's `wallpaper/`.
class WallpaperService {
  const WallpaperService();

  static const baseNames = ['default_wallpaper', 'default_lock_wallpaper'];
  static const _imageExts = {'.jpg', '.jpeg', '.png', '.webp', '.bmp', '.gif'};

  static bool isImage(String path) =>
      _imageExts.contains(p.extension(path).toLowerCase());

  static String homeWallpaper(String stagingDir) =>
      p.join(stagingDir, 'wallpaper', '${baseNames.first}.jpg');

  Future<void> replace(String stagingDir, String imagePath) async {
    if (!isImage(imagePath)) {
      throw const MtzPackException('Drop an image file (jpg, png, webp).');
    }
    final isJpeg = const {
      '.jpg',
      '.jpeg',
    }.contains(p.extension(imagePath).toLowerCase());
    final bytes = await File(imagePath).readAsBytes();
    final jpeg = isJpeg ? bytes : await Isolate.run(() => _toJpeg(bytes));

    final dir = Directory(p.join(stagingDir, 'wallpaper'));
    await dir.create(recursive: true);
    for (final e in dir.listSync(followLinks: false)) {
      final name = p.basenameWithoutExtension(e.path);
      if (e is File && baseNames.contains(name)) await e.delete();
    }
    for (final name in baseNames) {
      await File(p.join(dir.path, '$name.jpg')).writeAsBytes(jpeg);
    }
  }

  static Uint8List _toJpeg(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const MtzPackException('Could not read that image.');
    }
    return Uint8List.fromList(img.encodeJpg(decoded, quality: 95));
  }
}
