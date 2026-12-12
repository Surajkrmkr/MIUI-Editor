import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;

import '../google/hub_google.dart';
import '../hub_cache.dart';

/// One row of Play's estimated sales report.
class Tx {
  Tx({
    required this.time,
    required this.order,
    required this.refund,
    required this.pkg,
    required this.title,
    required this.type,
    required this.sku,
    required this.offer,
    required this.currency,
    required this.country,
    required this.amount,
    required this.usd,
  });
  final DateTime time; // local
  final String order, pkg, title, type, sku, offer, currency, country;
  final bool refund;
  final double amount; // buyer currency, always positive
  final double usd; // signed: refunds are negative

  Map<String, dynamic> toJson() => {
        't': time.millisecondsSinceEpoch, 'o': order, 'r': refund, 'p': pkg, 'ti': title, 'ty': type,
        's': sku, 'of': offer, 'c': currency, 'co': country, 'a': amount, 'u': usd,
      };

  factory Tx.fromJson(Map<String, dynamic> j) => Tx(
        time: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
        order: j['o'] as String,
        refund: j['r'] as bool,
        pkg: j['p'] as String,
        title: j['ti'] as String,
        type: j['ty'] as String,
        sku: j['s'] as String,
        offer: j['of'] as String,
        currency: j['c'] as String,
        country: j['co'] as String,
        amount: (j['a'] as num).toDouble(),
        usd: (j['u'] as num).toDouble(),
      );

  DateTime get day => DateTime(time.year, time.month, time.day);
  bool get isSub => type.toLowerCase().contains('subscription');
  bool get isPaidApp => type.toLowerCase().contains('paid app');

  /// Play numbers subscription renewals `GPA.1234..0`, `..1`, …
  int? get renewalIndex {
    final i = order.lastIndexOf('..');
    return i < 0 ? null : int.tryParse(order.substring(i + 2));
  }

  String get orderFamily => renewalIndex == null ? order : order.substring(0, order.lastIndexOf('..'));

  /// Purchase, New subscription, Trial converted, Renewal or Refund.
  String get kind {
    if (refund) return 'Refund';
    if (!isSub) return 'Purchase';
    final r = renewalIndex;
    if (r == null) return 'New subscription';
    if (r == 0 && offer.toLowerCase().contains('trial')) return 'Trial converted';
    return 'Renewal';
  }
}

/// Daily subscriber counts from Play's subscription report.
class SubDay {
  int started = 0, cancelled = 0, active = 0;
}

class PlayData {
  PlayData(this.txs, this.subs, this.appNames, this.skuNames, this.unconverted);
  final List<Tx> txs; // newest first
  final Map<DateTime, SubDay> subs;
  final Map<String, String> appNames, skuNames;
  final int unconverted; // rows skipped because no exchange rate was found

  String toJson() => jsonEncode({
        'tx': [for (final t in txs) t.toJson()],
        'subs': {for (final e in subs.entries) e.key.millisecondsSinceEpoch.toString(): [e.value.started, e.value.cancelled, e.value.active]},
        'apps': appNames,
        'skus': skuNames,
        'un': unconverted,
      });

  factory PlayData.fromJson(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return PlayData(
      [for (final t in j['tx'] as List) Tx.fromJson(t as Map<String, dynamic>)],
      {
        for (final e in (j['subs'] as Map<String, dynamic>).entries)
          DateTime.fromMillisecondsSinceEpoch(int.parse(e.key)): (SubDay()
            ..started = (e.value as List)[0] as int
            ..cancelled = (e.value as List)[1] as int
            ..active = (e.value as List)[2] as int),
      },
      (j['apps'] as Map<String, dynamic>).cast<String, String>(),
      (j['skus'] as Map<String, dynamic>).cast<String, String>(),
      j['un'] as int,
    );
  }

  static DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static DateTime dayOffset(int d) {
    final t = today();
    return DateTime(t.year, t.month, t.day + d);
  }

  Iterable<Tx> between(DateTime from, DateTime toExclusive, {String? pkg}) =>
      txs.where((t) => !t.time.isBefore(from) && t.time.isBefore(toExclusive) && (pkg == null || t.pkg == pkg));

  /// Net revenue (charges minus refunds) in USD.
  double revenue(DateTime from, DateTime toExclusive, {String? pkg}) =>
      between(from, toExclusive, pkg: pkg).fold(0.0, (a, t) => a + t.usd);

  String appName(String pkg) => appNames[pkg] ?? pkg;
  String skuName(Tx t) => t.sku.isEmpty ? appName(t.pkg) : (skuNames[t.sku] ?? t.sku);
}

/// The standard reporting periods and what each is compared with.
class RevPeriod {
  const RevPeriod(this.label, this.from, this.to, this.prevFrom, this.prevTo, this.versus);
  final String label, versus;
  final DateTime from, to, prevFrom, prevTo;

  static List<RevPeriod> standard() {
    final t = PlayData.today();
    DateTime d(int o) => DateTime(t.year, t.month, t.day + o);
    final m0 = DateTime(t.year, t.month, 1), m1 = DateTime(t.year, t.month - 1, 1), m2 = DateTime(t.year, t.month - 2, 1);
    return [
      RevPeriod('Today', t, d(1), d(-7), d(-6), 'vs last week'),
      RevPeriod('Yesterday', d(-1), t, d(-8), d(-7), 'vs last week'),
      RevPeriod('Last 7 days', d(-6), d(1), d(-13), d(-6), 'vs prev 7 days'),
      RevPeriod('This month', m0, d(1), m1, DateTime(m1.year, m1.month, t.day + 1), 'vs last month'),
      RevPeriod('Last month', m1, m0, m2, m1, 'vs month before'),
    ];
  }
}

List<List<String>> _parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.length > 1 || row.first.isNotEmpty) rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}

String _decode(List<int> b) {
  if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xFE) {
    return String.fromCharCodes([for (var i = 2; i + 1 < b.length; i += 2) b[i] | (b[i + 1] << 8)]);
  }
  final s = utf8.decode(b, allowMalformed: true);
  return s.startsWith('﻿') ? s.substring(1) : s;
}

String _mode(List<String> v) {
  final c = <String, int>{};
  for (final x in v) {
    c[x] = (c[x] ?? 0) + 1;
  }
  return (c.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
}

/// One closed month from Google's earnings report, in the payout currency.
class MonthEarnings {
  MonthEarnings(this.ym, this.currency, this.byType);
  final String ym; // yyyymm
  final String currency;
  final Map<String, double> byType; // transaction type -> signed total

  double get net => byType.values.fold(0.0, (a, b) => a + b);
  double of(bool Function(String type) test) => byType.entries.where((e) => test(e.key.toLowerCase())).fold(0.0, (a, e) => a + e.value);
  double get sales => of((t) => t == 'charge' || t == 'sale');
  double get refunds => of((t) => t.contains('refund') && !t.contains('fee') && !t.contains('tax'));
  double get tax => of((t) => t.contains('tax'));
  double get fees => of((t) => t.contains('fee'));
  double get other => net - sales - refunds - tax - fees;
}

/// Monthly earnings reports (`earnings/earnings_YYYYMM_*.zip`). They only exist
/// once a month has closed, so the current month is never in here.
Future<List<MonthEarnings>> loadEarnings({int months = 6}) async {
  final g = HubGoogle.instance;
  final cfg = await g.config();
  final client = await g.client();
  if (client == null || cfg.playBucket.isEmpty) throw PlaySetupNeeded();
  try {
    final list = await client.get(Uri.parse(
        'https://storage.googleapis.com/storage/v1/b/${cfg.playBucket}/o?prefix=${Uri.encodeComponent('earnings/')}&maxResults=1000&fields=items(name)'));
    final names = [
      for (final i in ((jsonDecode(list.body) as Map<String, dynamic>)['items'] as List? ?? [])) i['name'] as String
    ].where((n) => n.endsWith('.zip')).toList()
      ..sort((a, b) => b.compareTo(a));
    final out = <MonthEarnings>[];
    for (final n in names.take(months)) {
      final ym = RegExp(r'earnings_(\d{6})').firstMatch(n)?.group(1);
      if (ym == null) continue;
      final res = await client.get(Uri.parse('https://storage.googleapis.com/storage/v1/b/${cfg.playBucket}/o/${Uri.encodeComponent(n)}?alt=media'));
      if (res.statusCode != 200) continue;
      for (final f in ZipDecoder().decodeBytes(res.bodyBytes)) {
        if (!f.isFile || !f.name.toLowerCase().endsWith('.csv')) continue;
        final rows = _parseCsv(_decode(f.content as List<int>));
        if (rows.length < 2) continue;
        final h = [for (final c in rows.first) c.trim().toLowerCase()];
        final iType = h.indexWhere((c) => c == 'transaction type');
        final iAmt = h.indexWhere((c) => c.startsWith('amount') && c.contains('merchant'));
        final iCur = h.indexWhere((c) => c == 'merchant currency');
        if (iType < 0 || iAmt < 0) continue;
        final by = <String, double>{};
        var cur = '';
        for (final r in rows.skip(1)) {
          if (r.length <= iAmt) continue;
          final v = double.tryParse(r[iAmt].replaceAll(',', '').trim());
          if (v == null) continue;
          by[r[iType].trim()] = (by[r[iType].trim()] ?? 0) + v;
          if (cur.isEmpty && iCur >= 0 && iCur < r.length) cur = r[iCur].trim();
        }
        out.add(MonthEarnings(ym, cur.isEmpty ? 'USD' : cur, by));
      }
    }
    out.sort((a, b) => b.ym.compareTo(a.ym));
    return out;
  } finally {
    client.close();
  }
}

/// Thrown when Google access or the bucket is not set up yet.
class PlaySetupNeeded implements Exception {}

PlayData? _cache;
DateTime? _cacheAt;

/// Loads sales since the 1st of two months ago (or further back for long ranges).
/// Reuses the last result for 10 minutes unless [force] is set.
Future<PlayData> loadPlayData({int minDays = 180, bool force = false}) async {
  final c = _cache;
  if (!force && c != null && DateTime.now().difference(_cacheAt!) < const Duration(minutes: 10)) return c;
  final d = await _loadPlayData(minDays);
  _cache = d;
  _cacheAt = DateTime.now();
  HubCache.write('play', d.toJson());
  return d;
}

/// The last data saved on this phone, or null if there is none yet.
Future<PlayData?> cachedPlayData() async {
  final raw = await HubCache.read('play');
  if (raw == null) return null;
  try {
    return PlayData.fromJson(raw);
  } catch (_) {
    return null;
  }
}

Future<PlayData> _loadPlayData(int minDays) async {
  final g = HubGoogle.instance;
  final cfg = await g.config();
  final client = await g.client();
  if (client == null || cfg.playBucket.isEmpty) throw PlaySetupNeeded();
  try {
    final now = DateTime.now();
    var from = DateTime(now.year, now.month - 2, 1);
    final byRange = DateTime(now.year, now.month, now.day - minDays);
    if (byRange.isBefore(from)) from = DateTime(byRange.year, byRange.month, 1);
    final months = <String>[];
    if (minDays == 0) {
      String? pageToken;
      final reportName = RegExp(r'^sales/salesreport_(\d{6})\.zip$');
      do {
        final response = await client.get(Uri.https('storage.googleapis.com', '/storage/v1/b/${cfg.playBucket}/o', {
          'prefix': 'sales/salesreport_',
          'fields': 'items(name),nextPageToken',
          if (pageToken != null) 'pageToken': pageToken,
        })).timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) throw Exception('Could not list all Play reports (${response.statusCode}). Your account needs permission to list objects in the report bucket.');
        final listing = jsonDecode(response.body) as Map<String, dynamic>;
        for (final item in (listing['items'] as List<dynamic>?) ?? const []) {
          final match = reportName.firstMatch((item as Map<String, dynamic>)['name'] as String);
          if (match != null) months.add(match.group(1)!);
        }
        pageToken = listing['nextPageToken'] as String?;
      } while (pageToken != null && pageToken.isNotEmpty);
      months.sort();
    } else {
      for (var d = from; !d.isAfter(now); d = DateTime(d.year, d.month + 1)) {
        months.add('${d.year}${d.month.toString().padLeft(2, '0')}');
      }
    }

    // Buyers pay in their own currency and the report has no merchant-currency
    // column, so convert with current exchange rates (units per 1 USD).
    final r = await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD')).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception('Could not load exchange rates (${r.statusCode}).');
    final rates = (jsonDecode(r.body)['rates'] as Map<String, dynamic>?) ?? const {};

    String obj(String name) => 'https://storage.googleapis.com/storage/v1/b/${cfg.playBucket}/o/${Uri.encodeComponent(name)}?alt=media';

    final txs = <Tx>[];
    var unconverted = 0;
    final appCand = <String, List<String>>{}, skuCand = <String, List<String>>{};
    for (final ym in months) {
      final res = await client.get(Uri.parse(obj('sales/salesreport_$ym.zip'))).timeout(const Duration(seconds: 30));
      if (res.statusCode == 404) continue; // month with no sales
      if (res.statusCode != 200) {
        throw Exception('Play bucket ${res.statusCode}. Check the bucket ID and that your account has "View financial data".');
      }
      for (final f in ZipDecoder().decodeBytes(res.bodyBytes)) {
        if (!f.isFile || !f.name.toLowerCase().endsWith('.csv')) continue;
        final rows = _parseCsv(_decode(f.content as List<int>));
        if (rows.length < 2) continue;
        final h = [for (final c in rows.first) c.trim().toLowerCase()];
        int idx(List<String> names) {
          for (final n in names) {
            final i = h.indexOf(n);
            if (i >= 0) return i;
          }
          return -1;
        }

        final iDate = idx(['order charged date']), iTs = idx(['order charged timestamp']);
        final iCur = idx(['currency of sale', 'sale currency']), iAmt = idx(['item price', 'charged amount']);
        if (iDate < 0 || iAmt < 0 || iCur < 0) continue;
        final iOrder = idx(['order number']), iStatus = idx(['financial status']);
        final iPkg = idx(['package id', 'product id']), iTitle = idx(['product title']);
        final iType = idx(['product type']), iSku = idx(['sku id']);
        final iOffer = idx(['offer id']), iCountry = idx(['country of buyer']);
        String at(List<String> row, int i) => i >= 0 && i < row.length ? row[i].trim() : '';

        for (final row in rows.skip(1)) {
          if (row.length <= iAmt) continue;
          final ts = int.tryParse(at(row, iTs));
          final time = ts != null
              ? DateTime.fromMillisecondsSinceEpoch(ts * 1000)
              : DateTime.tryParse(at(row, iDate));
          if (time == null) continue;
          final cur = at(row, iCur);
          final amt = (double.tryParse(at(row, iAmt).replaceAll(',', '')) ?? 0).abs();
          final rate = cur == 'USD' ? 1 : rates[cur];
          if (rate is! num || rate <= 0) {
            unconverted++;
            continue;
          }
          final refund = at(row, iStatus).toLowerCase().contains('refund');
          final pkg = at(row, iPkg), title = at(row, iTitle), type = at(row, iType), sku = at(row, iSku);
          txs.add(Tx(
            time: time,
            order: at(row, iOrder),
            refund: refund,
            pkg: pkg,
            title: title,
            type: type,
            sku: sku,
            offer: at(row, iOffer),
            currency: cur,
            country: at(row, iCountry),
            amount: amt,
            usd: (refund ? -1 : 1) * amt / rate,
          ));
          // Titles are localised per buyer; the app name is the common part.
          final paren = RegExp(r'\(([^()]*)\)\s*$').firstMatch(title);
          if (type.toLowerCase().contains('paid app')) {
            appCand.putIfAbsent(pkg, () => []).add(title.split(' - ').first.trim());
          } else if (paren != null) {
            appCand.putIfAbsent(pkg, () => []).add(paren.group(1)!.split(RegExp(r'\s[–-]\s')).first.trim());
          }
          if (sku.isNotEmpty) {
            skuCand.putIfAbsent(sku, () => []).add(title.replaceFirst(RegExp(r'\s*\([^()]*\)\s*$'), '').trim());
          }
        }
      }
    }
    txs.sort((a, b) => b.time.compareTo(a.time));

    // Subscriber counts (optional: only apps with subscriptions have these files).
    final subs = <DateTime, SubDay>{};
    try {
      final list = await client.get(Uri.parse(
          'https://storage.googleapis.com/storage/v1/b/${cfg.playBucket}/o?prefix=${Uri.encodeComponent('financial-stats/subscriptions/')}&maxResults=1000&fields=items(name)'));
      final names = [
        for (final i in ((jsonDecode(list.body) as Map<String, dynamic>)['items'] as List? ?? [])) i['name'] as String
      ].where((n) => n.endsWith('_country.csv') && months.any((m) => n.contains('_${m}_')));
      for (final n in names) {
        final res = await client.get(Uri.parse(obj(n)));
        if (res.statusCode != 200) continue;
        final rows = _parseCsv(_decode(res.bodyBytes));
        if (rows.length < 2) continue;
        final h = [for (final c in rows.first) c.trim().toLowerCase()];
        final iD = h.indexOf('date'), iN = h.indexOf('new subscriptions');
        final iC = h.indexOf('cancelled subscriptions'), iA = h.indexOf('active subscriptions');
        if (iD < 0) continue;
        int n0(List<String> row, int i) => i >= 0 && i < row.length ? int.tryParse(row[i].trim()) ?? 0 : 0;
        for (final row in rows.skip(1)) {
          final d = DateTime.tryParse(row[iD].trim());
          if (d == null) continue;
          final s = subs.putIfAbsent(DateTime(d.year, d.month, d.day), SubDay.new);
          s.started += n0(row, iN);
          s.cancelled += n0(row, iC);
          s.active += n0(row, iA);
        }
      }
    } catch (_) {}

    return PlayData(
      txs,
      subs,
      {for (final e in appCand.entries) e.key: _mode(e.value)},
      {for (final e in skuCand.entries) e.key: _mode(e.value)},
      unconverted,
    );
  } finally {
    client.close();
  }
}
