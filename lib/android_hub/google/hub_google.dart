import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../wall_rio/infrastructure/services/google_api_service.dart';
import '../../wall_rio/infrastructure/services/secure_storage_service.dart';

/// Scopes the hub needs: AdMob reports, read-only Cloud Storage
/// (Play Console financial reports live in a Cloud Storage bucket) and
/// read-only Google Analytics (the WallRio funnel dashboard).
const hubScopes = [
  'https://www.googleapis.com/auth/admob.report',
  'https://www.googleapis.com/auth/devstorage.read_only',
  'https://www.googleapis.com/auth/analytics.readonly',
];

class HubConfig {
  final String publisherId; // pub-XXXXXXXXXXXXXXXX
  final String playBucket; // pubsite_prod_rev_XXXXXXXX
  const HubConfig({this.publisherId = '', this.playBucket = ''});
}

/// Shared by the AdMob and Play Revenue tabs. OAuth client + tokens are kept in
/// the same store the desktop WallRio module uses, so one sign-in covers both.
class HubGoogle {
  HubGoogle._();
  static final instance = HubGoogle._();

  final _storage = HubSecureStorage();
  late final _api = GoogleApiService(_storage);

  Future<HubConfig> config() async {
    final p = await SharedPreferences.getInstance();
    return HubConfig(
      publisherId: p.getString('hub_admob_publisher') ?? '',
      playBucket: p.getString('hub_play_bucket') ?? '',
    );
  }

  Future<void> saveConfig({
    required String clientId,
    required String clientSecret,
    required String publisherId,
    required String playBucket,
  }) async {
    final old = await _storage.getOAuthConfig();
    await _storage.saveOAuthConfig(
      // People often paste the ID with a URL prefix; Google rejects that.
      clientId: clientId.trim().replaceFirst(RegExp(r'^https?:/*'), '').replaceAll(RegExp(r'/+$'), ''),
      clientSecret: clientSecret.trim(),
      projectId: old['projectId'] ?? '',
    );
    final p = await SharedPreferences.getInstance();
    // Accept a full app id (ca-app-pub-123~456) or "pub-123" and keep the publisher.
    final m = RegExp(r'pub-\d+').firstMatch(publisherId);
    await p.setString('hub_admob_publisher', m?.group(0) ?? publisherId.trim());
    // Accept the bare bucket or the full copied URI (gs://pubsite_prod_123/sales/).
    final b = RegExp(r'pubsite_prod(_rev)?_\d+').firstMatch(playBucket);
    await p.setString('hub_play_bucket', b?.group(0) ?? playBucket.trim().replaceAll(RegExp(r'^gs://|/.*$'), ''));
  }

  Future<Map<String, String?>> oauth() => _storage.getOAuthConfig();
  Future<bool> signedIn() async => await _storage.getCredentials() != null;
  /// Why the last [signIn] failed, for the setup sheet.
  String? lastError;

  /// Browser sign-in with a loopback redirect. Unlike the desktop flow, the
  /// token request waits until this app is back in front: phones often block
  /// network for background apps, and the browser is in front at that moment.
  Future<bool> signIn() async {
    lastError = null;
    final o = await _storage.getOAuthConfig();
    final id = o['clientId'] ?? '', secret = o['clientSecret'] ?? '';
    if (id.isEmpty || secret.isEmpty) {
      lastError = 'Enter the OAuth client ID and secret first.';
      return false;
    }
    HttpServer? server;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final redirect = 'http://localhost:${server.port}';
      final state = List.generate(24, (_) => Random.secure().nextInt(36).toRadixString(36)).join();
      final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': id,
        'redirect_uri': redirect,
        'response_type': 'code',
        'scope': hubScopes.join(' '),
        'access_type': 'offline',
        'prompt': 'consent',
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
        lastError = 'Google returned: ${q['error'] ?? 'no code'}';
        return false;
      }

      // Wait until the user is back in the app, then exchange the code.
      final until = DateTime.now().add(const Duration(minutes: 5));
      while (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      Object? err;
      for (var attempt = 0; attempt < 6; attempt++) {
        try {
          final res = await http.post(Uri.parse('https://oauth2.googleapis.com/token'), body: {
            'code': q['code'],
            'client_id': id,
            'client_secret': secret,
            'redirect_uri': redirect,
            'grant_type': 'authorization_code',
          }).timeout(const Duration(seconds: 20));
          final j = jsonDecode(res.body) as Map<String, dynamic>;
          if (res.statusCode != 200) {
            lastError = 'Google rejected the request: ${j['error_description'] ?? j['error'] ?? res.statusCode}';
            return false;
          }
          final creds = AccessCredentials(
            AccessToken('Bearer', j['access_token'] as String,
                DateTime.now().toUtc().add(Duration(seconds: (j['expires_in'] as num).toInt() - 30))),
            j['refresh_token'] as String?,
            hubScopes,
          );
          await _storage.saveCredentials(creds.toJson());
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
    } catch (e) {
      lastError = '$e';
      return false;
    } finally {
      await server?.close(force: true);
    }
  }
  Future<void> signOut() async {
    final o = await _storage.getOAuthConfig();
    await _storage.deleteAll();
    // deleteAll also drops the client id/secret: put them back so re-sign-in is one tap.
    await _storage.saveOAuthConfig(
      clientId: o['clientId'] ?? '',
      clientSecret: o['clientSecret'] ?? '',
      projectId: o['projectId'] ?? '',
    );
  }

  Future<AutoRefreshingAuthClient?> client() => _api.getAuthenticatedClient(hubScopes);
}

/// Keeps the OAuth client and tokens in Android Keystore-backed storage.
/// Same interface as the desktop [SecureStorageService]; anything an older
/// build left in plain preferences is moved across once, then removed.
class HubSecureStorage {
  static const _s = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _id = 'hub_oauth_client_id', _secret = 'hub_oauth_client_secret', _project = 'hub_oauth_project', _creds = 'hub_oauth_credentials';
  static Future<void>? _migration;

  Future<void> _ready() => _migration ??= () async {
        final hasNew = await _s.read(key: _id) != null || await _s.read(key: _creds) != null;
        if (hasNew) return;
        final old = SecureStorageService();
        final o = await old.getOAuthConfig();
        final c = await old.getCredentials();
        if ((o['clientId'] ?? '').isEmpty && c == null) return;
        await saveOAuthConfig(clientId: o['clientId'] ?? '', clientSecret: o['clientSecret'] ?? '', projectId: o['projectId'] ?? '', skipReady: true);
        if (c != null) await _s.write(key: _creds, value: jsonEncode(c));
        await old.deleteAll();
      }();

  Future<void> saveOAuthConfig({required String clientId, required String clientSecret, required String projectId, bool skipReady = false}) async {
    if (!skipReady) await _ready();
    await _s.write(key: _id, value: clientId);
    await _s.write(key: _secret, value: clientSecret);
    await _s.write(key: _project, value: projectId);
  }

  Future<Map<String, String?>> getOAuthConfig() async {
    await _ready();
    return {'clientId': await _s.read(key: _id), 'clientSecret': await _s.read(key: _secret), 'projectId': await _s.read(key: _project)};
  }

  Future<void> saveCredentials(Map<String, dynamic> json) async {
    await _ready();
    await _s.write(key: _creds, value: jsonEncode(json));
  }

  Future<Map<String, dynamic>?> getCredentials() async {
    await _ready();
    final v = await _s.read(key: _creds);
    return v == null ? null : jsonDecode(v) as Map<String, dynamic>;
  }

  Future<void> deleteAll() async {
    for (final k in [_id, _secret, _project, _creds]) {
      await _s.delete(key: k);
    }
  }
}

double asDouble(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int asInt(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

String prettyJson(Object o) => const JsonEncoder.withIndent('  ').convert(o);
