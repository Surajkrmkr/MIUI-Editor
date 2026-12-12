import 'dart:convert';

/// Everything the home screen shows from the other modules, in one place.
///
/// Fields are filled in one by one as each module answers, and the whole thing
/// is saved so the next launch can show the last numbers at once.
class HomeGlance {
  HomeGlance({
    this.admobToday,
    this.admobYesterday,
    this.admobCurrency = 'USD',
    List<double>? admobWeek,
    this.playToday,
    this.playYesterday,
    List<double>? playWeek,
    this.threads,
    this.telegram,
  })  : admobWeek = admobWeek ?? [],
        playWeek = playWeek ?? [];

  double? admobToday, admobYesterday, playToday, playYesterday;
  String admobCurrency;

  /// Daily earnings for the last 7 days, oldest first.
  List<double> admobWeek, playWeek;
  int? threads, telegram;

  /// AdMob reports in the account's currency; Play is always converted to USD.
  /// Only USD amounts are added together.
  bool get admobUsd => admobCurrency == 'USD';

  bool get hasMoney => admobToday != null || playToday != null;

  double get today => (admobUsd ? admobToday ?? 0 : 0) + (playToday ?? 0);
  double get yesterday => (admobUsd ? admobYesterday ?? 0 : 0) + (playYesterday ?? 0);

  /// Both sources added day by day, for the hero trend line.
  List<double> get week => combineSeries(admobUsd ? admobWeek : const [], playWeek);

  Map<String, dynamic> toJson() => {
        'v': 2,
        'admob': admobToday == null
            ? null
            : {'t': admobToday, 'y': admobYesterday ?? 0, 'c': admobCurrency, 'w': admobWeek},
        'play': playToday == null ? null : {'t': playToday, 'y': playYesterday ?? 0, 'w': playWeek},
        'threads': threads,
        'telegram': telegram,
      };

  /// Reads what [toJson] wrote, and also the older home screen's save, which
  /// had the same shape without the weekly lists.
  factory HomeGlance.fromJson(Map<String, dynamic> j) {
    double? d(Object? v) => v is num ? v.toDouble() : null;
    List<double> list(Object? v) => v is List ? [for (final x in v) if (x is num) x.toDouble()] : <double>[];
    final a = j['admob'] as Map<String, dynamic>?;
    final p = j['play'] as Map<String, dynamic>?;
    return HomeGlance(
      admobToday: d(a?['t']),
      admobYesterday: d(a?['y']),
      admobCurrency: (a?['c'] as String?) ?? 'USD',
      admobWeek: list(a?['w']),
      playToday: d(p?['t']),
      playYesterday: d(p?['y']),
      playWeek: list(p?['w']),
      threads: (j['threads'] as num?)?.toInt(),
      telegram: (j['telegram'] as num?)?.toInt(),
    );
  }

  static HomeGlance? tryParse(String? raw) {
    if (raw == null) return null;
    try {
      return HomeGlance.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// Adds two daily series day by day, lined up on their last day. A missing
/// series counts as zero, so one source alone still draws a line.
List<double> combineSeries(List<double> a, List<double> b) {
  if (a.isEmpty) return List.of(b);
  if (b.isEmpty) return List.of(a);
  final n = a.length > b.length ? a.length : b.length;
  return [
    for (var i = 0; i < n; i++)
      (i - (n - a.length) >= 0 ? a[i - (n - a.length)] : 0) + (i - (n - b.length) >= 0 ? b[i - (n - b.length)] : 0),
  ];
}

double sumOf(Iterable<double> values) => values.fold(0.0, (a, b) => a + b);

/// "Good morning" until noon, "Good afternoon" until 5 pm, then "Good evening".
String greeting(DateTime now) {
  if (now.hour < 5) return 'Good evening';
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}
