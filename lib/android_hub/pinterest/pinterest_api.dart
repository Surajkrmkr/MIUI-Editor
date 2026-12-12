import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_cache.dart';

/// Register this exact address under "Redirect URIs" in the Pinterest app settings.
const pinterestRedirect = 'http://localhost:8686/pinterest';
const _scopes = 'boards:read,pins:read,user_accounts:read';
const _base = 'https://api.pinterest.com/v5';
const _metricTypes = 'IMPRESSION,SAVE,PIN_CLICK,OUTBOUND_CLICK';

int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class PinterestAuthError implements Exception {
  PinterestAuthError(this.message);
  final String message;
  @override
  String toString() => message;
}

class PinMetrics {
  const PinMetrics({this.impressions = 0, this.saves = 0, this.clicks = 0, this.outbound = 0});
  final int impressions, saves, clicks, outbound;

  factory PinMetrics.fromApi(Map<dynamic, dynamic>? m) => PinMetrics(
        impressions: _i(m?['IMPRESSION']),
        saves: _i(m?['SAVE']),
        clicks: _i(m?['PIN_CLICK']),
        outbound: _i(m?['OUTBOUND_CLICK']),
      );

  factory PinMetrics.fromJson(Map<String, dynamic> j) =>
      PinMetrics(impressions: _i(j['i']), saves: _i(j['s']), clicks: _i(j['c']), outbound: _i(j['o']));
  Map<String, dynamic> toJson() => {'i': impressions, 's': saves, 'c': clicks, 'o': outbound};

  PinMetrics operator +(PinMetrics o) => PinMetrics(
      impressions: impressions + o.impressions, saves: saves + o.saves, clicks: clicks + o.clicks, outbound: outbound + o.outbound);
}

class DayMetrics {
  const DayMetrics(this.date, this.m);
  final DateTime date;
  final PinMetrics m;
}

class PinterestAccount {
  const PinterestAccount({this.username = '', this.followers = 0, this.pins = 0, this.boards = 0, this.monthlyViews = 0});
  final String username;
  final int followers, pins, boards, monthlyViews;
  factory PinterestAccount.fromJson(Map<String, dynamic> j) => PinterestAccount(
        username: (j['username'] as String?) ?? '',
        followers: _i(j['follower_count']),
        pins: _i(j['pin_count']),
        boards: _i(j['board_count']),
        monthlyViews: _i(j['monthly_views']),
      );
  Map<String, dynamic> toJson() =>
      {'username': username, 'follower_count': followers, 'pin_count': pins, 'board_count': boards, 'monthly_views': monthlyViews};
}

class PinItem {
  const PinItem({required this.id, required this.title, required this.created, this.image, this.link, this.boardId});
  final String id, title;
  final DateTime? created;
  final String? image, link, boardId;

  factory PinItem.fromJson(Map<String, dynamic> j) {
    final images = (j['media'] as Map<String, dynamic>?)?['images'] as Map<String, dynamic>?;
    String? img;
    if (images != null && images.isNotEmpty) {
      final pick = images['400x300'] ?? images['600x'] ?? images.values.first;
      img = (pick as Map<String, dynamic>?)?['url'] as String?;
    }
    return PinItem(
      id: '${j['id']}',
      title: ((j['title'] as String?)?.trim().isNotEmpty ?? false) ? j['title'] as String : '(untitled pin)',
      created: DateTime.tryParse('${j['created_at']}'),
      image: img,
      link: j['link'] as String?,
      boardId: j['board_id'] as String?,
    );
  }
}

class BoardItem {
  const BoardItem(this.id, this.name, this.pins);
  final String id, name;
  final int pins;
}

String _ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Pinterest sign-in and read-only data. The app secret and tokens live only in
/// Android Keystore-backed storage on this phone; nothing goes through a server.
class HubPinterest {
  HubPinterest._();
  static final instance = HubPinterest._();

  // encryptedSharedPreferences: the default mode loses data when the app is updated.
  static const _s = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _id = 'pin_app_id', _secret = 'pin_app_secret', _access = 'pin_access', _refresh = 'pin_refresh', _exp = 'pin_expires';

  String? lastError;

  Future<({String id, String secret})> app() async =>
      (id: await _s.read(key: _id) ?? '', secret: await _s.read(key: _secret) ?? '');

  Future<void> saveApp(String id, String secret) async {
    await _s.write(key: _id, value: id.trim());
    await _s.write(key: _secret, value: secret.trim());
  }

  Future<bool> signedIn() async => (await _s.read(key: _refresh)) != null || (await _s.read(key: _access)) != null;

  Future<void> signOut() async {
    for (final k in [_access, _refresh, _exp]) {
      await _s.delete(key: k);
    }
  }

  String _basic(String id, String secret) => 'Basic ${base64Encode(utf8.encode('$id:$secret'))}';

  Future<void> _store(Map<String, dynamic> j) async {
    await _s.write(key: _access, value: j['access_token'] as String);
    if (j['refresh_token'] != null) await _s.write(key: _refresh, value: j['refresh_token'] as String);
    final secs = _i(j['expires_in']);
    await _s.write(key: _exp, value: '${DateTime.now().millisecondsSinceEpoch + (secs - 60) * 1000}');
  }

  /// Browser sign-in through a loopback redirect, like the Google flow in this hub.
  Future<bool> signIn() async {
    lastError = null;
    final a = await app();
    if (a.id.isEmpty || a.secret.isEmpty) {
      lastError = 'Enter the app ID and app secret first.';
      return false;
    }
    HttpServer? server;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8686);
      final state = List.generate(24, (_) => Random.secure().nextInt(36).toRadixString(36)).join();
      final url = Uri.https('www.pinterest.com', '/oauth/', {
        'client_id': a.id,
        'redirect_uri': pinterestRedirect,
        'response_type': 'code',
        'scope': _scopes,
        'state': state,
      });
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        lastError = 'Could not open a browser.';
        return false;
      }
      final req = await server.first.timeout(const Duration(minutes: 5));
      final q = req.uri.queryParameters;
      final ok = q['state'] == state && q['code'] != null;
      req.response
        ..statusCode = 200
        ..headers.contentType = ContentType.html
        ..write('<html><body style="font-family:sans-serif;padding:32px;background:#0A0A0C;color:#F4F4F5">'
            '<h2>${ok ? 'Almost done' : 'Sign-in was not completed'}</h2>'
            '<p>${ok ? 'Go back to the Team Shadow app to finish.' : (q['error'] ?? 'Please try again from the app.')}</p>'
            '</body></html>');
      await req.response.close();
      if (!ok) {
        lastError = 'Pinterest returned: ${q['error'] ?? 'no code'}';
        return false;
      }
      // Phones often block the network for background apps: wait until we are in front.
      final until = DateTime.now().add(const Duration(minutes: 5));
      while (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      Object? err;
      for (var attempt = 0; attempt < 6; attempt++) {
        try {
          final res = await http.post(Uri.parse('$_base/oauth/token'), headers: {
            'Authorization': _basic(a.id, a.secret),
            'Content-Type': 'application/x-www-form-urlencoded',
          }, body: {
            'grant_type': 'authorization_code',
            'code': q['code']!,
            'redirect_uri': pinterestRedirect,
            'continuous_refresh': 'true',
          }).timeout(const Duration(seconds: 20));
          final j = jsonDecode(res.body) as Map<String, dynamic>;
          if (res.statusCode != 200) {
            lastError = 'Pinterest rejected the request: ${j['message'] ?? res.statusCode}';
            return false;
          }
          await _store(j);
          return true;
        } on SocketException catch (e) {
          err = e;
        } on TimeoutException catch (e) {
          err = e;
        } on http.ClientException catch (e) {
          err = e;
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      lastError = 'No network for the final step ($err).';
      return false;
    } on TimeoutException {
      lastError = 'Timed out waiting for the browser.';
      return false;
    } on SocketException {
      lastError = 'Port 8686 is busy. Close other apps and try again.';
      return false;
    } catch (e) {
      lastError = '$e';
      return false;
    } finally {
      await server?.close(force: true);
    }
  }

  Future<String> _token({bool force = false}) async {
    final exp = int.tryParse(await _s.read(key: _exp) ?? '') ?? 0;
    final access = await _s.read(key: _access);
    if (!force && access != null && DateTime.now().millisecondsSinceEpoch < exp) return access;
    final refresh = await _s.read(key: _refresh);
    final a = await app();
    if (refresh == null || a.id.isEmpty || a.secret.isEmpty) {
      if (access != null && !force) return access;
      throw PinterestAuthError('Sign in to Pinterest again.');
    }
    final res = await http.post(Uri.parse('$_base/oauth/token'), headers: {
      'Authorization': _basic(a.id, a.secret),
      'Content-Type': 'application/x-www-form-urlencoded',
    }, body: {
      'grant_type': 'refresh_token',
      'refresh_token': refresh,
    }).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw PinterestAuthError('Pinterest sign-in expired. Sign in again.');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    await _store(j);
    return j['access_token'] as String;
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? q]) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: q);
    for (var attempt = 0; attempt < 2; attempt++) {
      final res = await http.get(uri, headers: {'Authorization': 'Bearer ${await _token(force: attempt == 1)}'}).timeout(const Duration(seconds: 25));
      if (res.statusCode == 401 && attempt == 0) continue;
      final body = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
      if (res.statusCode == 200) return body as Map<String, dynamic>;
      if (res.statusCode == 401) throw PinterestAuthError('Pinterest sign-in expired. Sign in again.');
      final msg = body is Map ? body['message'] : null;
      throw Exception('Pinterest ${res.statusCode}${msg == null ? '' : ': $msg'}');
    }
    throw PinterestAuthError('Pinterest sign-in expired. Sign in again.');
  }

  Future<PinterestAccount> account() async {
    final j = await _get('/user_account');
    await HubCache.write('pinterest_account', jsonEncode(PinterestAccount.fromJson(j).toJson()));
    return PinterestAccount.fromJson(j);
  }

  static Future<PinterestAccount?> cachedAccount() async {
    final s = await HubCache.read('pinterest_account');
    return s == null ? null : PinterestAccount.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }

  /// Daily account totals for the last [days] days (Pinterest allows at most 90 in one request).
  Future<List<DayMetrics>> analytics(int days) async {
    days = days.clamp(1, 90);
    final end = DateTime.now().toUtc(), start = end.subtract(Duration(days: days - 1));
    final j = await _get('/user_account/analytics', {
      'start_date': _ymd(start),
      'end_date': _ymd(end),
      'metric_types': _metricTypes,
      'split_field': 'NO_SPLIT',
    });
    final all = (j['all'] ?? j.values.whereType<Map>().firstOrNull) as Map?;
    final daily = (all?['daily_metrics'] as List?) ?? const [];
    final out = <DayMetrics>[];
    for (final d in daily.whereType<Map>()) {
      final date = DateTime.tryParse('${d['date']}');
      if (date == null) continue;
      out.add(DayMetrics(date, PinMetrics.fromApi(d['metrics'] as Map?)));
    }
    out.sort((a, b) => a.date.compareTo(b.date));
    await HubCache.write('pinterest_analytics_$days', jsonEncode([for (final d in out) {'d': d.date.toIso8601String(), ...d.m.toJson()}]));
    return out;
  }

  static Future<List<DayMetrics>?> cachedAnalytics(int days) async {
    final s = await HubCache.read('pinterest_analytics_$days');
    if (s == null) return null;
    return [
      for (final e in (jsonDecode(s) as List).whereType<Map<String, dynamic>>())
        DayMetrics(DateTime.parse(e['d'] as String), PinMetrics.fromJson(e)),
    ];
  }

  Future<List<PinItem>> pins({int limit = 50}) async {
    final out = <PinItem>[];
    String? bookmark;
    while (out.length < limit) {
      final j = await _get('/pins', {'page_size': '${min(50, limit - out.length)}', 'bookmark': ?bookmark});
      out.addAll((j['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(PinItem.fromJson));
      bookmark = j['bookmark'] as String?;
      if (bookmark == null) break;
    }
    return out;
  }

  /// Totals for one pin over the last [days] days.
  Future<PinMetrics> pinMetrics(String id, int days) async {
    final end = DateTime.now().toUtc(), start = end.subtract(Duration(days: days.clamp(1, 90) - 1));
    final j = await _get('/pins/$id/analytics', {'start_date': _ymd(start), 'end_date': _ymd(end), 'metric_types': _metricTypes});
    final all = (j['all'] ?? j.values.whereType<Map>().firstOrNull) as Map?;
    final sum = all?['summary_metrics'] as Map?;
    if (sum != null) return PinMetrics.fromApi(sum);
    var t = const PinMetrics();
    for (final d in (all?['daily_metrics'] as List? ?? const []).whereType<Map>()) {
      t = t + PinMetrics.fromApi(d['metrics'] as Map?);
    }
    return t;
  }

  Future<List<BoardItem>> boards() async {
    final j = await _get('/boards', {'page_size': '50'});
    return [
      for (final b in (j['items'] as List? ?? const []).whereType<Map<String, dynamic>>())
        BoardItem('${b['id']}', (b['name'] as String?) ?? '', _i(b['pin_count'])),
    ];
  }
}
