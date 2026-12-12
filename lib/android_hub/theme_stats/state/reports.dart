import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/dates.dart';
import '../data/api/models.dart';
import '../data/api/xiaomi_api.dart';
import '../data/stats_db.dart';
import 'providers.dart';

// Read-only analytics over what sync already stores: uploads / approvals /
// rejections and paid ($0.50–$2.00) downloads, bucketed by day, week, month
// or quarter with change vs the previous bucket and per-day averages.

enum Grain {
  day('Day'),
  week('Week'),
  month('Month'),
  quarter('Quarter');

  const Grain(this.label);
  final String label;
}

class SelectedGrain extends Notifier<Grain> {
  @override
  Grain build() => Grain.month;
  void select(Grain g) => state = g;
}

final grainProvider = NotifierProvider<SelectedGrain, Grain>(SelectedGrain.new);

/// A calendar span `[start, end]` (yyyymmdd, inclusive).
class Bucket {
  const Bucket(this.grain, this.start, this.end);
  final Grain grain;
  final int start, end;

  int get days => Ymd.toDate(end).difference(Ymd.toDate(start)).inDays + 1;

  static int startOf(Grain g, int ymd) {
    final d = Ymd.toDate(ymd);
    return switch (g) {
      Grain.day => ymd,
      Grain.week => Ymd.fromDate(d.subtract(Duration(days: d.weekday - 1))),
      Grain.month => d.year * 10000 + d.month * 100 + 1,
      Grain.quarter => d.year * 10000 + ((d.month - 1) ~/ 3 * 3 + 1) * 100 + 1,
    };
  }

  static int endOf(Grain g, int start) {
    final d = Ymd.toDate(start);
    return switch (g) {
      Grain.day => start,
      Grain.week => Ymd.addDays(start, 6),
      Grain.month => Ymd.fromDate(DateTime.utc(d.year, d.month + 1, 0)),
      Grain.quarter => Ymd.fromDate(DateTime.utc(d.year, d.month + 3, 0)),
    };
  }

  static Bucket of(Grain g, int ymd) {
    final s = startOf(g, ymd);
    return Bucket(g, s, endOf(g, s));
  }

  Bucket get previous => Bucket.of(grain, Ymd.addDays(start, -1));

  /// Less than a quarter of the full period has passed, too early to compare.
  bool get isEarly => grain != Grain.day && days < Bucket.of(grain, start).days * .25;
  Bucket get next => Bucket.of(grain, Ymd.addDays(end, 1));

  /// This bucket clipped to `[from, to]`, or null when they don't overlap.
  Bucket? clip(int from, int to) {
    final s = math.max(start, from), e = math.min(end, to);
    return s > e ? null : Bucket(grain, s, e);
  }

  String get label {
    final d = Ymd.toDate(start);
    return switch (grain) {
      Grain.day => DateFormat('d MMM').format(d),
      Grain.week => DateFormat('d MMM').format(d),
      Grain.month => DateFormat('MMM').format(d),
      Grain.quarter => 'Q${(d.month - 1) ~/ 3 + 1}',
    };
  }

  String get longLabel {
    final d = Ymd.toDate(start);
    return switch (grain) {
      Grain.day => DateFormat('EEE, d MMM yyyy').format(d),
      Grain.week => '${DateFormat('d MMM').format(d)} – ${DateFormat('d MMM yyyy').format(Ymd.toDate(end))}',
      Grain.month => DateFormat('MMMM yyyy').format(d),
      Grain.quarter => 'Q${(d.month - 1) ~/ 3 + 1} ${d.year}',
    };
  }

  /// "this month", "last week"… relative to [today].
  String relativeName(int today) {
    final cur = Bucket.of(grain, today);
    final unit = grain.name;
    if (cur.start == start) return grain == Grain.day ? 'Today' : 'This $unit';
    if (cur.previous.start == start) return grain == Grain.day ? 'Yesterday' : 'Last $unit';
    return longLabel;
  }
}

/// Buckets covering `[from, to]`, oldest first, each clipped to the range.
List<Bucket> bucketsBetween(Grain g, int from, int to) {
  final out = <Bucket>[];
  for (var b = Bucket.of(g, from); b.start <= to; b = b.next) {
    final c = b.clip(from, to);
    if (c != null) out.add(c);
  }
  return out;
}

double? changeOf(num cur, num prev) => prev == 0 ? null : (cur - prev) / prev * 100;

int get todayYmd => Ymd.fromDate(DateTime.now());

// ───────────────────────────── Submissions ─────────────────────────────

extension AuditStatus on AuditItem {
  bool get isPending => !isRejected && !isPassed;

  String get friendlyStatus => switch (statusName.isNotEmpty ? statusName : status) {
        'CONTENT_REVIEW' || 'WAIT_AUDIT' => 'In review',
        'SCREENSHOT' || 'WAIT_SNAPSHOT' || 'SNAPSHOT' || 'SNAPSHOT_PROCESS' => 'Screenshot test',
        'WAIT_ONLINE' || 'GOING_ONLINE' => 'Going live',
        'PRICE_REVIEWING' => 'Price review',
        'PRICE_REJECTED' => 'Price rejected',
        'REJECTED' || 'AUDIT_FAILED' || 'REFUSED' => 'Rejected',
        'ONLINE' || 'PASSED' || 'AUDIT_SUCCESS' => 'Approved',
        final s => s.isEmpty ? 'Pending' : s[0] + s.substring(1).toLowerCase().replaceAll('_', ' '),
      };
}

/// Every submission (all pages) for the accounts in scope.
final submissionsProvider = FutureProvider<List<AuditItem>>((ref) async {
  ref.watch(dataVersionProvider);
  final sessions = ref.watch(sessionsProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  final out = <AuditItem>[];
  for (final id in ids) {
    final api = XiaomiApi(sessions.jar(id));
    for (var page = 0; page < 10; page++) {
      final items = await api.audits(page: page, size: 50);
      out.addAll(items);
      if (items.length < 50) break;
    }
  }
  out.sort((a, b) => (b.createTime ?? 0).compareTo(a.createTime ?? 0));
  return out;
});

class UploadStats {
  UploadStats(this.bucket);
  final Bucket bucket;
  int uploaded = 0, approved = 0, rejected = 0;
  int v15Up = 0, v17Up = 0, v15Ok = 0, v17Ok = 0;
  double? uploadChange, approvedChange;

  double? get approvalRate => approved + rejected == 0 ? null : approved / (approved + rejected) * 100;
  double get uploadsPerDay => uploaded / bucket.days;
  double get approvalsPerDay => approved / bucket.days;
  bool get isEmpty => uploaded + approved + rejected == 0;
}

enum _Kind { upload, approve, reject }

class _Event {
  const _Event(this.date, this.kind, this.version);
  final int date;
  final _Kind kind;
  final String version;
}

class UploadsReport {
  UploadsReport._(this._events, this.pending, this.first, this.last, this.approvedAllTime, this.rejectedAllTime);

  final List<_Event> _events;
  final List<AuditItem> pending;
  final int first, last;
  final int approvedAllTime, rejectedAllTime;

  bool get isEmpty => _events.isEmpty;

  /// Buckets of [g] between [from] and [to] (default: whole history), newest first,
  /// with change vs the bucket before (per-day averages, so partial buckets compare fairly).
  List<UploadStats> buckets(Grain g, {int? from, int? to}) {
    final lo = from ?? first, hi = to ?? last;
    final list = [for (final b in bucketsBetween(g, Bucket.of(g, lo).previous.start, hi)) UploadStats(b)];
    for (final e in _events) {
      if (e.date < list.first.bucket.start || e.date > hi) continue;
      final s = list.lastWhere((x) => x.bucket.start <= e.date);
      switch (e.kind) {
        case _Kind.upload:
          s.uploaded++;
          if (e.version == 'V15') s.v15Up++;
          if (e.version == 'V17') s.v17Up++;
        case _Kind.approve:
          s.approved++;
          if (e.version == 'V15') s.v15Ok++;
          if (e.version == 'V17') s.v17Ok++;
        case _Kind.reject:
          s.rejected++;
      }
    }
    for (var i = 1; i < list.length; i++) {
      if (list[i].bucket.isEarly) continue;
      list[i].uploadChange = changeOf(list[i].uploadsPerDay, list[i - 1].uploadsPerDay);
      list[i].approvedChange = changeOf(list[i].approvalsPerDay, list[i - 1].approvalsPerDay);
    }
    return list.skip(1).toList().reversed.toList();
  }

  static UploadsReport build(List<AuditItem> audits, List<ThemeStat> catalog) {
    final events = <_Event>[];
    for (final a in audits) {
      final up = Ymd.parse(a.createTime);
      if (up != null) events.add(_Event(up, _Kind.upload, a.version));
      if (a.isRejected) {
        final rj = Ymd.parse(a.updateTime) ?? up;
        if (rj != null) events.add(_Event(rj, _Kind.reject, a.version));
      }
    }
    var approved = 0;
    for (final t in catalog) {
      final d = Ymd.parse(t.createdAt);
      if (d == null) continue;
      approved++;
      // Live themes no longer carry their upload date; count the go-live day.
      events.add(_Event(d, _Kind.upload, t.version));
      events.add(_Event(d, _Kind.approve, t.version));
    }
    events.sort((a, b) => a.date.compareTo(b.date));
    final today = todayYmd;
    return UploadsReport._(
      events,
      [for (final a in audits) if (a.isPending) a],
      events.isEmpty ? today : events.first.date,
      events.isEmpty ? today : math.max(today, events.last.date),
      approved,
      audits.where((a) => a.isRejected).length,
    );
  }
}

final uploadsReportProvider = FutureProvider<UploadsReport>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  final audits = await ref.watch(submissionsProvider.future);
  return UploadsReport.build(audits, await db.themeCatalog(ids));
});

// ───────────────────────────── Paid downloads ─────────────────────────────

const paidTiers = [50, 100, 150, 200];

int tierIndex(int cents) => (((cents + 49) ~/ 50) - 1).clamp(0, 3);

class PaidStats {
  PaidStats(this.bucket);
  final Bucket bucket;
  final tiers = List<int>.filled(4, 0);
  int paid = 0, all = 0, coveredDays = 0;
  double gross = 0;
  double? change;

  double get perDay => coveredDays == 0 ? 0 : paid / coveredDays;
  double? get share => all == 0 ? null : paid / all * 100;
}

class PaidReport {
  PaidReport._(this._days, this.first, this.last, this.liveByTier);

  /// date → (tier downloads, all downloads)
  final Map<int, (List<int>, int)> _days;
  final int first, last;
  final List<int> liveByTier;

  bool get isEmpty => _days.isEmpty;
  int get liveTotal => liveByTier.fold(0, (a, b) => a + b);

  List<PaidStats> buckets(Grain g, {int? from, int? to}) {
    final lo = from ?? first, hi = to ?? last;
    final list = [for (final b in bucketsBetween(g, math.max(first, Bucket.of(g, lo).previous.start), hi)) PaidStats(b)];
    if (list.isEmpty) return [];
    for (final s in list) {
      for (var d = s.bucket.start; d <= s.bucket.end; d = Ymd.addDays(d, 1)) {
        final day = _days[d];
        if (day == null) continue;
        s.coveredDays++;
        s.all += day.$2;
        for (var i = 0; i < 4; i++) {
          s.tiers[i] += day.$1[i];
          s.paid += day.$1[i];
          s.gross += day.$1[i] * paidTiers[i] / 100;
        }
      }
    }
    for (var i = 1; i < list.length; i++) {
      if (list[i].coveredDays < Bucket.of(g, list[i].bucket.start).days * .25) continue;
      list[i].change = changeOf(list[i].perDay, list[i - 1].perDay);
    }
    final keep = list.where((s) => s.bucket.end >= lo).toList();
    return keep.reversed.toList();
  }

  List<(int, int)> dailySeries(int from, int to) => [
        for (var d = math.max(from, first); d <= math.min(to, last); d = Ymd.addDays(d, 1))
          (d, _days[d]?.$1.fold<int>(0, (a, b) => a + b) ?? 0),
      ];
}

final paidReportProvider = FutureProvider<PaidReport>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  final first = await db.firstDate(ids), last = await db.latestDate(ids);
  final catalog = await db.themeCatalog(ids);
  final live = List<int>.filled(4, 0);
  for (final t in catalog) {
    if (t.priceInCent >= 50 && t.priceInCent <= 200) live[tierIndex(t.priceInCent)]++;
  }
  if (first == null || last == null) return PaidReport._({}, todayYmd, todayYmd, live);
  final paid = await db.paidDaily(ids, first, last);
  final all = await db.series(ids, first, last);
  final days = <int, (List<int>, int)>{};
  for (var d = first; d <= last; d = Ymd.addDays(d, 1)) {
    final p = paid[d];
    if (p == null && all[d] == null) continue;
    final tiers = List<int>.filled(4, 0);
    p?.forEach((cents, n) => tiers[tierIndex(cents)] += n);
    days[d] = (tiers, all[d] ?? 0);
  }
  final firstPaid = paid.keys.isEmpty ? first : paid.keys.reduce(math.min);
  return PaidReport._(days, math.max(first, firstPaid), last, live);
});

/// Paid themes ranked by downloads within [bucket] (with change vs the bucket before).
final topPaidProvider = FutureProvider.family<List<ThemeStat>, (int, int)>((ref, span) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(dbProvider);
  final profiles = await ref.watch(visibleProfilesProvider.future);
  final ids = scopeIds(profiles, ref.watch(selectedProfileProvider));
  final (from, to) = span;
  final days = Ymd.toDate(to).difference(Ymd.toDate(from)).inDays + 1;
  final stats = await db.themeStats(ids, from, to, Ymd.addDays(from, -days), Ymd.addDays(from, -1));
  return [for (final t in stats) if (t.priceInCent >= 50 && t.priceInCent <= 200 && t.downloads > 0) t];
});
