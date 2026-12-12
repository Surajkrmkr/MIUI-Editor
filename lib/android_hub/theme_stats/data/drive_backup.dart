import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import 'stats_db.dart';

/// Stats history backup in the user's own Google Drive (hidden app folder,
/// `drive.appdata` scope). Xiaomi sessions are never included.
class DriveBackup {
  DriveBackup(this.db, [FlutterSecureStorage? store])
      : _store = store ?? const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  final StatsDb db;
  final FlutterSecureStorage _store;

  static const _scope = drive.DriveApi.driveAppdataScope;
  static const _file = 'theme_stats_backup.json.gz';

  /// Web OAuth client id from Google Cloud (see setup steps), passed with
  /// `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`, or stored at runtime.
  static const serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static bool get configured => true;

  static String? sanitizeClientId(String? raw) {
    if (raw == null) return null;
    var s = raw.trim();
    if ((s.startsWith('"') && s.endsWith('"')) || (s.startsWith("'") && s.endsWith("'"))) {
      s = s.substring(1, s.length - 1).trim();
    }
    s = s.replaceFirst(RegExp(r'^https?://', caseSensitive: false), '');
    if (s.contains('/')) {
      s = s.split('/').first;
    }
    s = s.trim();
    return s.isEmpty ? null : s;
  }

  Future<String?> getClientId() async {
    final custom = await _store.read(key: 'drive.client_id');
    final cleanCustom = sanitizeClientId(custom);
    if (cleanCustom != null) return cleanCustom;
    return serverClientId.isNotEmpty ? sanitizeClientId(serverClientId) : null;
  }

  Future<void> setClientId(String? id) async {
    final clean = sanitizeClientId(id);
    if (clean == null) {
      await _store.delete(key: 'drive.client_id');
    } else {
      await _store.write(key: 'drive.client_id', value: clean);
    }
    _initialized = false;
  }

  static bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    final cid = await getClientId();
    await GoogleSignIn.instance.initialize(serverClientId: cid);
    _initialized = true;
  }

  Future<String?> connectedEmail() => _store.read(key: 'drive.email');
  Future<DateTime?> lastBackup() async {
    final v = await _store.read(key: 'drive.last');
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<bool> isAutoBackupEnabled() async {
    final v = await _store.read(key: 'drive.auto_backup');
    return v == null ? true : v == '1';
  }

  Future<void> setAutoBackupEnabled(bool enabled) =>
      _store.write(key: 'drive.auto_backup', value: enabled ? '1' : '0');

  /// Interactive Google sign-in + Drive consent.
  Future<String> connect() async {
    await _init();
    final account = await GoogleSignIn.instance.authenticate();
    await account.authorizationClient.authorizeScopes([_scope]);
    await _store.write(key: 'drive.email', value: account.email);
    return account.email;
  }

  Future<void> disconnect() async {
    await _init();
    await GoogleSignIn.instance.disconnect();
    await _store.delete(key: 'drive.email');
  }

  /// [interactive] false is used from background sync; it never shows UI.
  Future<drive.DriveApi?> _api({required bool interactive}) async {
    await _init();
    GoogleSignInAccount? account =
        await GoogleSignIn.instance.attemptLightweightAuthentication();
    if (account == null && interactive) {
      account = await GoogleSignIn.instance.authenticate();
    }
    if (account == null) return null;
    final authz = interactive
        ? await account.authorizationClient.authorizeScopes([_scope])
        : await account.authorizationClient.authorizationForScopes([_scope]);
    if (authz == null) return null;
    return drive.DriveApi(_BearerClient(authz.accessToken));
  }

  Future<String?> _existingId(drive.DriveApi api) async {
    final list = await api.files.list(
      spaces: 'appDataFolder',
      q: "name = '$_file' and trashed = false",
      $fields: 'files(id, modifiedTime)',
    );
    return list.files?.firstOrNull?.id;
  }

  Future<bool> backup({bool interactive = true}) async {
    final api = await _api(interactive: interactive);
    if (api == null) return false;
    final bytes = gzip.encode(utf8.encode(jsonEncode(await db.export())));
    final media = drive.Media(Stream.value(bytes), bytes.length,
        contentType: 'application/gzip');
    final id = await _existingId(api);
    if (id == null) {
      await api.files.create(
        drive.File(name: _file, parents: ['appDataFolder']),
        uploadMedia: media,
      );
    } else {
      await api.files.update(drive.File(), id, uploadMedia: media);
    }
    await _store.write(key: 'drive.last', value: DateTime.now().toIso8601String());
    return true;
  }

  /// Merges the Drive backup into local history; returns rows restored.
  Future<int?> restore() async {
    final api = await _api(interactive: true);
    if (api == null) return null;
    final id = await _existingId(api);
    if (id == null) return 0;
    final media = await api.files.get(id,
        downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
    final bytes = <int>[];
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
    }
    final data = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
    return db.import(data);
  }
}

class _BearerClient extends http.BaseClient {
  _BearerClient(this._token);
  final String _token;
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }
}
