import 'package:flutter/foundation.dart';

import 'api/models.dart';
import 'api/xiaomi_api.dart';
import 'home_widget_sync.dart';
import 'session_store.dart';
import 'stats_db.dart';

class SyncResult {
  const SyncResult(this.profileId, {this.error, this.needsLogin = false, this.skipped = false});
  final String profileId;
  final String? error;
  final bool needsLogin;
  final bool skipped;
  bool get ok => error == null;
}

/// Pulls Xiaomi's data center into the local history. Xiaomi refreshes once
/// a day, so a profile whose `dataDate` hasn't moved is not re-fetched.
class SyncService {
  SyncService(this.db, this.sessions);
  final StatsDb db;
  final SessionStore sessions;

  static const _workers = 6;

  /// Runs [task] over [items] with at most [_workers] requests in flight.
  static Future<void> _pool<T>(List<T> items, Future<void> Function(T) task) async {
    var next = 0;
    Future<void> worker() async {
      while (next < items.length) {
        await task(items[next++]);
      }
    }

    await Future.wait([for (var i = 0; i < _workers; i++) worker()]);
  }

  Future<List<SyncResult>> syncAll({
    bool force = false,
    void Function(String)? onProgress,
    void Function()? onDataReady,
  }) async {
    final out = <SyncResult>[];
    for (final p in await db.profiles()) {
      if (p.needsLogin) {
        out.add(SyncResult(p.id, error: 'Sign in again', needsLogin: true));
        continue;
      }
      out.add(await syncProfile(p, force: force, onProgress: onProgress, onDataReady: onDataReady));
    }
    try {
      await HomeWidgetSync.update(db);
    } catch (_) {}
    return out;
  }

  Future<SyncResult> syncProfile(
    Profile p, {
    bool force = false,
    void Function(String)? onProgress,
    void Function()? onDataReady,
  }) async {
    void step(String s) {
      debugPrint('[sync ${p.name}] $s');
      onProgress?.call('${p.name}: $s');
    }

    final api = XiaomiApi(sessions.jar(p.id));
    try {
      step('overview');
      final o90 = await api.overview(90);
      final dataDate = o90.dataDate;
      final missingDaily = await db.productsWithoutDaily(p.id);
      if (!force && dataDate != null && dataDate == p.lastDataDate && missingDaily.isEmpty) {
        await db.markSync(p.id, dataDate: dataDate, needsLogin: false);
        step('up to date');
        return SyncResult(p.id, skipped: true);
      }
      await db.saveOverview(p.id, 90, o90);
      for (final period in const [7, 30]) {
        await db.saveOverview(p.id, period, await api.overview(period));
      }
      // Record dataDate and sync timestamp immediately so this account is live!
      await db.markSync(p.id, dataDate: dataDate, needsLogin: false);
      onDataReady?.call();

      step('theme list');
      final themes = await api.allThemes(90);
      await db.saveThemes(p.id, themes.rows);
      onDataReady?.call();

      // Collect themes to sync:
      // 1. ALL paid themes (priceInCent > 0)
      // 2. All themes with downloads > 0
      final targetThemesMap = <String, ThemeRow>{};

      for (final t in themes.rows) {
        if ((t.priceInCent ?? 0) > 0) {
          targetThemesMap[t.productId] = t;
        }
      }

      final withDownloads = [for (final t in themes.rows) if (t.downloads > 0) t];
      withDownloads.sort((a, b) => b.downloads.compareTo(a.downloads));

      final limit = themes.rows.length <= 300 ? withDownloads.length : 150;
      for (final t in withDownloads.take(limit)) {
        targetThemesMap[t.productId] = t;
      }

      final themesToSync = targetThemesMap.values.toList();
      var done = 0;
      await _pool(themesToSync, (t) async {
        try {
          final d = await api.themeDetail(t.productId, 90);
          await db.saveThemeDetail(p.id, dataDate ?? themes.dataDate ?? 0, d, t.productId);
        } on AuthExpired {
          rethrow;
        } catch (e) {
          debugPrint('[sync ${p.name}] theme ${t.productId}: $e');
        }
        step('themes ${++done}/${themesToSync.length}');
      });
      onDataReady?.call();

      // Sync covers for top themes first
      final missing = (await db.productsWithoutCover(p.id)).toList();
      final topMissing = [
        for (final t in themesToSync)
          if (missing.contains(t.productId)) t.productId,
      ];
      done = 0;
      await _pool(topMissing, (id) async {
        try {
          final url = await api.coverUrl(id);
          if (url != null) await db.saveCover(p.id, id, url);
        } catch (_) {}
        if (++done % 10 == 0) step('covers $done/${topMissing.length}');
      });
      onDataReady?.call();

      step('done');
      await db.markSync(p.id, dataDate: dataDate, needsLogin: false);
      return SyncResult(p.id);
    } on AuthExpired {
      await db.markSync(p.id, error: 'Session expired', needsLogin: true);
      return SyncResult(p.id, error: 'Session expired', needsLogin: true);
    } catch (e) {
      debugPrint('[sync ${p.name}] failed: $e');
      await db.markSync(p.id, error: '$e');
      return SyncResult(p.id, error: '$e');
    }
  }
}
