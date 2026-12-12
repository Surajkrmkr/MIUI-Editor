import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/dates.dart';
import '../data/api/models.dart';
import '../data/api/xiaomi_api.dart';
import '../data/drive_backup.dart';
import '../data/home_widget_sync.dart';
import '../data/session_store.dart';
import '../data/stats_db.dart';
import '../data/sync_service.dart';

/// Overridden in `main` with the opened database.
final dbProvider = Provider<StatsDb>((_) => throw UnimplementedError());
final sessionsProvider = Provider((_) => SessionStore());
final syncServiceProvider =
    Provider((ref) => SyncService(ref.watch(dbProvider), ref.watch(sessionsProvider)));
final driveProvider = Provider((ref) => DriveBackup(ref.watch(dbProvider)));

class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'app_theme_mode';
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final mode = await _storage.read(key: _key);
    if (mode == 'dark') state = ThemeMode.dark;
    if (mode == 'light') state = ThemeMode.light;
    if (mode == 'system') state = ThemeMode.system;
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final val = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await _storage.write(key: _key, value: val);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Bumped whenever stored data changes so every view reloads.
class DataVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataVersionProvider = NotifierProvider<DataVersion, int>(DataVersion.new);

final profilesProvider = FutureProvider<List<Profile>>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final list = await db.profiles();
  final out = <Profile>[];
  for (final p in list) {
    if (p.avatar.isEmpty) {
      final cover = await db.profileTopCover(p.id);
      if (cover != null && cover.isNotEmpty) {
        out.add(Profile(
          id: p.id,
          name: p.name,
          designerId: p.designerId,
          avatar: cover,
          needsLogin: p.needsLogin,
          lastSync: p.lastSync,
          lastDataDate: p.lastDataDate,
          lastError: p.lastError,
        ));
        continue;
      }
    }
    out.add(p);
  }
  return out;
});

class DisabledProfilesController extends Notifier<Set<String>> {
  static const _key = 'disabled_profile_ids';
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  @override
  Set<String> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    final raw = await _storage.read(key: _key);
    if (raw != null && raw.isNotEmpty) {
      state = raw.split(',').where((s) => s.isNotEmpty).toSet();
    }
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final next = Set<String>.from(state);
    if (enabled) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
    await _storage.write(key: _key, value: next.join(','));
    ref.read(dataVersionProvider.notifier).bump();
    if (ref.read(selectedProfileProvider) == id && !enabled) {
      ref.read(selectedProfileProvider.notifier).select(null);
    }
    try {
      await HomeWidgetSync.update(
        ref.read(dbProvider),
        disabledIds: next,
        sessions: ref.read(sessionsProvider),
      );
    } catch (_) {}
  }

  bool isProfileEnabled(String id) => !state.contains(id);
}

final disabledProfilesProvider =
    NotifierProvider<DisabledProfilesController, Set<String>>(DisabledProfilesController.new);

final visibleProfilesProvider = FutureProvider<List<Profile>>((ref) async {
  ref.watch(dataVersionProvider);
  final all = await ref.watch(profilesProvider.future);
  final disabled = ref.watch(disabledProfilesProvider);
  return all.where((p) => !disabled.contains(p.id)).toList();
});

/// `null` means all accounts combined.
class SelectedProfile extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String? id) => state = id;
}

final selectedProfileProvider =
    NotifierProvider<SelectedProfile, String?>(SelectedProfile.new);

enum Period {
  d7('7D', 7),
  d30('30D', 30),
  d90('90D', 90),
  y1('1Y', 365),
  all('All', 0);

  const Period(this.label, this.days);
  final String label;
  final int days;
  bool get fromApi => days > 0 && days <= 90;
}

class SelectedPeriod extends Notifier<Period> {
  @override
  Period build() => Period.d30;
  void select(Period p) => state = p;
}

final periodProvider = NotifierProvider<SelectedPeriod, Period>(SelectedPeriod.new);

enum PriceFilter {
  all('All'),
  free('Free'),
  p05(r'$0.50'),
  p10(r'$1.00'),
  p15(r'$1.50'),
  p20(r'$2.00+');

  const PriceFilter(this.label);
  final String label;

  bool matches(int priceCent) {
    switch (this) {
      case PriceFilter.all:
        return true;
      case PriceFilter.free:
        return priceCent == 0;
      case PriceFilter.p05:
        return priceCent > 0 && priceCent <= 50;
      case PriceFilter.p10:
        return priceCent > 50 && priceCent <= 100;
      case PriceFilter.p15:
        return priceCent > 100 && priceCent <= 150;
      case PriceFilter.p20:
        return priceCent > 150;
    }
  }
}

class SelectedPriceFilter extends Notifier<PriceFilter> {
  @override
  PriceFilter build() => PriceFilter.all;
  void select(PriceFilter filter) => state = filter;
}

final priceFilterProvider =
    NotifierProvider<SelectedPriceFilter, PriceFilter>(SelectedPriceFilter.new);

class TopDesigner {
  const TopDesigner({
    required this.profile,
    required this.weeklyDownloads,
    required this.sharePercent,
    this.topThemeTitle,
    this.topThemeCover,
  });

  final Profile profile;
  final int weeklyDownloads;
  final double sharePercent;
  final String? topThemeTitle;
  final String? topThemeCover;
}

final weeklyTopDesignerProvider = FutureProvider<TopDesigner?>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  if (profiles.isEmpty) return null;

  final allIds = [for (final p in profiles) p.id];
  final latestDate = await db.latestDate(allIds);
  if (latestDate == null) return null;

  final weekFrom = Ymd.addDays(latestDate, -6);
  final weekTo = latestDate;

  Profile? bestProfile;
  var bestDownloads = -1;
  var totalAllDownloads = 0;

  for (final p in profiles) {
    final downloads = await db.total([p.id], weekFrom, weekTo);
    totalAllDownloads += downloads;
    if (downloads > bestDownloads) {
      bestDownloads = downloads;
      bestProfile = p;
    }
  }

  if (bestProfile == null) return null;

  final topThemes = await db.themeStats([bestProfile.id], weekFrom, weekTo, weekFrom, weekTo);
  final topTheme = topThemes.firstOrNull;
  final share = totalAllDownloads > 0 ? (bestDownloads / totalAllDownloads) * 100 : 100.0;

  return TopDesigner(
    profile: bestProfile,
    weeklyDownloads: bestDownloads,
    sharePercent: share,
    topThemeTitle: topTheme?.name,
    topThemeCover: topTheme?.cover ?? (bestProfile.avatar.isNotEmpty ? bestProfile.avatar : null),
  );
});

class Range {
  const Range(this.from, this.to, this.prevFrom, this.prevTo);
  final int from, to, prevFrom, prevTo;
  int get days => Ymd.toDate(to).difference(Ymd.toDate(from)).inDays + 1;
}

class DashboardData {
  const DashboardData({
    required this.ids,
    required this.range,
    required this.series,
    required this.downloads,
    required this.change,
    required this.users,
    required this.userChange,
    required this.lastDay,
    required this.lastDayValue,
    required this.lastDayChange,
    required this.trackingSince,
    required this.allThemes,
    required this.topThemes,
  });

  final List<String> ids;
  final Range? range;
  final List<(int, int)> series;
  final int downloads;
  final double? change;
  final int? users;
  final double? userChange;
  final int? lastDay;
  final int lastDayValue;
  final double? lastDayChange;
  final int? trackingSince;
  final List<ThemeStat> allThemes;
  final List<ThemeStat> topThemes;

  bool get empty => lastDay == null;
}

List<String> scopeIds(List<Profile> visible, String? selected) {
  if (selected != null && visible.any((p) => p.id == selected)) {
    return [selected];
  }
  return [for (final p in visible) p.id];
}

Future<Range?> rangeFor(StatsDb db, List<String> ids, Period period) async {
  if (ids.isEmpty) return null;
  final last = await db.latestDate(ids);
  if (last == null) return null;
  final first = await db.firstDate(ids) ?? last;
  final from = period == Period.all ? first : Ymd.addDays(last, -(period.days - 1));
  final span = Ymd.toDate(last).difference(Ymd.toDate(from)).inDays + 1;
  return Range(from, last, Ymd.addDays(from, -span), Ymd.addDays(from, -1));
}

double? _change(int cur, int prev) => prev == 0 ? null : (cur - prev) / prev * 100;

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  if (ids.isEmpty) {
    return const DashboardData(
      ids: [], range: null, series: [], downloads: 0, change: null,
      users: null, userChange: null, lastDay: null, lastDayValue: 0,
      lastDayChange: null, trackingSince: null, allThemes: [], topThemes: [],
    );
  }
  final period = ref.watch(periodProvider);
  final range = await rangeFor(db, ids, period);
  if (range == null) {
    return DashboardData(
      ids: ids, range: null, series: const [], downloads: 0, change: null,
      users: null, userChange: null, lastDay: null, lastDayValue: 0,
      lastDayChange: null, trackingSince: null, allThemes: const [], topThemes: const [],
    );
  }
  final raw = await db.series(ids, range.from, range.to);
  final series = <(int, int)>[];
  for (var d = range.from; d <= range.to; d = Ymd.addDays(d, 1)) {
    series.add((d, raw[d] ?? 0));
  }
  final total = series.fold<int>(0, (a, e) => a + e.$2);
  final prev = await db.total(ids, range.prevFrom, range.prevTo);
  final api = period.fromApi ? await db.apiSummary(ids, period.days, range.to) : null;
  final day = raw[range.to] ?? 0;
  final dayBefore = (await db.series(ids, Ymd.addDays(range.to, -1), Ymd.addDays(range.to, -1)))
          .values
          .firstOrNull ??
      0;
  final themes = await db.themeStats(ids, range.from, range.to, range.prevFrom, range.prevTo);
  return DashboardData(
    ids: ids,
    range: range,
    series: series,
    downloads: api?.downloads ?? total,
    change: api?.downloadChange ?? _change(total, prev),
    users: api?.users,
    userChange: api?.userChange,
    lastDay: range.to,
    lastDayValue: day,
    lastDayChange: _change(day, dayBefore),
    trackingSince: await db.firstDate(ids),
    allThemes: themes,
    topThemes: themes.take(5).toList(),
  );
});

final themesProvider = FutureProvider<List<ThemeStat>>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  if (ids.isEmpty) return [];
  final range = await rangeFor(db, ids, ref.watch(periodProvider));
  if (range == null) return [];
  return db.themeStats(ids, range.from, range.to, range.prevFrom, range.prevTo);
});

class SyncState {
  const SyncState({this.running = false, this.message});
  final bool running;
  final String? message;
}

class SyncController extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState();

  Future<void> run({bool force = false, bool interactive = false}) async {
    if (state.running) return;
    state = const SyncState(running: true, message: 'Connecting…');
    final results = await ref.read(syncServiceProvider).syncAll(
      force: force,
      onProgress: (s) => state = SyncState(running: true, message: s),
      onDataReady: ref.read(dataVersionProvider.notifier).bump,
    );
    final failed = results.where((r) => !r.ok).length;
    final relogin = results.where((r) => r.needsLogin).length;
    final allSkipped = results.isNotEmpty && results.every((r) => r.skipped);
    String? msg;
    if (results.isEmpty) {
      msg = 'Add an account to start';
    } else if (relogin > 0) {
      msg = '$relogin account${relogin > 1 ? 's' : ''} need sign-in';
    } else if (failed > 0) {
      msg = 'Sync failed: ${results.firstWhere((r) => !r.ok).error}';
    } else if (allSkipped) {
      msg = interactive ? 'Already up to date' : null;
    } else {
      msg = 'Synced';
    }
    state = SyncState(message: msg);
    if (!allSkipped) {
      ref.read(dataVersionProvider.notifier).bump();
    }
    try {
      await HomeWidgetSync.update(
        ref.read(dbProvider),
        sessions: ref.read(sessionsProvider),
        disabledIds: ref.read(disabledProfilesProvider),
      );
    } catch (_) {}
    final drive = ref.read(driveProvider);
    final email = await drive.connectedEmail();
    final autoBackup = await drive.isAutoBackupEnabled();
    if (autoBackup &&
        email != null &&
        failed < results.length &&
        (!allSkipped || force)) {
      try {
        await drive.backup(interactive: false);
        ref.read(dataVersionProvider.notifier).bump();
      } catch (e) {
        debugPrint('[sync] Auto-backup error: $e');
      }
    }
  }
}

final syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);

final autoBackupProvider = FutureProvider<bool>((ref) async {
  ref.watch(dataVersionProvider);
  return ref.watch(driveProvider).isAutoBackupEnabled();
});

class EarningsData {
  const EarningsData({
    required this.period,
    required this.stats,
    required this.remainder,
    required this.items,
  });

  final String period; // 'CURRENT_MONTH', 'ALL', 'YESTERDAY'
  final RevenueStats stats;
  final double remainder;
  final List<ThemeRevenueItem> items;

  bool get empty => stats.total == 0 && stats.flow == 0 && stats.paid == 0 && items.isEmpty;
}

class EarningsPeriod extends Notifier<String> {
  @override
  String build() => 'CURRENT_MONTH';
  void select(String p) => state = p;
}

final earningsPeriodProvider =
    NotifierProvider<EarningsPeriod, String>(EarningsPeriod.new);

final earningsProvider = FutureProvider<EarningsData>((ref) async {
  ref.watch(dataVersionProvider);
  final sessions = ref.watch(sessionsProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final selectedId = ref.watch(selectedProfileProvider);
  final period = ref.watch(earningsPeriodProvider);

  final targetProfiles = (selectedId != null && profiles.any((p) => p.id == selectedId))
      ? profiles.where((p) => p.id == selectedId).toList()
      : profiles;

  var totalPaid = 0.0;
  var totalFlow = 0.0;
  var totalAll = 0.0;
  var totalOther = 0.0;
  var totalRemainder = 0.0;
  final allItems = <ThemeRevenueItem>[];

  for (final p in targetProfiles) {
    try {
      final api = XiaomiApi(sessions.jar(p.id));
      final stats = await api.revenueStats(period);
      final remainder = await api.revenueRemainder();
      final items = await api.revenueDetail(period: period);

      totalPaid += stats.paid;
      totalFlow += stats.flow;
      totalAll += stats.total;
      totalOther += stats.other;
      totalRemainder += remainder;
      allItems.addAll(items);
      print('[earningsProvider] ${p.name}: stats=$stats, remainder=$remainder, items=${items.length}');
    } catch (e, st) {
      print('[earningsProvider] ${p.name} error: $e\n$st');
    }
  }

  allItems.sort((a, b) => b.revenue.compareTo(a.revenue));

  return EarningsData(
    period: period,
    stats: RevenueStats(
      paid: totalPaid,
      flow: totalFlow,
      total: totalAll > 0 ? totalAll : (totalPaid + totalFlow),
      other: totalOther,
    ),
    remainder: totalRemainder,
    items: allItems,
  );
});

final auditsProvider = FutureProvider<List<AuditItem>>((ref) async {
  ref.watch(dataVersionProvider);
  final sessions = ref.watch(sessionsProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final selectedId = ref.watch(selectedProfileProvider);

  final targetProfiles = (selectedId != null && profiles.any((p) => p.id == selectedId))
      ? profiles.where((p) => p.id == selectedId).toList()
      : profiles;

  final list = <AuditItem>[];
  for (final p in targetProfiles) {
    try {
      final api = XiaomiApi(sessions.jar(p.id));
      final items = await api.audits();
      list.addAll(items);
    } catch (_) {}
  }
  return list;
});

final unreadNoticesCountProvider = FutureProvider<int>((ref) async {
  ref.watch(dataVersionProvider);
  final sessions = ref.watch(sessionsProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  var count = 0;
  for (final p in profiles) {
    try {
      final api = XiaomiApi(sessions.jar(p.id));
      count += await api.unreadNotices();
    } catch (_) {}
  }
  return count;
});

final noticesProvider = FutureProvider<List<NoticeItem>>((ref) async {
  ref.watch(dataVersionProvider);
  final sessions = ref.watch(sessionsProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final list = <NoticeItem>[];
  for (final p in profiles) {
    try {
      final api = XiaomiApi(sessions.jar(p.id));
      final n = await api.notices();
      list.addAll(n);
    } catch (_) {}
  }
  list.sort((a, b) => b.createTime.compareTo(a.createTime));
  return list;
});
