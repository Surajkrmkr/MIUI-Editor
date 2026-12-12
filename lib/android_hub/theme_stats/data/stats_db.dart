import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'api/models.dart';

class Profile {
  const Profile({
    required this.id,
    required this.name,
    this.designerId = '',
    this.avatar = '',
    this.needsLogin = false,
    this.lastSync,
    this.lastDataDate,
    this.lastError,
  });

  final String id;
  final String name;
  final String designerId;
  final String avatar;
  final bool needsLogin;
  final int? lastSync;
  final int? lastDataDate;
  final String? lastError;

  factory Profile.fromRow(Map<String, Object?> r) => Profile(
        id: r['id']! as String,
        name: r['name']! as String,
        designerId: (r['designer_id'] as String?) ?? '',
        avatar: (r['avatar'] as String?) ?? '',
        needsLogin: r['needs_login'] == 1,
        lastSync: r['last_sync'] as int?,
        lastDataDate: r['last_data_date'] as int?,
        lastError: r['last_error'] as String?,
      );
}

class Summary {
  const Summary(this.downloads, this.users, this.downloadChange, this.userChange);
  final int downloads;
  final int? users;
  final double? downloadChange;
  final double? userChange;
}

class ThemeStat {
  const ThemeStat({
    required this.profileId,
    required this.productId,
    required this.name,
    required this.version,
    required this.cover,
    required this.createdAt,
    this.priceInCent = 0,
    required this.downloads,
    required this.previous,
  });

  final String profileId;
  final String productId;
  final String name;
  final String version;
  final String? cover;
  final int? createdAt;
  final int priceInCent;
  final int downloads;
  final int previous;

  double? get change =>
      previous == 0 ? null : (downloads - previous) / previous * 100;
}

/// On-device history. Xiaomi only serves 90 days, so every sync is merged in
/// here and the app's 1Y / All-time views read from this database.
class StatsDb {
  StatsDb._(this.db);
  final Database db;

  static const _tables = [
    'profiles', 'daily', 'summary', 'themes', 'theme_daily', 'regions',
  ];

  static Future<StatsDb> open([String? path]) async {
    final file = path ?? p.join(await getDatabasesPath(), 'theme_stats.db');
    final db = await openDatabase(file, version: 1, onCreate: (db, _) async {
      await db.execute('''CREATE TABLE profiles(
        id TEXT PRIMARY KEY, name TEXT NOT NULL, designer_id TEXT,
        avatar TEXT, needs_login INTEGER DEFAULT 0, sort INTEGER DEFAULT 0,
        last_sync INTEGER, last_data_date INTEGER, last_error TEXT)''');
      await db.execute('''CREATE TABLE daily(
        profile_id TEXT, date INTEGER, downloads INTEGER,
        PRIMARY KEY(profile_id, date))''');
      await db.execute('''CREATE TABLE summary(
        profile_id TEXT, data_date INTEGER, period INTEGER, downloads INTEGER,
        users INTEGER, download_change REAL, user_change REAL,
        PRIMARY KEY(profile_id, data_date, period))''');
      await db.execute('''CREATE TABLE themes(
        profile_id TEXT, product_id TEXT, name TEXT, version TEXT,
        status TEXT, created_at INTEGER, price_cent INTEGER, cover TEXT,
        PRIMARY KEY(profile_id, product_id))''');
      await db.execute('''CREATE TABLE theme_daily(
        profile_id TEXT, product_id TEXT, date INTEGER, downloads INTEGER,
        PRIMARY KEY(profile_id, product_id, date))''');
      await db.execute('''CREATE TABLE regions(
        profile_id TEXT, product_id TEXT, data_date INTEGER, code TEXT,
        downloads INTEGER, rank INTEGER,
        PRIMARY KEY(profile_id, product_id, data_date, code))''');
    });
    return StatsDb._(db);
  }

  // ── Profiles ─────────────────────────────────────────────────────────────

  Future<List<Profile>> profiles() async => (await db.query(
        'profiles',
        orderBy: 'sort, rowid',
      ))
          .map(Profile.fromRow)
          .toList();

  Future<void> upsertProfile(Profile p) async {
    final existing = await db.query('profiles', where: 'id = ?', whereArgs: [p.id], limit: 1);
    if (existing.isEmpty) {
      await db.insert('profiles', {
        'id': p.id,
        'name': p.name,
        'designer_id': p.designerId,
        'avatar': p.avatar,
        'needs_login': p.needsLogin ? 1 : 0,
        if (p.lastSync != null) 'last_sync': p.lastSync,
      });
    } else {
      await db.update(
        'profiles',
        {
          'name': p.name,
          if (p.designerId.isNotEmpty) 'designer_id': p.designerId,
          if (p.avatar.isNotEmpty) 'avatar': p.avatar,
          'needs_login': p.needsLogin ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: [p.id],
      );
    }
  }

  Future<void> renameProfile(String id, String name) =>
      db.update('profiles', {'name': name}, where: 'id = ?', whereArgs: [id]);

  Future<void> markSync(String id, {int? dataDate, String? error, bool? needsLogin}) =>
      db.update(
        'profiles',
        {
          'last_sync': DateTime.now().millisecondsSinceEpoch,
          'last_error': error,
          'last_data_date': ?dataDate,
          if (needsLogin != null) 'needs_login': needsLogin ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: [id],
      );

  Future<void> deleteProfile(String id) async {
    for (final t in _tables) {
      await db.delete(t, where: t == 'profiles' ? 'id = ?' : 'profile_id = ?', whereArgs: [id]);
    }
  }

  // ── Writes from sync ─────────────────────────────────────────────────────

  Future<void> saveOverview(String profileId, int period, Overview o) async {
    final b = db.batch();
    for (final t in o.trend) {
      b.insert('daily', {'profile_id': profileId, 'date': t.date, 'downloads': t.downloads},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    if (o.dataDate != null) {
      b.insert(
        'summary',
        {
          'profile_id': profileId,
          'data_date': o.dataDate,
          'period': period,
          'downloads': o.downloads,
          'users': o.users,
          'download_change': o.downloadChange,
          'user_change': o.userChange,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await b.commit(noResult: true);
  }

  Future<void> saveThemes(String profileId, List<ThemeRow> rows) async {
    final b = db.batch();
    for (final r in rows) {
      b.rawInsert(
        '''INSERT INTO themes(profile_id, product_id, name, version, status, created_at, price_cent)
           VALUES(?,?,?,?,?,?,?)
           ON CONFLICT(profile_id, product_id) DO UPDATE SET name=excluded.name,
             version=excluded.version, status=excluded.status,
             created_at=excluded.created_at, price_cent=excluded.price_cent''',
        [profileId, r.productId, r.name, r.version, r.status, r.createdAt, r.priceInCent],
      );
    }
    await b.commit(noResult: true);
  }

  Future<void> saveCover(String profileId, String productId, String url) => db.update(
        'themes',
        {'cover': url},
        where: 'profile_id = ? AND product_id = ?',
        whereArgs: [profileId, productId],
      );

  Future<Set<String>> productsWithoutDaily(String profileId) async => {
        for (final r in await db.rawQuery(
          'SELECT t.product_id FROM themes t WHERE t.profile_id = ? AND NOT EXISTS '
          '(SELECT 1 FROM theme_daily WHERE profile_id = t.profile_id AND product_id = t.product_id)',
          [profileId],
        ))
          r['product_id']! as String,
      };

  Future<Set<String>> productsWithoutCover(String profileId) async => {
        for (final r in await db.query('themes',
            columns: ['product_id'],
            where: "profile_id = ? AND (cover IS NULL OR cover = '')",
            whereArgs: [profileId]))
          r['product_id']! as String,
      };

  Future<void> saveThemeDetail(String profileId, int dataDate, ThemeDetail d, String productId) async {
    final b = db.batch();
    for (final t in d.trend) {
      b.insert(
        'theme_daily',
        {'profile_id': profileId, 'product_id': productId, 'date': t.date, 'downloads': t.downloads},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    for (final r in d.regions) {
      b.insert(
        'regions',
        {
          'profile_id': profileId,
          'product_id': productId,
          'data_date': dataDate,
          'code': r.code,
          'downloads': r.downloads,
          'rank': r.rank,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await b.commit(noResult: true);
  }

  // ── Reads ────────────────────────────────────────────────────────────────

  String _in(List<String> ids) => List.filled(ids.length, '?').join(',');

  Future<int?> latestDate(List<String> ids) async {
    if (ids.isEmpty) return null;
    final r = await db.rawQuery(
        'SELECT MAX(date) d FROM daily WHERE profile_id IN (${_in(ids)})', ids);
    return r.first['d'] as int?;
  }

  Future<int?> firstDate(List<String> ids) async {
    if (ids.isEmpty) return null;
    final r = await db.rawQuery(
        'SELECT MIN(date) d FROM daily WHERE profile_id IN (${_in(ids)})', ids);
    return r.first['d'] as int?;
  }

  /// Downloads per day (summed across [ids]) for `from..to` inclusive.
  Future<Map<int, int>> series(List<String> ids, int from, int to) async {
    if (ids.isEmpty) return {};
    final r = await db.rawQuery(
      'SELECT date, SUM(downloads) s FROM daily WHERE profile_id IN (${_in(ids)}) '
      'AND date BETWEEN ? AND ? GROUP BY date ORDER BY date',
      [...ids, from, to],
    );
    return {for (final row in r) row['date']! as int: (row['s'] as num).toInt()};
  }

  Future<int> total(List<String> ids, int from, int to) async {
    if (ids.isEmpty) return 0;
    final r = await db.rawQuery(
      'SELECT SUM(downloads) s FROM daily WHERE profile_id IN (${_in(ids)}) AND date BETWEEN ? AND ?',
      [...ids, from, to],
    );
    return (r.first['s'] as num?)?.toInt() ?? 0;
  }

  /// Xiaomi's own 7/30/90-day figures (unique users are only available here).
  Future<Summary?> apiSummary(List<String> ids, int period, int dataDate) async {
    if (ids.isEmpty) return null;
    final r = await db.rawQuery(
      'SELECT downloads, users, download_change, user_change FROM summary '
      'WHERE profile_id IN (${_in(ids)}) AND period = ? AND data_date = ?',
      [...ids, period, dataDate],
    );
    if (r.isEmpty) return null;
    if (r.length == 1) {
      final x = r.first;
      return Summary(x['downloads']! as int, x['users'] as int?,
          x['download_change'] as double?, x['user_change'] as double?);
    }
    // Several accounts: totals add up; changes are recomputed from history.
    return Summary(
      r.fold<int>(0, (a, x) => a + (x['downloads']! as int)),
      r.fold<int>(0, (a, x) => a + ((x['users'] as int?) ?? 0)),
      null,
      null,
    );
  }

  Future<List<ThemeStat>> themeStats(
    List<String> ids,
    int from,
    int to,
    int prevFrom,
    int prevTo,
  ) async {
    if (ids.isEmpty) return [];
    final r = await db.rawQuery('''
      SELECT t.profile_id, t.product_id, t.name, t.version, t.cover, t.created_at, t.price_cent,
        COALESCE(SUM(CASE WHEN d.date BETWEEN ? AND ? THEN d.downloads END), 0) cur,
        COALESCE(SUM(CASE WHEN d.date BETWEEN ? AND ? THEN d.downloads END), 0) prev
      FROM themes t LEFT JOIN theme_daily d
        ON d.profile_id = t.profile_id AND d.product_id = t.product_id
      WHERE t.profile_id IN (${_in(ids)})
      GROUP BY t.profile_id, t.product_id
      ORDER BY cur DESC, t.name''', [from, to, prevFrom, prevTo, ...ids]);
    return [
      for (final x in r)
        ThemeStat(
          profileId: x['profile_id']! as String,
          productId: x['product_id']! as String,
          name: (x['name'] as String?) ?? '',
          version: (x['version'] as String?) ?? '',
          cover: x['cover'] as String?,
          createdAt: x['created_at'] as int?,
          priceInCent: (x['price_cent'] as num?)?.toInt() ?? 0,
          downloads: (x['cur'] as num).toInt(),
          previous: (x['prev'] as num).toInt(),
        ),
    ];
  }

  /// Every stored theme with its price, version and go-live time (no download sums).
  Future<List<ThemeStat>> themeCatalog(List<String> ids) async {
    if (ids.isEmpty) return [];
    final r = await db.rawQuery(
      'SELECT profile_id, product_id, name, version, cover, created_at, price_cent '
      'FROM themes WHERE profile_id IN (${_in(ids)})',
      ids,
    );
    return [
      for (final x in r)
        ThemeStat(
          profileId: x['profile_id']! as String,
          productId: x['product_id']! as String,
          name: (x['name'] as String?) ?? '',
          version: (x['version'] as String?) ?? '',
          cover: x['cover'] as String?,
          createdAt: x['created_at'] as int?,
          priceInCent: (x['price_cent'] as num?)?.toInt() ?? 0,
          downloads: 0,
          previous: 0,
        ),
    ];
  }

  /// Daily downloads of themes priced [minCent]..[maxCent], split by price:
  /// `{date: {priceCent: downloads}}`.
  Future<Map<int, Map<int, int>>> paidDaily(
    List<String> ids,
    int from,
    int to, {
    int minCent = 50,
    int maxCent = 200,
  }) async {
    if (ids.isEmpty) return {};
    final r = await db.rawQuery('''
      SELECT d.date, t.price_cent, SUM(d.downloads) s
      FROM theme_daily d JOIN themes t
        ON t.profile_id = d.profile_id AND t.product_id = d.product_id
      WHERE d.profile_id IN (${_in(ids)}) AND d.date BETWEEN ? AND ?
        AND t.price_cent BETWEEN ? AND ?
      GROUP BY d.date, t.price_cent''', [...ids, from, to, minCent, maxCent]);
    final out = <int, Map<int, int>>{};
    for (final x in r) {
      (out[x['date']! as int] ??= {})[(x['price_cent']! as num).toInt()] = (x['s'] as num).toInt();
    }
    return out;
  }

  Future<String?> profileTopCover(String profileId) async {
    final r = await db.rawQuery(
      "SELECT cover FROM themes WHERE profile_id = ? AND cover IS NOT NULL AND cover != '' "
      "ORDER BY (SELECT COALESCE(SUM(downloads), 0) FROM theme_daily WHERE profile_id = ? AND product_id = themes.product_id) DESC, "
      "created_at DESC LIMIT 1",
      [profileId, profileId],
    );
    return r.firstOrNull?['cover'] as String?;
  }

  Future<void> updateProfileAvatar(String id, String avatar) =>
      db.update('profiles', {'avatar': avatar}, where: 'id = ?', whereArgs: [id]);

  Future<Map<int, int>> themeSeries(String profileId, String productId, int from, int to) async {
    final r = await db.query(
      'theme_daily',
      columns: ['date', 'downloads'],
      where: 'profile_id = ? AND product_id = ? AND date BETWEEN ? AND ?',
      whereArgs: [profileId, productId, from, to],
      orderBy: 'date',
    );
    return {for (final x in r) x['date']! as int: x['downloads']! as int};
  }

  Future<int> themeTotal(String profileId, String productId) async {
    final r = await db.rawQuery(
      'SELECT SUM(downloads) s FROM theme_daily WHERE profile_id = ? AND product_id = ?',
      [profileId, productId],
    );
    return (r.first['s'] as num?)?.toInt() ?? 0;
  }

  Future<List<RegionRow>> regions(String profileId, String productId) async {
    final r = await db.rawQuery('''
      SELECT code, downloads, rank FROM regions
      WHERE profile_id = ? AND product_id = ? AND data_date =
        (SELECT MAX(data_date) FROM regions WHERE profile_id = ? AND product_id = ?)
      ORDER BY downloads DESC''', [profileId, productId, profileId, productId]);
    return [
      for (final x in r)
        RegionRow(x['code']! as String, x['downloads']! as int, x['rank'] as int?),
    ];
  }

  // ── Backup ───────────────────────────────────────────────────────────────

  Future<Map<String, Object>> export() async => {
        'version': 1,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        for (final t in _tables) t: await db.query(t),
      };

  /// Merges a backup; existing rows with the same keys are replaced.
  Future<int> import(Map<String, dynamic> data) async {
    var n = 0;
    await db.transaction((tx) async {
      for (final t in _tables) {
        final rows = data[t];
        if (rows is! List) continue;
        final b = tx.batch();
        for (final row in rows.whereType<Map>()) {
          b.insert(t, row.cast<String, Object?>(),
              conflictAlgorithm: ConflictAlgorithm.replace);
          n++;
        }
        await b.commit(noResult: true);
      }
    });
    return n;
  }
}
