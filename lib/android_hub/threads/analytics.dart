import 'api.dart';

/// Period-over-period numbers for the overview. All maths lives here so the UI only draws.
class Kpis {
  final int posts, views, engagement;
  const Kpis(this.posts, this.views, this.engagement);
  double get rate => views == 0 ? 0 : engagement / views * 100;
  int get avgViews => posts == 0 ? 0 : views ~/ posts;

  static Kpis of(Iterable<LivePost> ps) => Kpis(
        ps.length,
        ps.fold(0, (a, p) => a + p.metrics.views),
        ps.fold(0, (a, p) => a + p.metrics.engagement),
      );
}

/// Percentage change, or null when there is no baseline to compare with.
double? delta(num now, num before) => before == 0 ? null : (now - before) / before * 100;

class Report {
  final int days;
  final List<LivePost> current, previous;
  final Kpis now, before;
  final List<double> dailyNow, dailyBefore;
  final Map<String, int> viewsByApp, viewsByAccount;
  final List<({String label, int posts, int avgViews})> formats;
  final int medianViews;

  Report._(this.days, this.current, this.previous, this.now, this.before, this.dailyNow, this.dailyBefore,
      this.viewsByApp, this.viewsByAccount, this.formats, this.medianViews);

  factory Report.build({required int days, required List<LivePost> live, required List<QueuedPost> queue, DateTime? at}) {
    final end = at ?? DateTime.now();
    final start = end.subtract(Duration(days: days));
    final prevStart = start.subtract(Duration(days: days));
    bool inRange(DateTime? t, DateTime a, DateTime b) => t != null && !t.isBefore(a) && t.isBefore(b);

    final current = live.where((p) => inRange(p.publishedAt, start, end)).toList();
    final previous = live.where((p) => inRange(p.publishedAt, prevStart, start)).toList();

    List<double> daily(List<LivePost> ps, DateTime from) {
      final out = List<double>.filled(days, 0);
      for (final p in ps) {
        final i = p.publishedAt!.difference(from).inDays;
        if (i >= 0 && i < days) out[i] += p.metrics.views;
      }
      return out;
    }

    Map<String, int> sumBy(String Function(LivePost) key) {
      final m = <String, int>{};
      for (final p in current) {
        m[key(p)] = (m[key(p)] ?? 0) + p.metrics.views;
      }
      return m;
    }

    // Format performance comes from our own queue, which knows each post's creative format.
    const names = {
      'phone-pair': 'Phone pair',
      'ios27-hand': 'iOS 27 in hand',
      'scene-raw': 'Hand scene',
      'daily-mock': 'Desktop daily',
      'grid': 'Grid',
    };
    final byFormat = <String, List<int>>{};
    for (final q in queue) {
      if (q.status != 'published' || q.metrics == null || !inRange(q.scheduledAt, start, end)) continue;
      byFormat.putIfAbsent(names[q.format] ?? (q.format ?? 'Other'), () => []).add(q.metrics!.views);
    }
    final formats = [
      for (final e in byFormat.entries)
        (label: e.key, posts: e.value.length, avgViews: e.value.fold(0, (a, v) => a + v) ~/ e.value.length)
    ]..sort((a, b) => b.avgViews.compareTo(a.avgViews));

    final sorted = current.map((p) => p.metrics.views).toList()..sort();
    final median = sorted.isEmpty ? 0 : sorted[sorted.length ~/ 2];

    return Report._(days, current, previous, Kpis.of(current), Kpis.of(previous), daily(current, start),
        daily(previous, prevStart), sumBy((p) => p.app), sumBy((p) => p.accountId), formats, median);
  }

  /// How a post did against this period's median: the quick read a manager wants.
  String tier(LivePost p) {
    if (medianViews == 0) return 'New';
    final r = p.metrics.views / medianViews;
    if (r >= 5) return 'Viral';
    if (r >= 1.5) return 'Above avg';
    if (r >= 0.6) return 'On track';
    return 'Under';
  }
}
