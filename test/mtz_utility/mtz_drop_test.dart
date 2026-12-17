import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_pack_service.dart';
import 'package:miui_icon_generator/mtz_utility/presentation/providers/mtz_utility_providers.dart';
import 'package:miui_icon_generator/theme_editor/presentation/providers/service_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dropping an .mtz switches the folder name to the file name', () async {
    final tmp = Directory.systemTemp.createTempSync('mtz_drop_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final src = Directory(p.join(tmp.path, 'src'))..createSync();
    File(p.join(src.path, 'description.xml')).writeAsStringSync('<m/>');
    final mtz = p.join(tmp.path, 'incoming', 'Neon Dream.mtz');
    await const MtzPackService().pack(stagingDir: src.path, outputPath: mtz);

    SharedPreferences.setMockInitialValues({
      'mtz_util_root': p.join(tmp.path, 'root'),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(mtzUtilityProvider.notifier);
    await notifier.addDropped([mtz]);

    final s = container.read(mtzUtilityProvider);
    expect(s.message, startsWith('Extracted'));
    expect(s.name, 'Neon Dream');
    expect(s.folderName, 'Neon Dream');
    expect(s.hasMtz, isTrue);
    expect(s.entries.map((e) => e.name), contains('description.xml'));
  });
}
