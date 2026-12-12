import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../google/google_setup_sheet.dart';
import '../google/hub_google.dart';
import '../hub_ui.dart';
import '../hub_widgets.dart';
import 'ga4_client.dart';
import 'ga4_data.dart';

/// Funnel dashboard for the WallRio app: paywall funnel, limited offers and
/// renewal reminders, and revenue, all read from Google Analytics (GA4).
class FunnelModule extends StatefulWidget {
  const FunnelModule({super.key});
  @override
  State<FunnelModule> createState() => _FunnelModuleState();
}

/// Every report the dashboard runs, by name.
final Map<String, Map<String, dynamic> Function(int days)> _reports = {
  'funnel': (d) => ga4Request(
        days: d,
        dimensions: ['eventName'],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.paywallView, Ev.planSelect, Ev.ctaTap, Ev.dismiss, Ev.launch, Ev.success],
      ),
  'entry': (d) => ga4Request(
        days: d,
        dimensions: ['eventName', Dim.entryPoint],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.paywallView, Ev.ctaTap],
      ),
  'products': (d) => ga4Request(
        days: d,
        dimensions: ['eventName', Dim.plan, Dim.productId],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.planSelect, Ev.ctaTap, Ev.success],
      ),
  'results': (d) => ga4Request(
        days: d,
        dimensions: [Dim.status, Dim.errorCode],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.result],
      ),
  'entitlement': (d) => ga4Request(
        days: d,
        dimensions: [Dim.lostAccess],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.entitlement],
      ),
  'offers': (d) => ga4Request(
        days: d,
        dimensions: ['eventName', Dim.offerKind],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.offerShown, Ev.offerClaim, Ev.offerDismiss, Ev.success],
      ),
  'surfaces': (d) => ga4Request(
        days: d,
        dimensions: ['eventName', Dim.surface],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.offerShown, Ev.offerClaim],
      ),
  'reminders': (d) => ga4Request(
        days: d,
        dimensions: ['eventName'],
        metrics: ['totalUsers', 'eventCount'],
        events: [Ev.reminder, Ev.notificationScheduled, Ev.passExpired],
      ),
  'revTotals': (d) => ga4Request(
        days: d,
        dimensions: [],
        metrics: ['purchaseRevenue', 'ecommercePurchases', 'totalPurchasers'],
      ),
  'revDaily': (d) => ga4Request(days: d, dimensions: ['date'], metrics: ['purchaseRevenue']),
  'revItems': (d) => ga4Request(
        days: d,
        dimensions: ['itemId'],
        metrics: ['itemRevenue', 'itemsPurchased'],
        orderByMetric: 'itemRevenue',
        limit: 20,
      ),
};

/// What the pages draw: the report tables, and what went wrong with any that
/// could not be loaded.
class DashboardData {
  const DashboardData(this.tables, [this.errors = const {}]);
  final Map<String, Ga4Table> tables;
  final Map<String, Ga4Error> errors;

  Ga4Table? table(String key) => tables[key];
  Ga4Error? error(String key) => errors[key];

  /// An error that makes every number meaningless until it is fixed.
  Ga4Error? get blocking {
    for (final e in errors.values) {
      if (e.kind == Ga4ErrorKind.setup ||
          e.kind == Ga4ErrorKind.needsScope ||
          e.kind == Ga4ErrorKind.apiDisabled ||
          e.kind == Ga4ErrorKind.noAccess) {
        return e;
      }
    }
    return null;
  }
}

class _FunnelModuleState extends State<FunnelModule> {
  int _days = 14;
  final Map<String, Ga4Table> _tables = {};
  final Map<String, Ga4Error> _errors = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCached().then((_) => _reload());
  }

  Future<void> _loadCached() async {
    final days = _days;
    for (final key in _reports.keys) {
      final t = await Ga4Client.cached('ga4_${key}_$days');
      if (t != null && mounted && days == _days && !_tables.containsKey(key)) {
        setState(() => _tables[key] = t);
      }
    }
  }

  Future<void> _reload() async {
    final days = _days;
    setState(() {
      _loading = true;
      _errors.clear();
    });
    await Future.wait([
      for (final e in _reports.entries)
        () async {
          try {
            final t = await Ga4Client.run(e.value(days), cacheKey: 'ga4_${e.key}_$days');
            if (mounted && days == _days) _tables[e.key] = t;
          } on Ga4Error catch (err) {
            if (mounted && days == _days) _errors[e.key] = err;
          } catch (err) {
            if (mounted && days == _days) _errors[e.key] = Ga4Error(Ga4ErrorKind.other, '$err');
          }
        }(),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  void _setDays(int v) {
    if (v == _days) return;
    setState(() {
      _days = v;
      _tables.clear();
    });
    _loadCached().then((_) => _reload());
  }

  Future<void> _setup() async {
    final changed = await showGoogleSetup(context);
    if (changed == true) _reload();
  }

  /// Asks Google for access again, so the Analytics permission is included.
  Future<void> _signInAgain() async {
    setState(() => _loading = true);
    final ok = await HubGoogle.instance.signIn();
    if (!mounted) return;
    if (!ok && HubGoogle.instance.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(HubGoogle.instance.lastError!)));
    }
    _reload();
  }

  Future<void> _changeProperty() async {
    final controller = TextEditingController(text: await Ga4Client.property());
    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('GA4 property'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Property ID',
            helperText: 'Analytics → Admin → Property details. WallRio: $defaultGa4Property',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true) {
      await Ga4Client.saveProperty(controller.text);
      _tables.clear();
      _reload();
    }
  }

  List<Widget> _actions() => [
        HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _reload),
        HeaderButton(icon: Icons.analytics_outlined, tooltip: 'GA4 property', onTap: _changeProperty),
        HeaderButton(icon: Icons.manage_accounts_rounded, tooltip: 'Google setup', onTap: _setup),
      ];

  /// A message that replaces a page when the dashboard cannot load anything yet.
  Widget? _status(DashboardData data) {
    final e = data.blocking;
    if (e != null) {
      switch (e.kind) {
        case Ga4ErrorKind.setup:
          return HubStatus(
            icon: Icons.key_rounded,
            title: 'Connect Google',
            subtitle: e.message,
            actionLabel: 'Set up Google access',
            onAction: _setup,
          );
        case Ga4ErrorKind.needsScope:
          return HubStatus(
            icon: Icons.lock_open_rounded,
            title: 'Allow Analytics access',
            subtitle: 'Your Google sign-in was made before the funnel dashboard existed. '
                'Sign in once more and tick the Google Analytics permission.',
            actionLabel: 'Sign in again',
            onAction: _signInAgain,
          );
        case Ga4ErrorKind.apiDisabled:
          return HubStatus(
            icon: Icons.power_settings_new_rounded,
            title: 'Switch on the Analytics Data API',
            subtitle: 'In the Google Cloud project that owns your OAuth client, enable '
                '"Google Analytics Data API", then come back and refresh.',
            actionLabel: 'Open Google Cloud',
            onAction: () => launchUrl(
              Uri.parse(e.detail ?? 'https://console.cloud.google.com/apis/library/analyticsdata.googleapis.com'),
              mode: LaunchMode.externalApplication,
            ),
          );
        case Ga4ErrorKind.noAccess:
          return HubStatus(
            icon: Icons.person_off_outlined,
            title: 'No access to this property',
            subtitle: e.message,
            actionLabel: 'Change property',
            onAction: _changeProperty,
          );
        case Ga4ErrorKind.fieldMissing:
        case Ga4ErrorKind.other:
          break;
      }
    }
    if (data.tables.isEmpty) {
      final any = data.errors.values.isEmpty ? null : data.errors.values.first;
      return any != null
          ? HubStatus(
              icon: Icons.error_outline_rounded,
              title: 'Could not load the funnel',
              subtitle: any.message,
              actionLabel: 'Retry',
              onAction: _reload,
            )
          : const HubStatus(loading: true);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final data = DashboardData(Map.of(_tables), Map.of(_errors));
    final status = _status(data);
    return HubShell(tabs: [
      HubTab(
        icon: Icons.filter_alt_outlined,
        selectedIcon: Icons.filter_alt_rounded,
        label: 'Funnel',
        page: FunnelPage(data: data, days: _days, onDays: _setDays, actions: _actions(), onRefresh: _reload, status: status),
      ),
      HubTab(
        icon: Icons.local_offer_outlined,
        selectedIcon: Icons.local_offer_rounded,
        label: 'Offers',
        page: OffersPage(data: data, days: _days, onDays: _setDays, actions: _actions(), onRefresh: _reload, status: status),
      ),
      HubTab(
        icon: Icons.payments_outlined,
        selectedIcon: Icons.payments_rounded,
        label: 'Revenue',
        page: RevenuePage(data: data, days: _days, onDays: _setDays, actions: _actions(), onRefresh: _reload, status: status),
      ),
    ]);
  }
}

// ───────────────────────────── Shared pieces ─────────────────────────────

Widget _rangePicker(int days, ValueChanged<int> onDays) =>
    Segmented<int>(values: const [7, 14, 30, 90], value: days, label: (v) => '${v}D', onChanged: onDays);

/// A warning that one part of a page could not load, without hiding the rest.
Widget? _partError(Ga4Error? e) => e == null
    ? null
    : Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InfoBanner(
          icon: Icons.hourglass_empty_rounded,
          color: AppColors.warn,
          title: e.kind == Ga4ErrorKind.fieldMissing ? 'Waiting for Google Analytics' : 'Part of this could not load',
          subtitle: e.message,
        ),
      );

String _users(int n) => Fmt.compact(n);

/// Three big numbers side by side.
class _Numbers extends StatelessWidget {
  const _Numbers(this.items);
  final List<(String label, String value, String? sub)> items;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final it in items)
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(it.$1, style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
                const SizedBox(height: 4),
                Text(it.$2, style: AppFonts.number(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
                if (it.$3 != null) ...[
                  const SizedBox(height: 2),
                  Text(it.$3!, style: TextStyle(fontSize: 11.5, color: AppColors.mutedOf(context))),
                ],
              ]),
            ),
        ],
      );
}

// ───────────────────────────── Funnel tab ─────────────────────────────

class FunnelPage extends StatelessWidget {
  const FunnelPage({
    super.key,
    required this.data,
    required this.days,
    required this.onDays,
    required this.actions,
    required this.onRefresh,
    this.status,
  });
  final DashboardData data;
  final int days;
  final ValueChanged<int> onDays;
  final List<Widget> actions;
  final Future<void> Function() onRefresh;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    if (status != null) {
      return HubPage(title: 'Funnel', actions: actions, onRefresh: onRefresh, children: [status!]);
    }
    final funnelTable = data.table('funnel') ?? Ga4Table.empty;
    final f = FunnelSummary(funnelTable);
    final top = f.steps.first.users;
    final colors = [AppColors.accentOf(context), AppColors.pink, AppColors.warn, AppColors.up];
    final entries = entryStats(data.table('entry') ?? Ga4Table.empty);
    final products = productStats(data.table('products') ?? Ga4Table.empty);
    final health = purchaseHealth(
      data.table('results') ?? Ga4Table.empty,
      funnelTable,
      data.table('entitlement') ?? Ga4Table.empty,
    );

    return HubPage(
      title: 'Funnel',
      subtitle: 'Paywall to purchase · people, last $days days',
      actions: actions,
      onRefresh: onRefresh,
      children: [
        _rangePicker(days, onDays),
        const SizedBox(height: 16),
        if (f.noData)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: InfoBanner(
              icon: Icons.info_outline_rounded,
              color: Color(0xFF1A73E8),
              title: 'No funnel events yet',
              subtitle: 'They appear a few hours after users open the app version that has funnel logging.',
            ),
          ),
        ?_partError(data.error('funnel')),
        Panel(
          child: HeroStat(
            label: 'Paywall viewers who paid',
            value: rateText(f.overall),
            caption: '${_users(f.steps.last.users)} of ${_users(top)} people',
            change: f.overall != null && f.prevOverall != null ? change(f.overall!, f.prevOverall!) : null,
            changeLabel: 'vs previous $days days',
          ),
        ),
        const SectionTitle('Funnel', subtitle: 'Each step is the share of people from the step before'),
        Panel(
          child: Column(children: [
            for (final (i, s) in f.steps.indexed)
              BarRow(
                label: s.label,
                value: _users(s.users),
                fraction: top == 0 ? 0 : s.users / top,
                color: colors[i],
                hint: i == 0
                    ? '${_users(f.dismissed.users)} closed it without buying'
                    : '${rateText(f.stepRate(i))} of the step before'
                        '${_stepDelta(f.stepRate(i), f.prevStepRate(i))}',
              ),
          ]),
        ),
        const SizedBox(height: 12),
        MetricGrid([
          StatCard(
            label: 'Paywall viewers',
            value: _users(f.steps.first.users),
            icon: Icons.visibility_outlined,
            change: change(f.steps.first.users, f.steps.first.prevUsers),
            caption: 'vs previous',
          ),
          StatCard(
            label: 'Buyers',
            value: _users(f.steps.last.users),
            icon: Icons.shopping_bag_outlined,
            change: change(f.steps.last.users, f.steps.last.prevUsers),
            caption: 'vs previous',
          ),
          StatCard(
            label: 'Switched plan',
            value: _users(f.switchedPlan.users),
            icon: Icons.swap_horiz_rounded,
            caption: '${rateText(rate(f.switchedPlan.users, top))} of viewers',
          ),
          StatCard(
            label: 'Closed Google Play',
            value: _users(health.canceled),
            icon: Icons.cancel_outlined,
            caption: '${rateText(health.cancelRate)} of those who reached it',
          ),
        ]),
        const SectionTitle('Where they come from', subtitle: 'Paywall visits by entry point'),
        Panel(
          child: entries.isEmpty
              ? const Caption('No paywall visits in this period.')
              : Column(children: [
                  for (final e in entries.take(8))
                    BarRow(
                      label: _entryLabel(e.entry),
                      value: '${_users(e.views)} people',
                      fraction: entries.first.views == 0 ? 0 : e.views / entries.first.views,
                      hint: '${rateText(e.tapRate)} tapped buy',
                    ),
                ]),
        ),
        const SectionTitle('What they choose', subtitle: 'People who picked, tried to buy and paid'),
        ?_partError(data.error('products')),
        Panel(
          child: products.isEmpty
              ? const Caption('No plan choices in this period.')
              : Column(children: [
                  for (final p in products.take(8))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        Expanded(
                          child: Text(p.label,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                        ),
                        _Chip('${_users(p.selected)} picked', AppColors.mutedOf(context)),
                        const SizedBox(width: 6),
                        _Chip('${_users(p.tried)} tried', AppColors.warn),
                        const SizedBox(width: 6),
                        _Chip('${_users(p.bought)} paid', AppColors.up),
                      ]),
                    ),
                ]),
        ),
        const SectionTitle('Problems to watch', subtitle: 'Anything here points to a bug or a risk'),
        ?_partError(data.error('results')),
        MetricGrid([
          StatCard(
            label: 'Purchase errors',
            value: _users(health.failed),
            icon: Icons.error_outline_rounded,
            valueColor: health.failed > 0 ? AppColors.down : null,
            caption: health.errors.isEmpty
                ? 'people who hit an error'
                : health.errors.entries.take(2).map((e) => '${e.key} ${e.value}').join(' · '),
          ),
          StatCard(
            label: 'Lost Pro at launch',
            value: _users(health.lostPeople),
            icon: Icons.lock_outline_rounded,
            valueColor: health.lostPeople > 0 ? AppColors.down : null,
            caption: health.entitlementChecks == 0
                ? 'no checks yet'
                : '${health.lostAccess} launches · ${rateText(health.lostRate)} of ${health.entitlementChecks} checks',
          ),
        ]),
        const SizedBox(height: 16),
        const Caption('Counts are people (GA4 users), not taps. Numbers for the last hours can still change.'),
      ],
    );
  }

  static String _stepDelta(double? now, double? before) {
    if (now == null || before == null) return '';
    final d = now - before;
    if (d.abs() < .05) return '';
    return ' · ${d > 0 ? '+' : '−'}${d.abs().toStringAsFixed(1)} pts vs previous';
  }

  static String _entryLabel(String e) => switch (e) {
        'home' => 'Home',
        'settings' => 'Settings',
        'onboarding' => 'First launch',
        _ => e.replaceAll('_', ' ').replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase()),
      };
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color);
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => TagPill(text, color);
}

// ───────────────────────────── Offers tab ─────────────────────────────

class OffersPage extends StatelessWidget {
  const OffersPage({
    super.key,
    required this.data,
    required this.days,
    required this.onDays,
    required this.actions,
    required this.onRefresh,
    this.status,
  });
  final DashboardData data;
  final int days;
  final ValueChanged<int> onDays;
  final List<Widget> actions;
  final Future<void> Function() onRefresh;
  final Widget? status;

  static const _orange = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    if (status != null) {
      return HubPage(title: 'Offers', actions: actions, onRefresh: onRefresh, children: [status!]);
    }
    final offers = offerStats(data.table('offers') ?? Ga4Table.empty);
    final surfaces = surfaceStats(data.table('surfaces') ?? Ga4Table.empty);
    final reminders = ReminderSummary(data.table('reminders') ?? Ga4Table.empty);
    final noOffers = offers.every((o) => o.shown == 0 && o.bought == 0);
    final comeback = offers.firstWhere((o) => o.kind == 'comeback');

    return HubPage(
      title: 'Offers',
      subtitle: 'Limited offers and renewal reminders · last $days days',
      actions: actions,
      onRefresh: onRefresh,
      children: [
        _rangePicker(days, onDays),
        const SizedBox(height: 16),
        ?_partError(data.error('offers')),
        if (noOffers && data.error('offers') == null)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: InfoBanner(
              icon: Icons.info_outline_rounded,
              color: Color(0xFF1A73E8),
              title: 'No offer activity yet',
              subtitle: 'Offers are counted once users have the app version that includes them.',
            ),
          ),
        for (final o in offers) ...[
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(offerTitle(o.kind),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
                ),
                if (o.prevBuyRate != null && o.buyRate != null) ChangeBadge(change(o.buyRate!, o.prevBuyRate!), small: true),
              ]),
              const SizedBox(height: 2),
              Caption(offerHint(o.kind)),
              const SizedBox(height: 14),
              _Numbers([
                ('Saw it', _users(o.shown), null),
                ('Tapped it', _users(o.claimed), '${rateText(o.claimRate)} of viewers'),
                ('Paid', _users(o.bought), '${rateText(o.buyRate)} of viewers'),
              ]),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: o.shown == 0 ? 0 : (o.bought / o.shown).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: AppColors.pillBgOf(context),
                  valueColor: const AlwaysStoppedAnimation(_orange),
                ),
              ),
              const SizedBox(height: 8),
              Caption('${_users(o.dismissed)} dismissed it'),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        const SectionTitle('Where offers are seen', subtitle: 'Offer views and taps by place'),
        ?_partError(data.error('surfaces')),
        Panel(
          child: surfaces.isEmpty
              ? const Caption('No offer views in this period.')
              : Column(children: [
                  for (final s in surfaces)
                    BarRow(
                      label: surfaceLabel(s.surface),
                      value: '${_users(s.shown)} people',
                      fraction: surfaces.first.shown == 0 ? 0 : s.shown / surfaces.first.shown,
                      hint: '${rateText(s.claimRate)} tapped it',
                      color: _orange,
                    ),
                ]),
        ),
        const SectionTitle('Renewal reminders', subtitle: 'Before a pass ends, and after'),
        ?_partError(data.error('reminders')),
        MetricGrid([
          StatCard(
            label: 'Saw "ending soon"',
            value: _users(reminders.strip.users),
            icon: Icons.hourglass_bottom_rounded,
            change: change(reminders.strip.users, reminders.strip.prevUsers),
            caption: 'home screen strip',
          ),
          StatCard(
            label: 'Reminders set',
            value: _users(reminders.notifications.users),
            icon: Icons.notifications_active_outlined,
            caption: 'notifications set',
          ),
          StatCard(
            label: 'Passes ended',
            value: _users(reminders.ended.users),
            icon: Icons.event_busy_outlined,
            change: change(reminders.ended.users, reminders.ended.prevUsers),
            caption: 'Pro ran out',
          ),
          StatCard(
            label: 'Came back and paid',
            value: _users(comeback.bought),
            icon: Icons.replay_rounded,
            valueColor: comeback.bought > 0 ? AppColors.up : null,
            caption: comeback.shown == 0 ? 'welcome-back offer' : '${rateText(comeback.buyRate)} of ${_users(comeback.shown)} who saw it',
          ),
        ]),
        const SizedBox(height: 16),
        const Caption('Offer buyers are matched with the offer that was open when they paid.'),
      ],
    );
  }
}

// ───────────────────────────── Revenue tab ─────────────────────────────

class RevenuePage extends StatelessWidget {
  const RevenuePage({
    super.key,
    required this.data,
    required this.days,
    required this.onDays,
    required this.actions,
    required this.onRefresh,
    this.status,
  });
  final DashboardData data;
  final int days;
  final ValueChanged<int> onDays;
  final List<Widget> actions;
  final Future<void> Function() onRefresh;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    if (status != null) {
      return HubPage(title: 'Revenue', actions: actions, onRefresh: onRefresh, children: [status!]);
    }
    final totals = data.table('revTotals') ?? Ga4Table.empty;
    final r = revenueSummary(totals);
    final cur = r.currency ?? 'USD';
    final daily = dailyRevenue(data.table('revDaily') ?? Ga4Table.empty);
    final items = itemRevenue(data.table('revItems') ?? Ga4Table.empty);
    final top = items.isEmpty ? 0.0 : items.first.revenue;

    return HubPage(
      title: 'Revenue',
      subtitle: 'In-app purchases from Google Analytics · $cur',
      actions: actions,
      onRefresh: onRefresh,
      children: [
        _rangePicker(days, onDays),
        const SizedBox(height: 16),
        ?_partError(data.error('revTotals')),
        if (r.noData && data.error('revTotals') == null)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: InfoBanner(
              icon: Icons.info_outline_rounded,
              color: Color(0xFF1A73E8),
              title: 'No purchases recorded yet',
              subtitle: 'Google Analytics collects Play purchases automatically; they can take a day to show.',
            ),
          ),
        Panel(
          child: HeroStat(
            label: 'Revenue · last $days days',
            value: money(r.revenue, cur),
            change: change(r.revenue, r.prevRevenue),
            changeLabel: 'vs previous $days days',
          ),
        ),
        const SectionTitle('Daily revenue'),
        Panel(
          child: AreaTrendChart(
            [for (final d in daily) (d.$1, (d.$2 * 100).round())],
            format: (v) => money(v / 100, cur),
          ),
        ),
        const SizedBox(height: 12),
        MetricGrid([
          StatCard(
            label: 'Purchases',
            value: _users(r.purchases),
            icon: Icons.receipt_long_outlined,
            change: change(r.purchases, r.prevPurchases),
            caption: 'vs previous',
          ),
          StatCard(
            label: 'Buyers',
            value: _users(r.buyers),
            icon: Icons.people_outline_rounded,
            change: change(r.buyers, r.prevBuyers),
            caption: 'vs previous',
          ),
          StatCard(
            label: 'Average purchase',
            value: r.average == null ? '–' : money(r.average!, cur),
            icon: Icons.price_change_outlined,
          ),
          StatCard(
            label: 'Per buyer',
            value: r.buyers == 0 ? '–' : money(r.revenue / r.buyers, cur),
            icon: Icons.person_outline_rounded,
          ),
        ]),
        const SectionTitle('By product', subtitle: 'What earned the most'),
        ?_partError(data.error('revItems')),
        Panel(
          child: items.isEmpty
              ? const Caption('No product revenue in this period.')
              : Column(children: [
                  for (final i in items.take(10))
                    BarRow(
                      label: i.label,
                      value: money(i.revenue, cur),
                      fraction: top == 0 ? 0 : i.revenue / top,
                      hint: '${i.purchases} ${i.purchases == 1 ? 'purchase' : 'purchases'}',
                    ),
                ]),
        ),
        const SizedBox(height: 16),
        const Caption('Revenue is what Google Analytics records for Play purchases, before Google\'s fee and refunds. '
            'The Play Console tab has the payout figures.'),
      ],
    );
  }
}
