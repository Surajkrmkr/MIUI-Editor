import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../hub_background.dart';
import 'drive_backup.dart';
import 'session_store.dart';
import 'stats_db.dart';
import 'sync_service.dart';

const _dailyTask = 'daily-sync';

/// Background entry point (runs in its own isolate).
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, _) async {
    WidgetsFlutterBinding.ensureInitialized();
    if (isHubTask(task)) {
      await runHubTask(task);
      return true;
    }
    final db = await StatsDb.open();
    final results = await SyncService(db, SessionStore()).syncAll();
    final drive = DriveBackup(db);
    final autoBackup = await drive.isAutoBackupEnabled();
    final email = await drive.connectedEmail();
    if (autoBackup && email != null && results.any((r) => r.ok && !r.skipped) && DriveBackup.configured) {
      try {
        await drive.backup(interactive: false);
      } catch (_) {}
    }
    // No close(): sqflite shares this connection with the app when it is open.
    return true;
  });
}

abstract final class BackgroundSync {
  static Future<void> init() async {
    await Workmanager().initialize(backgroundDispatcher);
    // Xiaomi publishes yesterday's numbers once a day (GMT+8); checking every
    // 12h keeps the history current while staying a light, polite client.
    await Workmanager().registerPeriodicTask(
      _dailyTask,
      _dailyTask,
      frequency: const Duration(hours: 12),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }
}
