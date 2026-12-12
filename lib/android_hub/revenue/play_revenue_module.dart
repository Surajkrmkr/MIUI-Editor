import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../google/google_setup_sheet.dart';
import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../theme_stats/core/dates.dart';
import 'play_data.dart';

String _usd(double v) => money(v, 'USD');

class PlayRevenueModule extends StatefulWidget {
  const PlayRevenueModule({super.key});
  @override
  State<PlayRevenueModule> createState() => _PlayRevenueModuleState();
}

class _PlayRevenueModuleState extends State<PlayRevenueModule> {
  int _days = 30;
  PlayData? _data;
  List<MonthEarnings>? _earn;
  Object? _error;
  bool _loading = true, _needsSetup = false;
  String _filter = 'All';
  String _purchaseQuery = '';
  int _salesLimit = 100;
  int _historyDays = 180;
  bool _requestInFlight = false;

  @override
  void initState() {
    super.initState();
    cachedPlayData().then((c) {
      if (c != null && mounted && _data == null) setState(() => _data = c);
    });
    _reload(force: false);
  }

  Future<void> _reload({bool force = true}) async {
    if (!mounted || _requestInFlight) return;
    _requestInFlight = true;
    setState(() {
      _loading = true;
      _needsSetup = false;
    });
    loadEarnings()
        .then((e) {
          if (mounted) setState(() => _earn = e);
        })
        .catchError((Object _) {});
    try {
      // Twice the longest range, so the 90-day view still has its comparison.
      final d = await loadPlayData(force: force, minDays: _historyDays);
      if (!mounted) return;
      setState(() {
        _data = d;
        _error = null;
      });
    } on PlaySetupNeeded {
      if (mounted) setState(() => _needsSetup = true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      _requestInFlight = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setup() async {
    final changed = await showGoogleSetup(context, needBucket: true);
    if (changed == true) _reload();
  }

  List<Widget> _actions() => [
    HeaderButton(
      icon: Icons.refresh_rounded,
      tooltip: 'Refresh',
      busy: _loading,
      onTap: () => _reload(),
    ),
    HeaderButton(
      icon: Icons.manage_accounts_rounded,
      tooltip: 'Google setup',
      onTap: _setup,
    ),
  ];

  Widget? _status() {
    if (_needsSetup) {
      return HubStatus(
        icon: Icons.key_rounded,
        title: 'Connect Play Console',
        subtitle:
            'Add the report bucket (Play Console → Download reports → Financial) and sign in.',
        actionLabel: 'Set up Google access',
        onAction: _setup,
      );
    }
    if (_data == null) {
      return _error != null
          ? HubStatus(
              icon: Icons.error_outline_rounded,
              title: 'Could not load revenue',
              subtitle: '$_error',
              actionLabel: 'Retry',
              onAction: () => _reload(),
            )
          : const HubStatus(loading: true);
    }
    return null;
  }

  Widget _page(
    String title,
    String? subtitle,
    List<Widget> Function(PlayData d) body,
  ) => Builder(
    builder: (context) {
      final d = _data, status = _status();
      return HubPage(
        title: title,
        subtitle: d == null ? null : subtitle,
        actions: _actions(),
        onRefresh: () => _reload(),
        children: status != null || d == null
            ? [status ?? const SizedBox()]
            : [
              if (_loading) const Padding(padding: EdgeInsets.only(bottom: 16), child: LinearProgressIndicator()),
                if (_error != null)
                  HubStatus(
                    icon: Icons.warning_amber_rounded,
                    title: 'Could not refresh reports',
                    subtitle: 'Showing saved data. $_error',
                    actionLabel: 'Retry',
                    onAction: () => _reload(),
                  ),
                ...body(d),
              ],
      );
    },
  );

  List<Color> _palette(BuildContext c) => [
    AppColors.accentOf(c),
    AppColors.pink,
    AppColors.warn,
    AppColors.up,
    AppColors.mutedOf(c),
  ];

  @override
  Widget build(BuildContext context) => HubShell(
    tabs: [
      HubTab(
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard_rounded,
        label: 'Overview',
        page: _page('Play Revenue', 'Google Play sales · USD', _overview),
      ),
      HubTab(
        icon: Icons.apps_outlined,
        selectedIcon: Icons.apps_rounded,
        label: 'Apps',
        page: _page('Apps', 'Revenue by app · USD', _apps),
      ),
      HubTab(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: 'Sales',
        page: _page('Sales', 'Every purchase, renewal and refund', _activity),
      ),
      HubTab(
        icon: Icons.public_outlined,
        selectedIcon: Icons.public_rounded,
        label: 'Countries',
        page: _page('Countries', 'Revenue by country · USD', _countries),
      ),
      HubTab(
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet_rounded,
        label: 'Payouts',
        page: _page('Payouts', 'What reaches you after fees and tax', _payouts),
      ),
    ],
  );

  Widget get _range => Segmented<int>(
    values: const [7, 14, 30, 90],
    value: _days,
    label: (v) => '${v}D',
    onChanged: (v) => setState(() => _days = v),
  );

  // ---------- overview ----------

  List<Widget> _overview(PlayData d) {
    final t = PlayData.today(), end = PlayData.dayOffset(1);
    final from = PlayData.dayOffset(-(_days - 1)),
        prevFrom = PlayData.dayOffset(-(2 * _days - 1));
    final cur = d.between(from, end).toList();
    final total = d.revenue(from, end), prev = d.revenue(prevFrom, from);
    final charged = cur.where((x) => !x.refund).toList(),
        refunds = cur.where((x) => x.refund).toList();
    final perDay = <DateTime, double>{
      for (var i = 0; i < _days; i++)
        DateTime(from.year, from.month, from.day + i): 0,
    };
    for (final x in cur) {
      perDay[x.day] = (perDay[x.day] ?? 0) + x.usd;
    }
    var started = 0, cancelled = 0;
    d.subs.forEach((day, s) {
      if (!day.isBefore(from) && day.isBefore(end)) {
        started += s.started;
        cancelled += s.cancelled;
      }
    });
    final lastSubDay = d.subs.keys.isEmpty
        ? null
        : (d.subs.keys.toList()..sort()).last;
    final byType = <String, double>{};
    for (final x in cur) {
      final k = x.isSub
          ? 'Subscriptions'
          : (x.isPaidApp ? 'Paid app' : 'One-time purchases');
      byType[k] = (byType[k] ?? 0) + x.usd;
    }
    final types = byType.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final pal = _palette(context);
    int kind(String k) => charged.where((x) => x.kind == k).length;

    return [
      const SectionTitle('At a glance', subtitle: 'Net revenue after refunds'),
      MetricGrid([
        for (final p in RevPeriod.standard())
          StatCard(
            label: p.label,
            value: _usd(d.revenue(p.from, p.to)),
            change: pctChange(
              d.revenue(p.from, p.to),
              d.revenue(p.prevFrom, p.prevTo),
            ),
            caption: p.versus,
          ),
      ]),
      const SectionTitle('Trend', subtitle: 'Pick a range'),
      _range,
      const SizedBox(height: 16),
      Panel(
        child: HeroStat(
          label: 'Revenue · last $_days days',
          value: _usd(total),
          change: pctChange(total, prev),
          changeLabel: 'vs previous $_days days',
        ),
      ),
      const SizedBox(height: 12),
      Panel(
        child: AreaTrendChart([
          for (final e in perDay.entries)
            (Ymd.fromDate(e.key), (e.value * 100).round()),
        ], format: (v) => _usd(v / 100)),
      ),
      SectionTitle('Sales activity', subtitle: 'Last $_days days'),
      MetricGrid([
        StatCard(
          label: 'Purchases',
          value: '${kind('Purchase')}',
          icon: Icons.shopping_bag_outlined,
          caption: 'one-time & paid app',
        ),
        StatCard(
          label: 'New subscriptions',
          value: '${kind('New subscription')}',
          icon: Icons.person_add_alt_1_outlined,
          caption: 'paid from day one',
        ),
        StatCard(
          label: 'Trials converted',
          value: '${kind('Trial converted')}',
          icon: Icons.verified_outlined,
          caption: 'paid after free trial',
        ),
        StatCard(
          label: 'Renewals',
          value: '${kind('Renewal')}',
          icon: Icons.autorenew_rounded,
        ),
        StatCard(
          label: 'Refunds',
          value: '${refunds.length}',
          icon: Icons.undo_rounded,
          valueColor: refunds.isEmpty ? null : AppColors.down,
          caption: refunds.isEmpty
              ? null
              : _usd(refunds.fold(0.0, (a, x) => a + x.usd)),
        ),
        StatCard(
          label: 'Avg sale',
          value: _usd(
            charged.isEmpty
                ? 0
                : charged.fold(0.0, (a, x) => a + x.usd) / charged.length,
          ),
          icon: Icons.sell_outlined,
        ),
      ]),
      if (d.subs.isNotEmpty) ...[
        SectionTitle(
          'Subscribers',
          subtitle: 'From Play\'s subscription report',
        ),
        MetricGrid([
          StatCard(
            label: 'Active now',
            value: '${d.subs[lastSubDay]!.active}',
            icon: Icons.groups_2_outlined,
            caption: 'as of ${DateFormat('d MMM').format(lastSubDay!)}',
          ),
          StatCard(
            label: 'Started',
            value: '$started',
            icon: Icons.play_circle_outline_rounded,
            caption: 'incl. free trials',
          ),
          StatCard(
            label: 'Cancelled',
            value: '$cancelled',
            icon: Icons.cancel_outlined,
            valueColor: cancelled == 0 ? null : AppColors.down,
          ),
          StatCard(
            label: 'Net change',
            value:
                '${started - cancelled >= 0 ? '+' : ''}${started - cancelled}',
            icon: Icons.trending_up_rounded,
          ),
        ]),
      ],
      if (types.isNotEmpty) ...[
        SectionTitle(
          'Revenue mix',
          subtitle: 'By product type · last $_days days',
        ),
        Panel(
          child: ShareBar(
            parts: [
              for (final (i, e) in types.indexed)
                (e.key, e.value, pal[i % pal.length]),
            ],
            format: (v) => _usd(v.toDouble()),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Caption(
        'Item price before tax and Google\'s fee, refunds subtracted, converted to USD at today\'s exchange rates. '
        'Play updates these reports about once a day, so today can lag.${d.unconverted > 0 ? ' ${d.unconverted} sales had no exchange rate and are left out.' : ''}'
        '${t.day == 1 ? ' New month: this month starts empty.' : ''}',
      ),
    ];
  }

  // ---------- apps ----------

  List<Widget> _apps(PlayData d) {
    final periods = RevPeriod.standard();
    final month = periods[3];
    final pkgs = d.txs.map((x) => x.pkg).toSet().toList()
      ..sort(
        (a, b) => d
            .revenue(month.from, month.to, pkg: b)
            .compareTo(d.revenue(month.from, month.to, pkg: a)),
      );
    if (pkgs.isEmpty)
      return [const HubStatus(icon: Icons.apps_rounded, title: 'No sales yet')];
    final pal = _palette(context);
    final from = PlayData.dayOffset(-(_days - 1)), end = PlayData.dayOffset(1);
    final share = [
      for (final p in pkgs) (d.appName(p), d.revenue(from, end, pkg: p)),
    ].where((e) => e.$2 > 0).toList();

    return [
      _range,
      const SizedBox(height: 16),
      if (share.isNotEmpty)
        Panel(
          child: ShareBar(
            parts: [
              for (final (i, e) in share.indexed)
                (e.$1, e.$2, pal[i % pal.length]),
            ],
            format: (v) => _usd(v.toDouble()),
          ),
        ),
      for (final (i, pkg) in pkgs.indexed) ...[
        SectionTitle(d.appName(pkg), subtitle: pkg),
        Panel(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            children: [
              for (final p in periods)
                StatLine(
                  label: p.label,
                  value: _usd(d.revenue(p.from, p.to, pkg: pkg)),
                  change: pctChange(
                    d.revenue(p.from, p.to, pkg: pkg),
                    d.revenue(p.prevFrom, p.prevTo, pkg: pkg),
                  ),
                  dot: pal[i % pal.length],
                ),
            ],
          ),
        ),
        ..._products(d, pkg, from, end, pal[i % pal.length]),
      ],
    ];
  }

  List<Widget> _products(
    PlayData d,
    String pkg,
    DateTime from,
    DateTime end,
    Color color,
  ) {
    final by = <String, ({double amt, int n})>{};
    for (final x in d.between(from, end, pkg: pkg)) {
      final k = d.skuName(x);
      final p = by[k];
      by[k] = (amt: (p?.amt ?? 0) + x.usd, n: (p?.n ?? 0) + (x.refund ? 0 : 1));
    }
    final list = by.entries.where((e) => e.value.n > 0).toList()
      ..sort((a, b) => b.value.amt.compareTo(a.value.amt));
    if (list.length < 2) return const [];
    final top = list.first.value.amt;
    return [
      const SizedBox(height: 12),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Caption('Products · last $_days days'),
            const SizedBox(height: 4),
            for (final e in list.take(8))
              BarRow(
                label: e.key,
                value: _usd(e.value.amt),
                hint: '${e.value.n} sale${e.value.n == 1 ? '' : 's'}',
                fraction: top <= 0 ? 0 : e.value.amt / top,
                color: color,
              ),
          ],
        ),
      ),
    ];
  }

  // ---------- activity ----------

  static const _filters = [
    'All',
    'Purchase',
    'New subscription',
    'Trial converted',
    'Renewal',
    'Refund',
  ];

  (IconData, Color) _look(BuildContext c, String kind) => switch (kind) {
    'Refund' => (Icons.undo_rounded, AppColors.down),
    'Renewal' => (Icons.autorenew_rounded, AppColors.accentOf(c)),
    'New subscription' => (Icons.person_add_alt_1_rounded, AppColors.up),
    'Trial converted' => (Icons.verified_rounded, AppColors.up),
    _ => (Icons.shopping_bag_rounded, AppColors.warn),
  };

  List<Widget> _activity(PlayData d) {
    final from = PlayData.dayOffset(1 - _historyDays);
    final matches =
        d.txs
            .where(
              (transaction) =>
                  (_filter == 'All' || transaction.kind == _filter) &&
                    (_historyDays == 0 || !transaction.time.isBefore(from)) &&
                    (_purchaseQuery.isEmpty || '${transaction.order} ${transaction.sku} ${d.skuName(transaction)} ${d.appName(transaction.pkg)} ${transaction.country}'
                      .toLowerCase()
                      .contains(_purchaseQuery)),
            )
            .toList()
          ..sort((first, second) => second.time.compareTo(first.time));
    final list = matches.take(_salesLimit).toList();
    final today = PlayData.today();
    String dayLabel(DateTime day) {
      final diff = today.difference(day).inDays;
      return diff == 0
          ? 'Today'
          : diff == 1
          ? 'Yesterday'
          : DateFormat('EEE, d MMM').format(day);
    }

    final byDay = <DateTime, List<Tx>>{};
    for (final x in list) {
      byDay.putIfAbsent(x.day, () => []).add(x);
    }
    return [
      Segmented<int>(
        values: const [180, 365, 730, 0],
        value: _historyDays,
        label: (days) => switch (days) {
          180 => '6 mo',
          365 => '1 yr',
          730 => '2 yr',
          _ => 'All',
        },
        onChanged: (days) {
          if (_loading) return;
          setState(() {
            _historyDays = days;
            _salesLimit = 100;
          });
          _reload();
        },
      ),
      const SizedBox(height: 16),
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search_rounded),
          hintText: 'Search orders, products or countries',
        ),
        onChanged: (value) => setState(() {
          _purchaseQuery = value.trim().toLowerCase();
          _salesLimit = 100;
        }),
      ),
      const SizedBox(height: 16),
      ChipRow<String>(
        values: _filters,
        value: _filter,
        label: (f) => f == 'All'
            ? 'All'
            : (f == 'Purchase'
                  ? 'Purchases'
                  : '${f}s'.replaceFirst('converteds', 'converted')),
        onChanged: (v) => setState(() {
          _filter = v;
          _salesLimit = 100;
        }),
      ),
      if (list.isEmpty)
        const HubStatus(
          icon: Icons.receipt_long_outlined,
          title: 'Nothing here yet',
        ),
      for (final e in byDay.entries) ...[
        SectionTitle(
          dayLabel(e.key),
          subtitle:
              '${e.value.length} event${e.value.length == 1 ? '' : 's'} · ${_usd(e.value.fold(0.0, (a, x) => a + x.usd))}',
        ),
        for (final transaction in e.value)
          _TxRow(transaction, d, _look(context, transaction.kind)),
      ],
      if (matches.length > list.length)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.expand_more_rounded),
            label: Text(
              'Load more (${matches.length - list.length} remaining)',
            ),
            onPressed: () => setState(() => _salesLimit += 100),
          ),
        ),
      const SizedBox(height: 16),
      Caption(
        '${list.length} of ${matches.length} loaded events. Financial reports do not include app sessions, checkout starts or individual cancellations.',
      ),
    ];
  }

  // ---------- payouts ----------

  List<Widget> _payouts(PlayData d) {
    final e = _earn;
    if (e == null) return const [HubStatus(loading: true)];
    if (e.isEmpty) {
      return const [
        HubStatus(
          icon: Icons.hourglass_empty_rounded,
          title: 'No closed month yet',
          subtitle:
              'Google publishes the earnings report a few days after each month ends.',
        ),
      ];
    }
    String m(MonthEarnings x, double v) => money(v, x.currency);
    final last = e.first;
    String name(String ym) => DateFormat('MMMM yyyy').format(
      DateTime(int.parse(ym.substring(0, 4)), int.parse(ym.substring(4))),
    );
    return [
      Panel(
        child: HeroStat(
          label: 'Net payout · ${name(last.ym)}',
          value: m(last, last.net),
          change: e.length > 1 ? pctChange(last.net, e[1].net) : null,
          changeLabel: 'vs ${e.length > 1 ? name(e[1].ym) : ''}',
        ),
      ),
      for (final x in e) ...[
        SectionTitle(name(x.ym), subtitle: 'Paid in ${x.currency}'),
        Panel(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            children: [
              StatLine(label: 'Sales', value: m(x, x.sales), dot: AppColors.up),
              StatLine(
                label: 'Refunds',
                value: m(x, x.refunds),
                dot: AppColors.down,
              ),
              StatLine(
                label: 'Tax collected',
                value: m(x, x.tax),
                dot: AppColors.warn,
              ),
              StatLine(
                label: 'Google fee',
                value: m(x, x.fees),
                dot: AppColors.mutedOf(context),
              ),
              if (x.other.abs() > .005)
                StatLine(label: 'Other', value: m(x, x.other)),
              const Divider(),
              StatLine(
                label: 'Net payout',
                value: m(x, x.net),
                dot: AppColors.accentOf(context),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 16),
      const Caption(
        'From Google\'s monthly earnings report, in your payout currency, so it matches your bank. The current month appears once Google closes it.',
      ),
    ];
  }

  // ---------- countries ----------

  List<Widget> _countries(PlayData d) {
    final from = PlayData.dayOffset(-(_days - 1)), end = PlayData.dayOffset(1);
    final by = <String, ({double amt, int n})>{};
    for (final x in d.between(from, end)) {
      final p = by[x.country];
      by[x.country] = (
        amt: (p?.amt ?? 0) + x.usd,
        n: (p?.n ?? 0) + (x.refund ? 0 : 1),
      );
    }
    final list = by.entries.toList()
      ..sort((a, b) => b.value.amt.compareTo(a.value.amt));
    if (list.isEmpty)
      return [
        _range,
        const HubStatus(
          icon: Icons.public_outlined,
          title: 'No sales in this period',
        ),
      ];
    final top = list.first.value.amt;
    return [
      _range,
      SectionTitle('Top countries', subtitle: 'Last $_days days'),
      Panel(
        child: Column(
          children: [
            for (final c in list.take(20))
              BarRow(
                label: regionName(c.key),
                value: _usd(c.value.amt),
                hint: '${c.value.n} sale${c.value.n == 1 ? '' : 's'}',
                fraction: top <= 0 ? 0 : c.value.amt / top,
              ),
          ],
        ),
      ),
    ];
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow(this.x, this.d, this.look);
  final Tx x;
  final PlayData d;
  final (IconData, Color) look;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _PurchaseTimeline(transaction: x, data: d),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: look.$2.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(look.$1, size: 19, color: look.$2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.skuName(x),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOf(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TagPill(x.kind, look.$2),
                      Text(
                        '${d.skuName(x) == d.appName(x.pkg) ? 'Paid app' : d.appName(x.pkg)} · ${regionName(x.country)} · ${DateFormat('h:mm a').format(x.time)}',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 92,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _usd(x.usd),
                      style: AppFonts.number(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: x.refund
                            ? AppColors.down
                            : AppColors.textOf(context),
                      ),
                    ),
                  ),
                  if (x.currency != 'USD')
                    Text(
                      '${x.currency} ${NumberFormat.decimalPattern().format(x.amount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 10.5),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 18, color: muted),
          ],
        ),
      ),
    );
  }
}

class _PurchaseTimeline extends StatelessWidget {
  const _PurchaseTimeline({required this.transaction, required this.data});
  final Tx transaction;
  final PlayData data;

  @override
  Widget build(BuildContext context) {
    final events =
        data.txs
            .where(
              (event) =>
                  event.pkg == transaction.pkg &&
                  (transaction.order.isEmpty
                      ? identical(event, transaction)
                      : event.orderFamily == transaction.orderFamily),
            )
            .toList()
          ..sort((first, second) => second.time.compareTo(first.time));
    final scheme = Theme.of(context).colorScheme;
    final total = events.fold(0.0, (amount, event) => amount + event.usd);
    return FractionallySizedBox(
      heightFactor: .9,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.skuName(transaction),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${data.appName(transaction.pkg)} · ${regionName(transaction.country)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    transaction.order.isEmpty
                        ? 'Order ID unavailable'
                        : transaction.orderFamily,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Net revenue',
                          style: TextStyle(color: scheme.onPrimaryContainer),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _usd(total),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          '${events.length} reported events',
                          style: TextStyle(color: scheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.visibility_off_outlined),
                    title: Text('Last seen in app'),
                    subtitle: Text('Not tracked by Play financial reports'),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.shopping_cart_outlined),
                    title: Text('Checkout started'),
                    subtitle: Text('No linked app-event telemetry'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Purchase timeline',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Caption(
                    'Reported events only, newest first. Earlier events outside the loaded report range may be missing. This order does not identify an app user.',
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            sliver: SliverList.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final color = event.refund ? scheme.error : scheme.primary;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 32,
                        child: Column(
                          children: [
                            Icon(
                              event.refund
                                  ? Icons.undo_rounded
                                  : Icons.check_circle_rounded,
                              color: color,
                              size: 24,
                            ),
                            if (index < events.length - 1)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  color: scheme.outlineVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.kind == 'Purchase'
                                    ? 'Purchase completed'
                                    : event.kind,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(color: color),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat(
                                  'd MMM yyyy · h:mm:ss a',
                                ).format(event.time),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _usd(event.usd),
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (event.currency != 'USD')
                                Text(
                                  '${event.currency} ${NumberFormat.decimalPattern().format(event.amount)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              if (event.offer.isNotEmpty)
                                Text(
                                  event.offer,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              SelectableText(
                                event.order,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
