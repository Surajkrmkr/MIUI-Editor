import 'dart:convert';

import 'package:http/http.dart' as http;

import '../hub_cache.dart';
import '../threads/api.dart' show AuthError;

const _endpoint = 'https://asia-south1-wallrio-promo.cloudfunctions.net/queueTelegramPost';

/// Statuses a person can still do something about.
const telegramNeedsAttention = {'needs_review', 'failed', 'invalid', 'expired'};

class TelegramPost {
  final String id, status, text;
  final int images;
  final DateTime? scheduledAt;
  final String? error, thumbnail, permalink;

  TelegramPost.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        status = j['status'] as String? ?? '',
        text = j['text'] as String? ?? '',
        images = (j['images'] as num?)?.toInt() ?? 0,
        scheduledAt = DateTime.tryParse(j['scheduledAt'] as String? ?? '')?.toLocal(),
        error = j['error'] as String?,
        thumbnail = j['thumbnail'] as String?,
        permalink = j['permalink'] as String?;

  /// The caption's first line, which is its headline.
  String get headline => text.split('\n').map((l) => l.trim()).firstWhere((l) => l.isNotEmpty, orElse: () => id);
  bool get canReschedule => status == 'scheduled' || status == 'failed';
  bool get canCancel => status == 'scheduled' || status == 'failed' || status == 'needs_review';
}

class TelegramQueue {
  final String channel;
  final int? subscribers;
  final DateTime generatedAt;
  final List<TelegramPost> posts;

  TelegramQueue.fromJson(Map<String, dynamic> j)
      : channel = j['channel'] as String? ?? '',
        subscribers = (j['subscribers'] as num?)?.toInt(),
        generatedAt = DateTime.tryParse(j['generatedAt'] as String? ?? '')?.toLocal() ?? DateTime.now(),
        posts = [for (final p in (j['posts'] as List? ?? const [])) TelegramPost.fromJson(p as Map<String, dynamic>)];

  /// Soonest first.
  List<TelegramPost> get upcoming => posts.where((p) => p.status == 'scheduled').toList()
    ..sort((a, b) => (a.scheduledAt ?? DateTime(0)).compareTo(b.scheduledAt ?? DateTime(0)));

  List<TelegramPost> get attention => posts.where((p) => telegramNeedsAttention.contains(p.status)).toList();

  /// Newest first.
  List<TelegramPost> get published => posts.where((p) => p.status == 'published').toList()
    ..sort((a, b) => (b.scheduledAt ?? DateTime(0)).compareTo(a.scheduledAt ?? DateTime(0)));
}

Future<TelegramQueue> fetchTelegramQueue(String adminKey) async {
  final res = await http.get(Uri.parse(_endpoint), headers: {'x-admin-key': adminKey}).timeout(const Duration(seconds: 45));
  if (res.statusCode == 403) throw AuthError();
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
  HubCache.write('telegram', res.body);
  return TelegramQueue.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
}

/// The last queue fetched, or null if there is none yet.
Future<TelegramQueue?> cachedTelegramQueue() async {
  final raw = await HubCache.read('telegram');
  if (raw == null) return null;
  try {
    return TelegramQueue.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
}

/// Cancels a post, or moves it to [at]. Throws with a readable message on refusal.
Future<void> changeTelegramPost(String adminKey, String id, {DateTime? at}) async {
  final res = await http
      .post(
        Uri.parse(_endpoint),
        headers: {'x-admin-key': adminKey, 'content-type': 'application/json'},
        body: jsonEncode(at == null ? {'id': id, 'action': 'cancel'} : {'id': id, 'action': 'reschedule', 'scheduledAt': at.toUtc().toIso8601String()}),
      )
      .timeout(const Duration(seconds: 30));
  if (res.statusCode == 403) throw AuthError();
  if (res.statusCode != 200) throw Exception(res.body.isEmpty ? 'Server returned ${res.statusCode}' : res.body);
}

const _statsEndpoint = 'https://asia-south1-wallrio-promo.cloudfunctions.net/telegramStats';

double? _num(Object? v) => (v as num?)?.toDouble();

/// What the channel's Monetization page showed the last time it was recorded.
class TelegramRevenue {
  final double? balanceGrams, balanceUsd, lifetimeGrams, lifetimeUsd, sinceCollectionGrams, sinceCollectionUsd, withdrawMinGrams;
  final String? date;
  final int? ageDays;

  TelegramRevenue.fromJson(Map<String, dynamic> j)
      : balanceGrams = _num(j['balanceGrams']),
        balanceUsd = _num(j['balanceUsd']),
        lifetimeGrams = _num(j['lifetimeGrams']),
        lifetimeUsd = _num(j['lifetimeUsd']),
        sinceCollectionGrams = _num(j['sinceCollectionGrams']),
        sinceCollectionUsd = _num(j['sinceCollectionUsd']),
        withdrawMinGrams = _num(j['withdrawMinGrams']),
        date = j['date'] as String?,
        ageDays = (j['ageDays'] as num?)?.toInt();

  /// 0 to 1: how close the balance is to the withdrawal minimum.
  double get withdrawProgress {
    final min = withdrawMinGrams ?? 10, bal = balanceGrams ?? 0;
    return min <= 0 ? 1 : (bal / min).clamp(0.0, 1.0);
  }
}

class TelegramDay {
  final String date;
  final int? subscribers;
  final double? lifetimeGrams;
  TelegramDay.fromJson(Map<String, dynamic> j)
      : date = j['date'] as String,
        subscribers = (j['subscribers'] as num?)?.toInt(),
        lifetimeGrams = _num((j['revenue'] as Map?)?['lifetimeGrams']);
}

class TelegramStats {
  final int? subscribers;
  final int? addedToday, addedWeek, addedMonth;

  /// 'snapshots' when the 30-day figure is our own count, 'reported' when it is Telegram's number.
  final String? monthSource;
  final TelegramRevenue? revenue;
  final List<TelegramDay> days;

  TelegramStats.fromJson(Map<String, dynamic> j)
      : subscribers = ((j['summary'] as Map?)?['subscribers'] as num?)?.toInt(),
        addedToday = (((j['summary'] as Map?)?['added'] as Map?)?['today'] as num?)?.toInt(),
        addedWeek = (((j['summary'] as Map?)?['added'] as Map?)?['week'] as num?)?.toInt(),
        addedMonth = (((j['summary'] as Map?)?['added'] as Map?)?['month'] as num?)?.toInt(),
        monthSource = (j['summary'] as Map?)?['monthSource'] as String?,
        revenue = (j['summary'] as Map?)?['revenue'] == null ? null : TelegramRevenue.fromJson(((j['summary'] as Map)['revenue'] as Map).cast<String, dynamic>()),
        days = [for (final d in (j['days'] as List? ?? const [])) TelegramDay.fromJson((d as Map).cast<String, dynamic>())];

  /// Grams earned per recorded day, newest first. It is the change in lifetime rewards since the
  /// previous recorded day, so `days` > 1 means there was no record for the days in between.
  List<({String date, double grams, int days})> get earned {
    final withRev = days.where((d) => d.lifetimeGrams != null).toList()..sort((a, b) => a.date.compareTo(b.date));
    return [
      for (var i = 1; i < withRev.length; i++)
        (
          date: withRev[i].date,
          grams: withRev[i].lifetimeGrams! - withRev[i - 1].lifetimeGrams!,
          days: DateTime.parse(withRev[i].date).difference(DateTime.parse(withRev[i - 1].date)).inDays,
        ),
    ].reversed.toList();
  }

  /// Newest first, each with the change from the day before it that has a count.
  List<({String date, int subscribers, int? change})> get history {
    final withSubs = days.where((d) => d.subscribers != null).toList()..sort((a, b) => a.date.compareTo(b.date));
    return [
      for (var i = 0; i < withSubs.length; i++)
        (date: withSubs[i].date, subscribers: withSubs[i].subscribers!, change: i == 0 ? null : withSubs[i].subscribers! - withSubs[i - 1].subscribers!),
    ].reversed.toList();
  }
}

Future<TelegramStats> fetchTelegramStats(String adminKey) async {
  final res = await http.get(Uri.parse(_statsEndpoint), headers: {'x-admin-key': adminKey}).timeout(const Duration(seconds: 45));
  if (res.statusCode == 403) throw AuthError();
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
  HubCache.write('telegram_stats', res.body);
  return TelegramStats.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
}

Future<TelegramStats?> cachedTelegramStats() async {
  final raw = await HubCache.read('telegram_stats');
  if (raw == null) return null;
  try {
    return TelegramStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
}
