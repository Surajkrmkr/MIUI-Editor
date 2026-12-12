import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key/value cache so every dashboard can show its last numbers instantly
/// and refresh in the background. Values are plain strings (JSON).
abstract final class HubCache {
  static Future<String?> read(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getString('hubcache_$key');
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, String value) async {
    try {
      await (await SharedPreferences.getInstance()).setString('hubcache_$key', value);
    } catch (_) {}
  }
}
