import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_pack_service.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/staging_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('mtz_util_test_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  group('StagingService', () {
    const svc = StagingService();

    test('sanitizeName falls back to temp', () {
      expect(StagingService.sanitizeName('  '), 'temp');
      expect(StagingService.sanitizeName('..'), 'temp');
      expect(StagingService.sanitizeName('a/b'), 'a_b');
    });

    test('copies nested folders, overwrites, skips self', () async {
      final src = Directory(p.join(tmp.path, 'src', 'lockscreen', 'advance'))
        ..createSync(recursive: true);
      File(p.join(src.path, 'a.xml')).writeAsStringSync('v1');
      final staging = p.join(tmp.path, 'root', 'temp');
      final lockSrc = p.join(tmp.path, 'src', 'lockscreen');

      var r = await svc.copyInto(staging, [lockSrc]);
      expect(r.copied, 1);
      File(p.join(src.path, 'a.xml')).writeAsStringSync('v2');
      await svc.copyInto(staging, [lockSrc]);
      expect(
        File(
          p.join(staging, 'lockscreen', 'advance', 'a.xml'),
        ).readAsStringSync(),
        'v2',
      );

      r = await svc.copyInto(staging, [staging, p.join(tmp.path, 'missing')]);
      expect(r.copied, 0);
      expect(r.skipped, 2);

      await svc.clear(staging);
      expect(svc.list(staging), isEmpty);
    });
  });

  test('MtzPackService nests non-flat folders as extensionless zips', () async {
    final staging = Directory(p.join(tmp.path, 'temp'))..createSync();
    File(p.join(staging.path, 'description.xml')).writeAsStringSync('<m/>');
    File(p.join(staging.path, '.DS_Store')).writeAsStringSync('x');
    Directory(p.join(staging.path, 'wallpaper')).createSync();
    File(p.join(staging.path, 'wallpaper', 'a.jpg')).writeAsStringSync('img');
    Directory(
      p.join(staging.path, 'lockscreen', 'advance'),
    ).createSync(recursive: true);
    File(
      p.join(staging.path, 'lockscreen', 'advance', 'm.xml'),
    ).writeAsStringSync('<l/>');

    final out = p.join(tmp.path, 'temp.mtz');
    await const MtzPackService().pack(
      stagingDir: staging.path,
      outputPath: out,
    );

    final names = ZipDecoder()
        .decodeBytes(File(out).readAsBytesSync())
        .files
        .where((f) => f.isFile)
        .map((f) => f.name)
        .toSet();
    expect(names, {'description.xml', 'wallpaper/a.jpg', 'lockscreen'});

    final nested = ZipDecoder().decodeBytes(
      ZipDecoder()
              .decodeBytes(File(out).readAsBytesSync())
              .findFile('lockscreen')!
              .content
          as List<int>,
    );
    expect(nested.files.where((f) => f.isFile).map((f) => f.name), [
      'advance/m.xml',
    ]);
  });

  test('MtzPackService rejects empty staging', () {
    expect(
      const MtzPackService().pack(
        stagingDir: p.join(tmp.path, 'none'),
        outputPath: p.join(tmp.path, 'x.mtz'),
      ),
      throwsA(isA<MtzPackException>()),
    );
  });
}
