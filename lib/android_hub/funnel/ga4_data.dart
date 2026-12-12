import 'dart:convert';

/// GA4 property that holds the WallRio app's events (Firebase project
/// wallrio-e551b). Can be changed from the dashboard's settings.
const defaultGa4Property = '370060122';

/// The two periods every report compares.
const currentRange = 'current';
const previousRange = 'previous';

/// Event names the WallRio app sends (see `PurchaseAnalytics` in the app).
abstract final class Ev {
  static const paywallView = 'paywall_view';
  static const planSelect = 'paywall_plan_select';
  static const ctaTap = 'paywall_cta_tap';
  static const dismiss = 'paywall_dismiss';
  static const launch = 'purchase_launch';
  static const result = 'purchase_result';
  static const success = 'purchase_success';
  static const entitlement = 'entitlement_check';
  static const offerShown = 'limited_offer_shown';
  static const offerClaim = 'limited_offer_claim';
  static const offerDismiss = 'limited_offer_dismiss';
  static const reminder = 'pass_reminder_shown';
  static const notificationScheduled = 'offer_notification_scheduled';
  static const passExpired = 'pass_expired';
}

/// Custom dimensions registered in GA4 for these events.
abstract final class Dim {
  static const entryPoint = 'customEvent:entry_point';
  static const plan = 'customEvent:plan';
  static const productId = 'customEvent:product_id';
  static const status = 'customEvent:purchase_status';
  static const errorCode = 'customEvent:error_code';
  static const lostAccess = 'customEvent:lost_access';
  static const offerKind = 'customEvent:offer_kind';
  static const surface = 'customEvent:surface';
}

// ───────────────────────────── GA4 Data API ─────────────────────────────

/// One row of a report: the value of each dimension and metric by name.
class Ga4Row {
  const Ga4Row(this.dims, this.metrics);
  final Map<String, String> dims;
  final Map<String, double> metrics;

  String dim(String name) {
    final v = dims[name];
    return v == null || v == '(not set)' ? '' : v;
  }

  double metric(String name) => metrics[name] ?? 0;
}

/// A parsed `runReport` response.
class Ga4Table {
  const Ga4Table(this.rows, {this.currency});
  final List<Ga4Row> rows;

  /// Currency of revenue metrics (the property's reporting currency).
  final String? currency;

  static const empty = Ga4Table([]);

  factory Ga4Table.parse(String body) {
    final j = jsonDecode(body) as Map<String, dynamic>;
    final dimNames = [
      for (final h in (j['dimensionHeaders'] as List? ?? const [])) (h as Map)['name'] as String,
    ];
    final metNames = [
      for (final h in (j['metricHeaders'] as List? ?? const [])) (h as Map)['name'] as String,
    ];
    final rows = <Ga4Row>[];
    for (final r in (j['rows'] as List? ?? const [])) {
      final m = r as Map<String, dynamic>;
      final dv = (m['dimensionValues'] as List? ?? const []);
      final mv = (m['metricValues'] as List? ?? const []);
      rows.add(Ga4Row(
        {for (var i = 0; i < dimNames.length && i < dv.length; i++) dimNames[i]: '${(dv[i] as Map)['value']}'},
        {
          for (var i = 0; i < metNames.length && i < mv.length; i++)
            metNames[i]: double.tryParse('${(mv[i] as Map)['value']}') ?? 0,
        },
      ));
    }
    return Ga4Table(rows, currency: (j['metadata'] as Map?)?['currencyCode'] as String?);
  }

  /// Rows of one of the two compared periods.
  Iterable<Ga4Row> range(String name) => rows.where((r) => r.dims['dateRange'] == name);

  bool get isEmpty => rows.isEmpty;
}

/// Builds a `runReport` body that always asks for the current period and the
/// one before it, so every number can show its change.
Map<String, dynamic> ga4Request({
  required int days,
  required List<String> dimensions,
  required List<String> metrics,
  List<String>? events,
  String? orderByMetric,
  int? limit,
}) =>
    {
      'dateRanges': [
        {'name': currentRange, 'startDate': '${days - 1}daysAgo', 'endDate': 'today'},
        {'name': previousRange, 'startDate': '${days * 2 - 1}daysAgo', 'endDate': '${days}daysAgo'},
      ],
      'dimensions': [for (final d in dimensions) {'name': d}],
      'metrics': [for (final m in metrics) {'name': m}],
      if (events != null)
        'dimensionFilter': {
          'filter': {
            'fieldName': 'eventName',
            'inListFilter': {'values': events},
          },
        },
      if (orderByMetric != null)
        'orderBys': [
          {
            'metric': {'metricName': orderByMetric},
            'desc': true,
          },
        ],
      if (limit != null) 'limit': '$limit',
      'keepEmptyRows': false,
    };

enum Ga4ErrorKind {
  /// Not signed in, or the Google client is not set up.
  setup,

  /// The saved sign-in predates the Analytics permission.
  needsScope,

  /// The Analytics Data API is switched off in the Google Cloud project.
  apiDisabled,

  /// The signed-in account cannot read this GA4 property.
  noAccess,

  /// A custom dimension is not (yet) available to the API.
  fieldMissing,
  other,
}

class Ga4Error implements Exception {
  const Ga4Error(this.kind, this.message, {this.detail});
  final Ga4ErrorKind kind;
  final String message;

  /// A link or field name that helps fix it.
  final String? detail;

  /// Works out what went wrong from an API error response.
  factory Ga4Error.fromResponse(int status, String body) {
    final lower = body.toLowerCase();
    if (status == 401 ||
        lower.contains('access_token_scope_insufficient') ||
        lower.contains('insufficient authentication scopes')) {
      return const Ga4Error(
        Ga4ErrorKind.needsScope,
        'Google needs to ask for Analytics access once more.',
      );
    }
    if (status == 403 && (lower.contains('service_disabled') || lower.contains('has not been used in project'))) {
      final link = RegExp(r'https://console\.developers\.google\.com/[^\s"\\]+').firstMatch(body)?.group(0);
      return Ga4Error(
        Ga4ErrorKind.apiDisabled,
        'The Google Analytics Data API is switched off for your Google Cloud project.',
        detail: link,
      );
    }
    if (status == 403) {
      return const Ga4Error(
        Ga4ErrorKind.noAccess,
        'This Google account cannot read the GA4 property. Check the property ID and that you have Viewer access.',
      );
    }
    if (status == 400 && (lower.contains('not a valid dimension') || lower.contains('not a valid'))) {
      final field = RegExp(r'customEvent:[a-z_]+').firstMatch(body)?.group(0);
      return Ga4Error(
        Ga4ErrorKind.fieldMissing,
        'GA4 has not made ${field ?? 'a custom field'} available yet. New fields take up to a day after they are registered.',
        detail: field,
      );
    }
    final short = body.length > 160 ? body.substring(0, 160) : body;
    return Ga4Error(Ga4ErrorKind.other, 'Google Analytics returned $status: $short');
  }

  /// Works out what went wrong when the request never produced a normal
  /// response. Google's auth client refuses a call itself when the saved
  /// sign-in lacks a permission ("Access was denied ... insufficient_scope").
  factory Ga4Error.fromException(Object e) {
    final text = '$e';
    final lower = text.toLowerCase();
    if (lower.contains('insufficient_scope') ||
        lower.contains('insufficient authentication scopes') ||
        lower.contains('invalid_token') ||
        lower.contains('invalid_grant') ||
        lower.contains('access was denied')) {
      return const Ga4Error(
        Ga4ErrorKind.needsScope,
        'Google needs to ask for Analytics access once more.',
      );
    }
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('timeoutexception') ||
        lower.contains('clientexception')) {
      return const Ga4Error(Ga4ErrorKind.other, 'No internet connection. Check your network and try again.');
    }
    final short = text.length > 160 ? text.substring(0, 160) : text;
    return Ga4Error(Ga4ErrorKind.other, short);
  }

  @override
  String toString() => message;
}

// ───────────────────────────── Funnel maths ─────────────────────────────

/// Percentage of [part] in [whole], or null when there is nothing to divide by.
double? rate(num part, num whole) => whole <= 0 ? null : part / whole * 100;

/// Change in percent between two periods; null when there is no earlier value.
double? change(num now, num before) => before <= 0 ? null : (now - before) / before * 100;

String rateText(double? r) => r == null ? '–' : '${r >= 10 ? r.toStringAsFixed(0) : r.toStringAsFixed(1)}%';

/// Users and event count for one event, in both periods.
class EventTotals {
  const EventTotals({this.users = 0, this.events = 0, this.prevUsers = 0, this.prevEvents = 0});
  final int users, events, prevUsers, prevEvents;

  EventTotals operator +(EventTotals o) => EventTotals(
        users: users + o.users,
        events: events + o.events,
        prevUsers: prevUsers + o.prevUsers,
        prevEvents: prevEvents + o.prevEvents,
      );
}

/// Adds up `totalUsers` and `eventCount` per key for the two periods.
Map<String, EventTotals> totalsBy(Ga4Table t, String Function(Ga4Row) key) {
  final out = <String, EventTotals>{};
  for (final r in t.rows) {
    final range = r.dims['dateRange'];
    if (range != currentRange && range != previousRange) continue;
    final k = key(r);
    if (k.isEmpty) continue;
    final users = r.metric('totalUsers').round(), events = r.metric('eventCount').round();
    final cur = out[k] ?? const EventTotals();
    out[k] = range == currentRange
        ? EventTotals(users: cur.users + users, events: cur.events + events, prevUsers: cur.prevUsers, prevEvents: cur.prevEvents)
        : EventTotals(users: cur.users, events: cur.events, prevUsers: cur.prevUsers + users, prevEvents: cur.prevEvents + events);
  }
  return out;
}

/// One step of the paywall funnel.
class FunnelStep {
  const FunnelStep(this.label, this.event, this.totals);
  final String label, event;
  final EventTotals totals;
  int get users => totals.users;
  int get prevUsers => totals.prevUsers;
}

/// The paywall funnel: who saw it, who tapped buy, who reached Google's
/// payment sheet, who paid.
class FunnelSummary {
  FunnelSummary(Ga4Table t) : _by = totalsBy(t, (r) => r.dim('eventName'));
  final Map<String, EventTotals> _by;

  EventTotals of(String event) => _by[event] ?? const EventTotals();

  late final List<FunnelStep> steps = [
    FunnelStep('Saw the paywall', Ev.paywallView, of(Ev.paywallView)),
    FunnelStep('Tapped buy', Ev.ctaTap, of(Ev.ctaTap)),
    FunnelStep('Reached Google Play', Ev.launch, of(Ev.launch)),
    FunnelStep('Paid', Ev.success, of(Ev.success)),
  ];

  /// Share of paywall viewers who paid.
  double? get overall => rate(steps.last.users, steps.first.users);
  double? get prevOverall => rate(steps.last.prevUsers, steps.first.prevUsers);

  /// Conversion of step [i] from the one before it.
  double? stepRate(int i) => i == 0 ? null : rate(steps[i].users, steps[i - 1].users);
  double? prevStepRate(int i) => i == 0 ? null : rate(steps[i].prevUsers, steps[i - 1].prevUsers);

  /// Users who closed the paywall without buying.
  EventTotals get dismissed => of(Ev.dismiss);

  /// Users who switched plans at least once.
  EventTotals get switchedPlan => of(Ev.planSelect);

  /// True when none of the funnel events has been seen yet.
  bool get noData => steps.every((s) => s.totals.events == 0 && s.totals.prevEvents == 0);
}

/// Where paywall visits come from, and how many of them tapped buy.
class EntryStat {
  const EntryStat(this.entry, this.views, this.taps);
  final String entry;
  final int views, taps;
  double? get tapRate => rate(taps, views);
}

List<EntryStat> entryStats(Ga4Table t) {
  final views = totalsBy(t, (r) => r.dim('eventName') == Ev.paywallView ? r.dim(Dim.entryPoint) : '');
  final taps = totalsBy(t, (r) => r.dim('eventName') == Ev.ctaTap ? r.dim(Dim.entryPoint) : '');
  final keys = {...views.keys, ...taps.keys};
  final out = [
    for (final k in keys) EntryStat(k, views[k]?.users ?? 0, taps[k]?.users ?? 0),
  ]..sort((a, b) => b.views.compareTo(a.views));
  return out;
}

/// What people choose: how many picked a plan, tried to buy it and paid.
class ProductStat {
  const ProductStat(this.id, this.selected, this.tried, this.bought);
  final String id;
  final int selected, tried, bought;
  String get label => productLabel(id);
  double? get buyRate => rate(bought, tried);
}

List<ProductStat> productStats(Ga4Table t) {
  String keyFor(Ga4Row r, String event, String dim) => r.dim('eventName') == event ? normalizeProduct(r.dim(dim)) : '';
  final selected = totalsBy(t, (r) => keyFor(r, Ev.planSelect, Dim.plan));
  final tried = totalsBy(t, (r) => keyFor(r, Ev.ctaTap, Dim.plan));
  final bought = totalsBy(t, (r) => keyFor(r, Ev.success, Dim.productId));
  final keys = {...selected.keys, ...tried.keys, ...bought.keys};
  return [
    for (final k in keys) ProductStat(k, selected[k]?.users ?? 0, tried[k]?.users ?? 0, bought[k]?.users ?? 0),
  ]..sort((a, b) => (b.bought * 1000 + b.tried).compareTo(a.bought * 1000 + a.tried));
}

/// Play subscription plans are written `wallrio_pro:base-plan`; all of them are
/// shown as one "Subscription" line.
String normalizeProduct(String id) => id.startsWith('wallrio_pro') ? 'wallrio_pro' : id;

String productLabel(String id) {
  switch (id) {
    case 'com.wallrio.monthly_28':
      return '28-day Pro';
    case 'com.wallrio.quaterly_84':
      return '4-month Pro';
    case 'com.wallrio.yearly_365':
      return '1-year Pro';
    case 'com.wallrio.yearly_365_dropoff':
      return '1-year Pro (offer)';
    case 'com.wallrio.quaterly_84_nudge':
      return '4-month Pro (offer)';
    case 'com.wallrio.lifetime_pro':
    case 'com.wallrio.ios.lifetime_pro':
      return 'Lifetime';
    case 'wallrio_pro':
      return 'Subscription';
  }
  if (id.startsWith('com.wallrio.collection.')) {
    final name = id.split('.').last;
    return 'Collection: ${name.isEmpty ? id : name[0].toUpperCase() + name.substring(1)}';
  }
  return id.isEmpty ? 'Unknown' : id;
}

/// How the Google Play sheet ended, and what went wrong.
class PurchaseHealth {
  const PurchaseHealth({
    required this.launches,
    required this.canceled,
    required this.failed,
    required this.errors,
    required this.entitlementChecks,
    required this.lostAccess,
    this.lostPeople = 0,
  });

  /// People who reached the payment sheet.
  final int launches;

  /// Closed the Google Play sheet without paying.
  final int canceled;

  /// Errors and launches that never opened the sheet.
  final int failed;

  /// Error code to number of people.
  final Map<String, int> errors;

  /// Times the app re-checked Play on launch, and how many of those found a
  /// user whose Pro access had gone.
  final int entitlementChecks, lostAccess;

  /// Different people behind [lostAccess] (the same person can be counted
  /// on several launches).
  final int lostPeople;

  double? get cancelRate => rate(canceled, launches);
  double? get lostRate => rate(lostAccess, entitlementChecks);
}

PurchaseHealth purchaseHealth(Ga4Table results, Ga4Table launches, Ga4Table entitlement) {
  var canceled = 0, failed = 0;
  final errors = <String, int>{};
  for (final r in results.range(currentRange)) {
    final status = r.dim(Dim.status);
    final users = r.metric('totalUsers').round();
    if (status == 'canceled') canceled += users;
    if (status == 'error' || status == 'launch_failed') {
      failed += users;
      final code = r.dim(Dim.errorCode);
      final k = code.isEmpty ? status : code;
      errors[k] = (errors[k] ?? 0) + users;
    }
  }
  final launched = totalsBy(launches, (r) => r.dim('eventName'))[Ev.launch]?.users ?? 0;
  var checks = 0, lost = 0, lostUsers = 0;
  for (final r in entitlement.range(currentRange)) {
    final n = r.metric('eventCount').round();
    checks += n;
    if (r.dim(Dim.lostAccess) == 'true') {
      lost += n;
      lostUsers += r.metric('totalUsers').round();
    }
  }
  return PurchaseHealth(
    launches: launched,
    canceled: canceled,
    failed: failed,
    errors: errors,
    entitlementChecks: checks,
    lostAccess: lost,
    lostPeople: lostUsers,
  );
}

// ───────────────────────────── Offers ─────────────────────────────

/// The three limited offers, in the order they are shown to a user.
const offerKinds = ['exit', 'comeback', 'nudge'];

String offerTitle(String kind) => switch (kind) {
      'exit' => 'Exit offer',
      'comeback' => 'Welcome-back offer',
      'nudge' => 'Second-chance offer',
      _ => kind,
    };

String offerHint(String kind) => switch (kind) {
      'exit' => 'Shown when a free user closes the paywall · 40% off 1-year, 2 hours',
      'comeback' => 'Shown after a pass ends · 40% off 1-year, 48 hours',
      'nudge' => 'Shown days after the exit offer went unclaimed · 33% off 4-month, 24 hours',
      _ => '',
    };

/// How one offer performed: people who saw it, tapped it and paid for it.
class OfferStat {
  const OfferStat(this.kind, this.shown, this.claimed, this.dismissed, this.bought, {this.prevShown = 0, this.prevBought = 0});
  final String kind;
  final int shown, claimed, dismissed, bought;
  final int prevShown, prevBought;

  double? get claimRate => rate(claimed, shown);
  double? get buyRate => rate(bought, shown);
  double? get prevBuyRate => rate(prevBought, prevShown);
}

List<OfferStat> offerStats(Ga4Table t) {
  EventTotals pick(String event, String kind) =>
      totalsBy(t, (r) => r.dim('eventName') == event ? r.dim(Dim.offerKind) : '')[kind] ?? const EventTotals();
  return [
    for (final k in offerKinds)
      OfferStat(
        k,
        pick(Ev.offerShown, k).users,
        pick(Ev.offerClaim, k).users,
        pick(Ev.offerDismiss, k).users,
        pick(Ev.success, k).users,
        prevShown: pick(Ev.offerShown, k).prevUsers,
        prevBought: pick(Ev.success, k).prevUsers,
      ),
  ];
}

/// Where offers were shown (sheet, home banner, paywall) and how many were tapped.
class SurfaceStat {
  const SurfaceStat(this.surface, this.shown, this.claimed);
  final String surface;
  final int shown, claimed;
  double? get claimRate => rate(claimed, shown);
}

String surfaceLabel(String s) => switch (s) {
      'sheet' => 'Pop-up sheet',
      'home_banner' => 'Home banner',
      'paywall' => 'Paywall card',
      _ => s,
    };

List<SurfaceStat> surfaceStats(Ga4Table t) {
  final shown = totalsBy(t, (r) => r.dim('eventName') == Ev.offerShown ? r.dim(Dim.surface) : '');
  final claimed = totalsBy(t, (r) => r.dim('eventName') == Ev.offerClaim ? r.dim(Dim.surface) : '');
  return [
    for (final k in {...shown.keys, ...claimed.keys}) SurfaceStat(k, shown[k]?.users ?? 0, claimed[k]?.users ?? 0),
  ]..sort((a, b) => b.shown.compareTo(a.shown));
}

/// Renewal reminders and pass endings.
class ReminderSummary {
  ReminderSummary(Ga4Table t) : _by = totalsBy(t, (r) => r.dim('eventName'));
  final Map<String, EventTotals> _by;
  EventTotals get strip => _by[Ev.reminder] ?? const EventTotals();
  EventTotals get notifications => _by[Ev.notificationScheduled] ?? const EventTotals();
  EventTotals get ended => _by[Ev.passExpired] ?? const EventTotals();
  bool get noData => [strip, notifications, ended].every((e) => e.events == 0 && e.prevEvents == 0);
}

// ───────────────────────────── Revenue ─────────────────────────────

class RevenueSummary {
  const RevenueSummary({
    required this.revenue,
    required this.prevRevenue,
    required this.purchases,
    required this.prevPurchases,
    required this.buyers,
    required this.prevBuyers,
    this.currency,
  });
  final double revenue, prevRevenue;
  final int purchases, prevPurchases, buyers, prevBuyers;
  final String? currency;

  double? get average => purchases == 0 ? null : revenue / purchases;
  bool get noData => revenue == 0 && prevRevenue == 0 && purchases == 0;
}

RevenueSummary revenueSummary(Ga4Table t) {
  double sum(String range, String metric) => t.range(range).fold(0.0, (a, r) => a + r.metric(metric));
  return RevenueSummary(
    revenue: sum(currentRange, 'purchaseRevenue'),
    prevRevenue: sum(previousRange, 'purchaseRevenue'),
    purchases: sum(currentRange, 'ecommercePurchases').round(),
    prevPurchases: sum(previousRange, 'ecommercePurchases').round(),
    buyers: sum(currentRange, 'totalPurchasers').round(),
    prevBuyers: sum(previousRange, 'totalPurchasers').round(),
    currency: t.currency,
  );
}

/// Revenue for one day (yyyymmdd), current period only, in date order.
List<(int, double)> dailyRevenue(Ga4Table t) {
  final byDay = <int, double>{};
  for (final r in t.range(currentRange)) {
    final d = int.tryParse(r.dims['date'] ?? '');
    if (d == null) continue;
    byDay[d] = (byDay[d] ?? 0) + r.metric('purchaseRevenue');
  }
  return [for (final k in (byDay.keys.toList()..sort())) (k, byDay[k]!)];
}

/// Revenue and purchases per product.
class ItemRevenue {
  const ItemRevenue(this.id, this.revenue, this.purchases);
  final String id;
  final double revenue;
  final int purchases;
  String get label => productLabel(normalizeProduct(id));
}

List<ItemRevenue> itemRevenue(Ga4Table t) {
  final rev = <String, double>{}, cnt = <String, int>{};
  for (final r in t.range(currentRange)) {
    final id = normalizeProduct(r.dim('itemId'));
    if (id.isEmpty) continue;
    rev[id] = (rev[id] ?? 0) + r.metric('itemRevenue');
    cnt[id] = (cnt[id] ?? 0) + r.metric('itemsPurchased').round();
  }
  return [for (final k in rev.keys) ItemRevenue(k, rev[k]!, cnt[k] ?? 0)]..sort((a, b) => b.revenue.compareTo(a.revenue));
}
