import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'android_hub/hub_home.dart';
import 'android_hub/theme_stats/state/providers.dart' as ts;
import 'android_hub/theme_stats/theme_stats_module.dart' show openThemeStatsDb;

/// Android entry point: only the dashboards hub. Building with
/// `-t lib/main_android.dart` keeps the desktop editor code out of the APK.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final statsDb = await openThemeStatsDb();
  runApp(ProviderScope(
    overrides: [ts.dbProvider.overrideWithValue(statsDb)],
    child: const AndroidHubApp(),
  ));
}
