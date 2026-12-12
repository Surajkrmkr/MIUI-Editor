import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/font_model.dart';

class FontRemoteDataSource {
  FontRemoteDataSource({http.Client? client, SharedPreferences? preferences})
    : _client = client,
      _preferences = preferences;

  final http.Client? _client;
  final SharedPreferences? _preferences;
  final _catalogs = <String, FontListModel>{};
  final _requests = <String, Future<FontListModel>>{};
  final _retryAt = <String, DateTime>{};
  static const _timeout = Duration(seconds: 20);

  Future<FontListModel> fetchFonts(String url) {
    final catalog = _catalogs[url];
    if (catalog != null) return Future.value(catalog);
    return _requests.putIfAbsent(url, () async {
      try {
        return await _fetchFonts(url);
      } finally {
        _requests.remove(url);
      }
    });
  }

  Future<FontListModel> _fetchFonts(String url) async {
    final uri = Uri.parse(url);
    final cacheKey = 'font_catalog_$url';
    final retryKey = 'font_api_retry_${uri.host}';
    try {
      final savedRetry = _preferences?.getInt(retryKey);
      final retryAt =
          _retryAt[uri.host] ??
          (savedRetry == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(savedRetry));
      if (retryAt != null && DateTime.now().isBefore(retryAt)) {
        throw _rateLimitError(retryAt);
      }
      var res = await _get(uri);
      if (res.statusCode != 200 &&
          res.statusCode != 429 &&
          uri.host == 'gitlab.com') {
        final segments = uri.pathSegments;
        final marker = segments.indexOf('-');
        if (marker > 0 &&
            segments.length > marker + 3 &&
            segments[marker + 1] == 'raw') {
          final project = segments.take(marker).join('/');
          final file = segments.skip(marker + 3).join('/');
          final apiUri = Uri(
            scheme: 'https',
            host: 'gitlab.com',
            pathSegments: [
              'api',
              'v4',
              'projects',
              project,
              'repository',
              'files',
              file,
              'raw',
            ],
            queryParameters: {'ref': segments[marker + 2]},
          );
          res = await _get(apiUri);
        }
      }
      if (res.statusCode == 429) {
        final seconds = int.tryParse(res.headers['retry-after'] ?? '') ?? 60;
        final retryAt = DateTime.now().add(Duration(seconds: seconds));
        _retryAt[uri.host] = retryAt;
        try {
          await _preferences?.setInt(retryKey, retryAt.millisecondsSinceEpoch);
        } catch (_) {}
        throw _rateLimitError(retryAt);
      }
      if (res.statusCode != 200) {
        throw Exception('Font API error ${res.statusCode} ($url)');
      }
      final result = FontListModel.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
      _catalogs[url] = result;
      try {
        await _preferences?.setString(cacheKey, res.body);
      } catch (_) {}
      return result;
    } catch (_) {
      final saved = _preferences?.getString(cacheKey);
      if (saved != null) {
        try {
          final result = FontListModel.fromJson(
            jsonDecode(saved) as Map<String, dynamic>,
          );
          _catalogs[url] = result;
          return result;
        } catch (_) {}
      }
      rethrow;
    }
  }

  Exception _rateLimitError(DateTime retryAt) {
    final minutes = (retryAt.difference(DateTime.now()).inSeconds / 60)
        .ceil()
        .clamp(1, 1440);
    return Exception(
      'GitLab is temporarily limiting font requests. '
      'Try again in $minutes minute${minutes == 1 ? '' : 's'}. '
      'No saved font catalog is available yet.',
    );
  }

  Future<http.Response> _get(Uri uri) =>
      (_client?.get(uri) ?? http.get(uri)).timeout(_timeout);
}
