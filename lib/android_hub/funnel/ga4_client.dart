import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../google/hub_google.dart';
import '../hub_cache.dart';
import 'ga4_data.dart';

/// Calls the Google Analytics Data API with the hub's shared Google sign-in.
abstract final class Ga4Client {
  static const _propertyKey = 'hub_ga4_property';

  static Future<String> property() async {
    try {
      final v = (await SharedPreferences.getInstance()).getString(_propertyKey);
      return v == null || v.trim().isEmpty ? defaultGa4Property : v.trim();
    } catch (_) {
      return defaultGa4Property;
    }
  }

  /// Accepts "370060122" or "properties/370060122".
  static Future<void> saveProperty(String value) async {
    final id = RegExp(r'\d+').firstMatch(value)?.group(0);
    final p = await SharedPreferences.getInstance();
    if (id == null) {
      await p.remove(_propertyKey);
    } else {
      await p.setString(_propertyKey, id);
    }
  }

  /// Runs one report. The raw response is cached under [cacheKey] so the
  /// dashboard can show the last numbers instantly next time.
  static Future<Ga4Table> run(Map<String, dynamic> body, {required String cacheKey}) async {
    final client = await HubGoogle.instance.client();
    if (client == null) {
      throw const Ga4Error(Ga4ErrorKind.setup, 'Sign in with Google to see your funnel.');
    }
    final pid = await property();
    try {
      final res = await client.post(
        Uri.parse('https://analyticsdata.googleapis.com/v1beta/properties/$pid:runReport'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (res.statusCode != 200) throw Ga4Error.fromResponse(res.statusCode, res.body);
      HubCache.write('${cacheKey}_$pid', res.body);
      return Ga4Table.parse(res.body);
    } on Ga4Error {
      rethrow;
    } catch (e) {
      // Google's auth client throws before a response exists when the saved
      // sign-in lacks a permission; turn that into the same typed error.
      throw Ga4Error.fromException(e);
    } finally {
      client.close();
    }
  }

  /// The last response saved for [cacheKey], if any.
  static Future<Ga4Table?> cached(String cacheKey) async {
    final pid = await property();
    final raw = await HubCache.read('${cacheKey}_$pid');
    if (raw == null) return null;
    try {
      return Ga4Table.parse(raw);
    } catch (_) {
      return null;
    }
  }
}
