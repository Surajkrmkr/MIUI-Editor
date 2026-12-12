
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Per-account Xiaomi cookies in Android Keystore-backed storage.
/// Sessions never leave the device (they are excluded from Drive backups).
class SessionStore {
  SessionStore([FlutterSecureStorage? storage])
      : _s = storage ?? const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  final FlutterSecureStorage _s;

  PersistCookieJar jar(String profileId) => PersistCookieJar(
        storage: _SecureCookieStorage(_s, 'jar.$profileId.'),
      );

  /// Saves cookies captured from the login WebView (name/value per host).
  Future<void> saveFromWebView(
    String profileId,
    Map<Uri, List<(String, String)>> byUrl,
  ) async {
    final j = jar(profileId);
    await j.deleteAll();
    for (final MapEntry(key: url, value: cookies) in byUrl.entries) {
      await j.saveFromResponse(url, [
        for (final (name, value) in cookies)
          Cookie(name, value)
            ..domain = url.host
            ..path = '/'
            ..secure = true
            ..httpOnly = true
            ..expires = DateTime.now().add(const Duration(days: 365)),
      ]);
    }
  }

  Future<void> delete(String profileId) => jar(profileId).deleteAll();
}

class _SecureCookieStorage implements Storage {
  _SecureCookieStorage(this._s, this._prefix);
  final FlutterSecureStorage _s;
  final String _prefix;

  @override
  Future<void> init(bool persistSession, bool ignoreExpires) async {}

  @override
  Future<String?> read(String key) => _s.read(key: '$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _s.write(key: '$_prefix$key', value: value);

  @override
  Future<void> delete(String key) => _s.delete(key: '$_prefix$key');

  @override
  Future<void> deleteAll(List<String> keys) async {
    for (final k in keys) {
      await delete(k);
    }
  }
}
