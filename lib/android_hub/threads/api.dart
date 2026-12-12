import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../hub_cache.dart';

const _endpoint = 'https://asia-south1-wallrio-promo.cloudfunctions.net/dashboard';
const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
const _keyName = 'admin_key';

Future<String?> readAdminKey() => _storage.read(key: _keyName);
Future<void> saveAdminKey(String key) => _storage.write(key: _keyName, value: key.trim());
Future<void> clearAdminKey() => _storage.delete(key: _keyName);

Future<ThemeMode> readThemeMode() async {
  final v = await _storage.read(key: 'theme_mode');
  return ThemeMode.values.firstWhere((m) => m.name == v, orElse: () => ThemeMode.system);
}

Future<void> saveThemeMode(ThemeMode m) => _storage.write(key: 'theme_mode', value: m.name);

class AuthError implements Exception {}

class Metrics {
  final int views, likes, replies, reposts, quotes, shares;
  const Metrics({this.views = 0, this.likes = 0, this.replies = 0, this.reposts = 0, this.quotes = 0, this.shares = 0});

  factory Metrics.fromJson(Map<String, dynamic>? j) {
    int v(String k) => (j?[k] as num?)?.toInt() ?? 0;
    return Metrics(views: v('views'), likes: v('likes'), replies: v('replies'), reposts: v('reposts'), quotes: v('quotes'), shares: v('shares'));
  }

  int get engagement => likes + replies + reposts + quotes + shares;
}

class QueuedPost {
  final String id, app, accountId, status, text;
  final String? format, permalink, error, cancelReason, thumbnail;
  final DateTime? scheduledAt;
  final Metrics? metrics;

  QueuedPost.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        app = j['app'] ?? 'wallrio',
        accountId = j['accountId'] ?? '',
        status = j['status'] ?? '',
        text = j['text'] ?? '',
        format = j['format'],
        permalink = j['permalink'],
        error = j['error'],
        cancelReason = j['cancelReason'],
        thumbnail = j['thumbnail'],
        scheduledAt = DateTime.tryParse(j['scheduledAt'] ?? '')?.toLocal(),
        metrics = j['metrics'] == null ? null : Metrics.fromJson(j['metrics']);
}

class LivePost {
  final String id, app, accountId, text;
  final String? permalink, mediaType;
  final DateTime? publishedAt;
  final Metrics metrics;

  LivePost.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        app = j['app'] ?? 'wallrio',
        accountId = j['accountId'] ?? '',
        text = j['text'] ?? '',
        permalink = j['permalink'],
        mediaType = j['mediaType'],
        // Threads sends "+0000"; Dart wants "+00:00".
        publishedAt = DateTime.tryParse((j['publishedAt'] ?? '').replaceFirst(RegExp(r'\+0000$'), 'Z'))?.toLocal(),
        metrics = Metrics.fromJson(j['metrics']);
}

class LinkClicks {
  final String accountId;
  final List<({String url, int clicks})> links;

  LinkClicks.fromJson(Map<String, dynamic> j)
      : accountId = j['accountId'],
        links = [
          for (final l in (j['links'] as List? ?? []))
            (url: l['url'] as String, clicks: (l['clicks'] as num?)?.toInt() ?? 0)
        ];
}

class Dashboard {
  final DateTime generatedAt;
  final List<QueuedPost> queue;
  final List<LivePost> live;
  final List<LinkClicks> clicks;

  Dashboard.fromJson(Map<String, dynamic> j)
      : generatedAt = DateTime.parse(j['generatedAt']).toLocal(),
        queue = [for (final p in j['queue'] as List) QueuedPost.fromJson(p)],
        live = [for (final p in j['live'] as List) LivePost.fromJson(p)],
        clicks = [for (final c in j['clicks'] as List) LinkClicks.fromJson(c)];
}

const _updateEndpoint = 'https://asia-south1-wallrio-promo.cloudfunctions.net/updatePost';

/// Cancels a queued post, or moves it to [at]. Throws with a readable message on refusal.
Future<void> updatePost(String adminKey, String id, {DateTime? at}) async {
  final res = await http
      .post(
        Uri.parse(_updateEndpoint),
        headers: {'x-admin-key': adminKey, 'content-type': 'application/json'},
        body: jsonEncode(at == null ? {'id': id, 'action': 'cancel'} : {'id': id, 'action': 'reschedule', 'scheduledAt': at.toUtc().toIso8601String()}),
      )
      .timeout(const Duration(seconds: 30));
  if (res.statusCode == 403) throw AuthError();
  if (res.statusCode == 404 && res.body.isEmpty) throw Exception('The update service is not available yet.');
  if (res.statusCode != 200) throw Exception(res.body.isEmpty ? 'Server returned ${res.statusCode}' : res.body);
}

Future<Dashboard> fetchDashboard(String adminKey) async {
  final res = await http
      .get(Uri.parse(_endpoint), headers: {'x-admin-key': adminKey})
      .timeout(const Duration(seconds: 45));
  if (res.statusCode == 403) throw AuthError();
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
  HubCache.write('threads', res.body);
  return Dashboard.fromJson(jsonDecode(res.body));
}

/// The last dashboard fetched, or null if there is none yet.
Future<Dashboard?> cachedDashboard() async {
  final raw = await HubCache.read('threads');
  if (raw == null) return null;
  try {
    return Dashboard.fromJson(jsonDecode(raw));
  } catch (_) {
    return null;
  }
}
