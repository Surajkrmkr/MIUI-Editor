import 'dart:convert';

import 'package:flutter/material.dart';

import '../google/google_setup_sheet.dart';
import '../google/hub_google.dart';
import '../hub_cache.dart';
import '../hub_ui.dart';
import '../theme_stats/core/dates.dart';
import '../hub_widgets.dart';

class _Day {
  final DateTime date;
  double earnings = 0;
  int impressions = 0, clicks = 0, requests = 0;
  _Day(this.date);
}

class _AdMobData {
  final String currency;
  final List<_Day> current, previous;
  final Map<String, ({String label, double earnings, int impressions})> apps; // current period
  final Map<String, _Day> byDate; // every fetched day, keyed yyyymmdd
  _AdMobData(this.currency, this.current, this.previous, this.apps, this.byDate);

  static String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

  /// Earnings for [n] days starting at [from] (missing days count as zero).
  double earned(DateTime from, int n) {
    var t = 0.0;
    for (var i = 0; i < n; i++) {
      t += byDate[key(DateTime(from.year, from.month, from.day + i))]?.earnings ?? 0;
    }
    return t;
  }

  double sum(List<_Day> d, double Function(_Day) f) => d.fold(0.0, (a, b) => a + f(b));
}

Future<_AdMobData?> _cached(int days) async {
  final raw = await HubCache.read('admob_$days');
  if (raw == null) return null;
  try {
    return _parse(raw, days);
  } catch (_) {
    return null;
  }
}

Future<_AdMobData> _load(int days) async {
  final g = HubGoogle.instance;
  final cfg = await g.config();
  final client = await g.client();
  if (client == null || cfg.publisherId.isEmpty) throw StateError('setup');
  try {
    final end = DateTime.now();
    // At least ~2 months, so the Today / Yesterday / This month cards always have their comparisons.
    final start = end.subtract(Duration(days: (days * 2 > 63 ? days * 2 : 63) - 1));
    Map<String, int> d(DateTime x) => {'year': x.year, 'month': x.month, 'day': x.day};
    final res = await client.post(
      Uri.parse('https://admob.googleapis.com/v1/accounts/${cfg.publisherId}/networkReport:generate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'reportSpec': {
          'dateRange': {'startDate': d(start), 'endDate': d(end)},
          'dimensions': ['DATE', 'APP'],
          'metrics': ['ESTIMATED_EARNINGS', 'IMPRESSIONS', 'CLICKS', 'AD_REQUESTS'],
        },
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('AdMob ${res.statusCode}: ${res.body.substring(0, res.body.length.clamp(0, 200))}');
    }
    HubCache.write('admob_$days', res.body);
    return _parse(res.body, days);
  } finally {
    client.close();
  }
}

_AdMobData _parse(String body, int days) {
  final end = DateTime.now();
  {
    final items = (jsonDecode(body) as List).whereType<Map<String, dynamic>>();
    var currency = 'USD';
    final byDate = <String, _Day>{};
    final apps = <String, ({String label, double earnings, int impressions})>{};
    final cutoff = DateTime(end.year, end.month, end.day).subtract(Duration(days: days - 1));
    for (final it in items) {
      final h = it['header'] as Map<String, dynamic>?;
      final cc = h?['localizationSettings']?['currencyCode'];
      if (cc is String) currency = cc;
      final row = it['row'] as Map<String, dynamic>?;
      if (row == null) continue;
      final dv = row['dimensionValues'] as Map<String, dynamic>;
      final ds = dv['DATE']['value'] as String;
      final date = DateTime(int.parse(ds.substring(0, 4)), int.parse(ds.substring(4, 6)), int.parse(ds.substring(6, 8)));
      final mv = row['metricValues'] as Map<String, dynamic>;
      final earn = asDouble(mv['ESTIMATED_EARNINGS']?['microsValue']) / 1e6;
      final imp = asInt(mv['IMPRESSIONS']?['integerValue']);
      final day = byDate.putIfAbsent(ds, () => _Day(date));
      day.earnings += earn;
      day.impressions += imp;
      day.clicks += asInt(mv['CLICKS']?['integerValue']);
      day.requests += asInt(mv['AD_REQUESTS']?['integerValue']);
      if (!date.isBefore(cutoff)) {
        final appId = dv['APP']['value'] as String;
        final label = (dv['APP']['displayLabel'] as String?) ?? appId;
        final p = apps[appId];
        apps[appId] = (label: label, earnings: (p?.earnings ?? 0) + earn, impressions: (p?.impressions ?? 0) + imp);
      }
    }
    final all = byDate.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    // Fill gaps so charts are continuous.
    List<_Day> span(DateTime from, int n) => [
          for (var i = 0; i < n; i++)
            byDate['${from.add(Duration(days: i)).year.toString().padLeft(4, '0')}${from.add(Duration(days: i)).month.toString().padLeft(2, '0')}${from.add(Duration(days: i)).day.toString().padLeft(2, '0')}'] ??
                _Day(from.add(Duration(days: i))),
        ];
    final cur = span(cutoff, days);
    final prev = span(cutoff.subtract(Duration(days: days)), days);
    assert(all.isNotEmpty || true);
    return _AdMobData(currency, cur, prev, apps, byDate);
  }
}

/// Today's estimated earnings for the hub home card; null when not set up.
Future<({double today, double yesterday, String currency})?> admobGlance() async {
  try {
    final d = await _load(7);
    final n = DateTime.now();
    return (
      today: d.earned(DateTime(n.year, n.month, n.day), 1),
      yesterday: d.earned(DateTime(n.year, n.month, n.day - 1), 1),
      currency: d.currency,
    );
  } catch (_) {
    return null;
  }
}

/// Daily earnings for the last [days] days, oldest first, from the report the
/// AdMob module last saved. Null when there is none yet.
Future<List<double>?> admobWeek({int days = 7}) async {
  final c = await _cached(days);
  return c == null ? null : [for (final d in c.current) d.earnings];
}

class _Slice {
  const _Slice(this.label, this.earnings, this.impressions, this.clicks, [this.app]);
  final String label;
  final String? app;
  final double earnings;
  final int impressions, clicks;
}

/// One breakdown (AD_UNIT, FORMAT or COUNTRY) for the last [days] days.
Future<({String currency, List<_Slice> rows})> _breakdown(String dim, int days) async {
  final g = HubGoogle.instance;
  final cfg = await g.config();
  final client = await g.client();
  if (client == null || cfg.publisherId.isEmpty) throw StateError('setup');
  try {
    final end = DateTime.now(), start = end.subtract(Duration(days: days - 1));
    Map<String, int> d(DateTime x) => {'year': x.year, 'month': x.month, 'day': x.day};
    final res = await client.post(
      Uri.parse('https://admob.googleapis.com/v1/accounts/${cfg.publisherId}/networkReport:generate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'reportSpec': {
          'dateRange': {'startDate': d(start), 'endDate': d(end)},
          // Ad unit names repeat across apps, so also split by app to tell them apart.
          'dimensions': dim == 'AD_UNIT' ? [dim, 'APP'] : [dim],
          'metrics': ['ESTIMATED_EARNINGS', 'IMPRESSIONS', 'CLICKS'],
          'sortConditions': [
            {'metric': 'ESTIMATED_EARNINGS', 'order': 'DESCENDING'}
          ],
          'maxReportRows': 40,
        },
      }),
    );
    if (res.statusCode != 200) throw Exception('AdMob ${res.statusCode}');
    var currency = 'USD';
    final rows = <_Slice>[];
    for (final it in (jsonDecode(res.body) as List).whereType<Map<String, dynamic>>()) {
      final cc = it['header']?['localizationSettings']?['currencyCode'];
      if (cc is String) currency = cc;
      final row = it['row'] as Map<String, dynamic>?;
      if (row == null) continue;
      final dv = (row['dimensionValues'] as Map<String, dynamic>)[dim] as Map<String, dynamic>;
      final mv = row['metricValues'] as Map<String, dynamic>;
      rows.add(_Slice(
        (dv['displayLabel'] as String?) ?? (dv['value'] as String),
        asDouble(mv['ESTIMATED_EARNINGS']?['microsValue']) / 1e6,
        asInt(mv['IMPRESSIONS']?['integerValue']),
        asInt(mv['CLICKS']?['integerValue']),
        dim == 'AD_UNIT' ? ((row['dimensionValues'] as Map<String, dynamic>)['APP']?['displayLabel'] as String?) : null,
      ));
    }
    return (currency: currency, rows: rows);
  } finally {
    client.close();
  }
}

class AdMobModule extends StatefulWidget {
  const AdMobModule({super.key});
  @override
  State<AdMobModule> createState() => _AdMobModuleState();
}

class _AdMobModuleState extends State<AdMobModule> {
  int _days = 7;
  String _dim = 'AD_UNIT';
  Future<({String currency, List<_Slice> rows})>? _bd;
  _AdMobData? _data;
  Object? _error;
  bool _loading = true, _needsSetup = false;

  @override
  void initState() {
    super.initState();
    _cached(_days).then((c) {
      if (c != null && mounted && _data == null) setState(() => _data = c);
    });
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _needsSetup = false;
    });
    final shown = _days;
    if (_data == null || _data!.current.length != shown) {
      final c = await _cached(shown);
      if (c != null && mounted) setState(() => _data = c);
    }
    try {
      final d = await _load(_days);
      if (!mounted) return;
      setState(() {
        _data = d;
        _error = null;
      });
    } on StateError {
      if (mounted) setState(() => _needsSetup = true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setup() async {
    final changed = await showGoogleSetup(context);
    if (changed == true) _reload();
  }

  List<Widget> _actions() => [
        HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _reload),
        HeaderButton(icon: Icons.manage_accounts_rounded, tooltip: 'Google setup', onTap: _setup),
      ];

  /// Loading / setup / error states shared by both tabs; null when data is ready.
  Widget? _status() {
    if (_needsSetup) {
      return HubStatus(
        icon: Icons.key_rounded,
        title: 'Connect AdMob',
        subtitle: 'Add your Google OAuth client and AdMob publisher ID, then sign in.',
        actionLabel: 'Set up Google access',
        onAction: _setup,
      );
    }
    if (_data == null) {
      return _error != null
          ? HubStatus(icon: Icons.error_outline_rounded, title: 'Could not load AdMob', subtitle: '$_error', actionLabel: 'Retry', onAction: _reload)
          : const HubStatus(loading: true);
    }
    return null;
  }

  void _setDays(int v) {
    _days = v;
    _bd = null;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final status = _status();
    final range = Segmented<int>(values: const [7, 14, 30, 90], value: _days, label: (v) => '${v}D', onChanged: _setDays);

    Widget overview() {
      if (status != null || d == null) {
        return HubPage(title: 'AdMob', actions: _actions(), onRefresh: _reload, children: [status ?? const SizedBox()]);
      }
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      DateTime day(int offset) => DateTime(today.year, today.month, today.day + offset);
      final monthStart = DateTime(today.year, today.month, 1);
      final earn = d.sum(d.current, (x) => x.earnings), pEarn = d.sum(d.previous, (x) => x.earnings);
      final imp = d.sum(d.current, (x) => x.impressions.toDouble()), pImp = d.sum(d.previous, (x) => x.impressions.toDouble());
      final clk = d.sum(d.current, (x) => x.clicks.toDouble()), pClk = d.sum(d.previous, (x) => x.clicks.toDouble());
      final req = d.sum(d.current, (x) => x.requests.toDouble());
      final ecpm = imp == 0 ? 0.0 : earn / imp * 1000;
      final pEcpm = pImp == 0 ? 0.0 : pEarn / pImp * 1000;
      final ctr = imp == 0 ? 0.0 : clk / imp * 100;
      return HubPage(
        title: 'AdMob',
        subtitle: 'Estimated ad earnings · ${d.currency}',
        actions: _actions(),
        onRefresh: _reload,
        children: [
          const SectionTitle('At a glance', subtitle: 'Estimated earnings'),
          MetricGrid([
            StatCard(
              label: 'Today so far',
              value: money(d.earned(today, 1), d.currency),
              change: pctChange(d.earned(today, 1), d.earned(day(-7), 1)),
              caption: 'vs last week',
            ),
            StatCard(
              label: 'Yesterday',
              value: money(d.earned(day(-1), 1), d.currency),
              change: pctChange(d.earned(day(-1), 1), d.earned(day(-8), 1)),
              caption: 'vs last week',
            ),
            StatCard(
              label: 'Last 7 days',
              value: money(d.earned(day(-6), 7), d.currency),
              change: pctChange(d.earned(day(-6), 7), d.earned(day(-13), 7)),
              caption: 'vs prev 7 days',
            ),
            StatCard(
              label: 'This month',
              value: money(d.earned(monthStart, today.day), d.currency),
              change: pctChange(d.earned(monthStart, today.day), d.earned(DateTime(today.year, today.month - 1, 1), today.day)),
              caption: 'vs last month',
            ),
          ]),
          const SectionTitle('Trend', subtitle: 'Pick a range'),
          range,
          const SizedBox(height: 16),
          Panel(
            child: HeroStat(
              label: 'Earnings · last $_days days',
              value: money(earn, d.currency),
              change: pctChange(earn, pEarn),
              changeLabel: 'vs previous $_days days',
            ),
          ),
          const SectionTitle('Daily earnings'),
          Panel(
            child: AreaTrendChart(
              [for (final x in d.current) (Ymd.fromDate(x.date), (x.earnings * 100).round())],
              format: (v) => money(v / 100, d.currency),
            ),
          ),
          SectionTitle('Ad performance', subtitle: 'Last $_days days'),
          MetricGrid([
            StatCard(label: 'Impressions', value: compactNum(imp), icon: Icons.visibility_outlined, change: pctChange(imp, pImp)),
            StatCard(label: 'eCPM', value: money(ecpm, d.currency), icon: Icons.price_change_outlined, change: pctChange(ecpm, pEcpm)),
            StatCard(label: 'Clicks', value: compactNum(clk), icon: Icons.ads_click_rounded, change: pctChange(clk, pClk)),
            StatCard(label: 'Ad requests', value: compactNum(req), icon: Icons.swap_vert_rounded, caption: 'CTR ${ctr.toStringAsFixed(2)}%'),
          ]),
          const SizedBox(height: 16),
          const Caption('AdMob estimates; the last 1–2 days can still change.'),
        ],
      );
    }

    Widget apps() {
      if (status != null || d == null) {
        return HubPage(title: 'Apps', actions: _actions(), onRefresh: _reload, children: [status ?? const SizedBox()]);
      }
      final list = d.apps.values.toList()..sort((a, b) => b.earnings.compareTo(a.earnings));
      final total = list.fold(0.0, (a, b) => a + b.earnings);
      final palette = [AppColors.accentOf(context), AppColors.pink, AppColors.warn, AppColors.up, AppColors.mutedOf(context)];
      return HubPage(
        title: 'Apps',
        subtitle: 'Earnings by app · ${d.currency}',
        actions: _actions(),
        onRefresh: _reload,
        children: [
          range,
          const SizedBox(height: 16),
          if (list.isEmpty)
            const HubStatus(icon: Icons.apps_rounded, title: 'No data for this period')
          else ...[
            Panel(
              child: ShareBar(
                parts: [for (final (i, a) in list.indexed) (a.label, a.earnings, palette[i % palette.length])],
                format: (v) => money(v.toDouble(), d.currency),
              ),
            ),
            SectionTitle('Earnings by app', subtitle: 'Last $_days days'),
            Panel(
              child: Column(children: [
                for (final (i, a) in list.indexed)
                  BarRow(
                    label: a.label,
                    value: money(a.earnings, d.currency),
                    hint: '${compactNum(a.impressions)} impressions · eCPM ${money(a.impressions == 0 ? 0 : a.earnings / a.impressions * 1000, d.currency)}',
                    fraction: total == 0 ? 0 : a.earnings / total,
                    color: palette[i % palette.length],
                  ),
              ]),
            ),
          ],
        ],
      );
    }

    Widget breakdown() {
      if (status != null || d == null) {
        return HubPage(title: 'Breakdown', actions: _actions(), onRefresh: _reload, children: [status ?? const SizedBox()]);
      }
      _bd ??= _breakdown(_dim, _days);
      return HubPage(
        title: 'Breakdown',
        subtitle: 'Where the money comes from · last $_days days',
        actions: _actions(),
        onRefresh: () async {
          setState(() => _bd = null);
          await _reload();
        },
        children: [
          Segmented<String>(
            values: const ['AD_UNIT', 'FORMAT', 'COUNTRY'],
            value: _dim,
            label: (v) => switch (v) { 'AD_UNIT' => 'Ad unit', 'FORMAT' => 'Format', _ => 'Country' },
            onChanged: (v) => setState(() {
              _dim = v;
              _bd = _breakdown(v, _days);
            }),
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: _bd,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const HubStatus(loading: true);
              if (snap.hasError) {
                return HubStatus(icon: Icons.error_outline_rounded, title: 'Could not load breakdown', subtitle: '${snap.error}', actionLabel: 'Retry', onAction: () => setState(() => _bd = _breakdown(_dim, _days)));
              }
              final r = snap.data!;
              if (r.rows.isEmpty) return const HubStatus(icon: Icons.bar_chart_rounded, title: 'No data for this period');
              final top = r.rows.first.earnings;
              final total = r.rows.fold(0.0, (a, x) => a + x.earnings);
              return Panel(
                child: Column(children: [
                  for (final x in r.rows)
                    BarRow(
                      label: _dim == 'COUNTRY' ? regionName(x.label.length == 2 ? x.label : x.label) : x.label,
                      value: money(x.earnings, r.currency),
                      hint: '${x.app != null ? '${x.app} · ' : ''}${compactNum(x.impressions)} impressions · eCPM ${money(x.impressions == 0 ? 0 : x.earnings / x.impressions * 1000, r.currency)} · ${total == 0 ? 0 : (x.earnings / total * 100).toStringAsFixed(0)}%',
                      fraction: top <= 0 ? 0 : x.earnings / top,
                    ),
                ]),
              );
            },
          ),
        ],
      );
    }

    return HubShell(tabs: [
      HubTab(icon: Icons.space_dashboard_outlined, selectedIcon: Icons.space_dashboard_rounded, label: 'Overview', page: overview()),
      HubTab(icon: Icons.apps_outlined, selectedIcon: Icons.apps_rounded, label: 'Apps', page: apps()),
      HubTab(icon: Icons.donut_small_outlined, selectedIcon: Icons.donut_small_rounded, label: 'Breakdown', page: breakdown()),
    ]);
  }
}
