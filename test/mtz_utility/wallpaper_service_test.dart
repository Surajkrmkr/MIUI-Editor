import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_pack_service.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/wallpaper_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('mtz_wall_test_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('replaces both wallpapers and converts non-jpeg input', () async {
    final staging = p.join(tmp.path, 'temp');
    final wall = Directory(p.join(staging, 'wallpaper'))
      ..createSync(recursive: true);
    File(p.join(wall.path, 'default_wallpaper.jpg')).writeAsStringSync('old');
    File(
      p.join(wall.path, 'default_lock_wallpaper.png'),
    ).writeAsStringSync('old');
    File(p.join(wall.path, 'other.jpg')).writeAsStringSync('keep');

    final png = File(p.join(tmp.path, 'new.png'))
      ..writeAsBytesSync(img.encodePng(img.Image(width: 8, height: 8)));
    await const WallpaperService().replace(staging, png.path);

    for (final n in ['default_wallpaper.jpg', 'default_lock_wallpaper.jpg']) {
      final bytes = File(p.join(wall.path, n)).readAsBytesSync();
      expect(bytes.take(2), [0xFF, 0xD8]);
    }
    expect(
      File(p.join(wall.path, 'default_lock_wallpaper.png')).existsSync(),
      isFalse,
    );
    expect(File(p.join(wall.path, 'other.jpg')).readAsStringSync(), 'keep');
  });

  test('rejects non-image files', () {
    final txt = File(p.join(tmp.path, 'a.txt'))..writeAsStringSync('x');
    expect(
      const WallpaperService().replace(p.join(tmp.path, 's'), txt.path),
      throwsA(isA<MtzPackException>()),
    );
  });
}
