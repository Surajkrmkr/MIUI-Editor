import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_extract_service.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_pack_service.dart';
import 'package:path/path.dart' as p;

void main() {
  test('extract expands module zips and round-trips through pack', () async {
    final tmp = Directory.systemTemp.createTempSync('mtz_extract_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final src = Directory(p.join(tmp.path, 'src'))..createSync();
    File(p.join(src.path, 'description.xml')).writeAsStringSync('<m/>');
    Directory(p.join(src.path, 'wallpaper')).createSync();
    File(p.join(src.path, 'wallpaper', 'a.jpg')).writeAsStringSync('img');
    Directory(
      p.join(src.path, 'lockscreen', 'advance'),
    ).createSync(recursive: true);
    File(
      p.join(src.path, 'lockscreen', 'advance', 'm.xml'),
    ).writeAsStringSync('<l/>');

    final mtz = p.join(tmp.path, 'My Theme.mtz');
    await const MtzPackService().pack(stagingDir: src.path, outputPath: mtz);

    final out = p.join(tmp.path, 'out');
    await const MtzExtractService().extract(mtz, out);

    expect(File(p.join(out, 'description.xml')).existsSync(), isTrue);
    expect(File(p.join(out, 'wallpaper', 'a.jpg')).existsSync(), isTrue);
    expect(
      File(p.join(out, 'lockscreen', 'advance', 'm.xml')).readAsStringSync(),
      '<l/>',
    );
  });

  test('extract reports a non-zip file', () async {
    final tmp = Directory.systemTemp.createTempSync('mtz_extract_bad_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final bad = File(p.join(tmp.path, 'bad.mtz'))..writeAsStringSync('nope');
    expect(
      const MtzExtractService().extract(bad.path, p.join(tmp.path, 'o')),
      throwsA(isA<MtzPackException>()),
    );
  });
}
