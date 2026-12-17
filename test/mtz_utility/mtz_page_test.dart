import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miui_icon_generator/mtz_utility/core/services/mtz_pack_service.dart';
import 'package:miui_icon_generator/mtz_utility/presentation/pages/mtz_utility_page.dart';
import 'package:miui_icon_generator/mtz_utility/presentation/providers/mtz_utility_providers.dart';
import 'package:miui_icon_generator/theme_editor/presentation/providers/service_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('name field shows the dropped mtz name', (tester) async {
    late Directory tmp;
    late String mtz;
    late SharedPreferences prefs;
    await tester.runAsync(() async {
      tmp = Directory.systemTemp.createTempSync('mtz_page_test_');
      final src = Directory(p.join(tmp.path, 'src'))..createSync();
      File(p.join(src.path, 'description.xml')).writeAsStringSync('<m/>');
      mtz = p.join(tmp.path, 'incoming', 'Neon Dream.mtz');
      await const MtzPackService().pack(stagingDir: src.path, outputPath: mtz);
      SharedPreferences.setMockInitialValues({
        'mtz_util_root': p.join(tmp.path, 'root'),
      });
      prefs = await SharedPreferences.getInstance();
    });
    addTearDown(() => tmp.deleteSync(recursive: true));

    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MtzUtilityPage()),
      ),
    );

    await tester.runAsync(
      () => container.read(mtzUtilityProvider.notifier).addDropped([mtz]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Neon Dream'), findsWidgets);
    expect(find.text('description.xml'), findsOneWidget);
    final shown = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextFormField),
        matching: find.byType(EditableText),
      ),
    );
    expect(shown.controller.text, 'Neon Dream');
    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.initialValue, 'Neon Dream');
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide layout renders without overflow', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'mtz_util_root': Directory.systemTemp.path,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: MtzUtilityPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Drop files here'), findsOneWidget);
    expect(find.text('Pack & Apply'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
