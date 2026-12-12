import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'models.dart';

class AuthExpired implements Exception {
  const AuthExpired();
  @override
  String toString() => 'Session expired — sign in again';
}

class ApiError implements Exception {
  const ApiError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Client for the Theme Design Station data center, scoped to one account.
class XiaomiApi {
  XiaomiApi(this.jar, {Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: host,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 30),
                headers: {
                  'Accept': 'application/json, text/plain, */*',
                  'User-Agent': userAgent,
                  'Referer': '$host/data-center',
                },
                validateStatus: (_) => true,
              ),
            ) {
    _dio.interceptors.add(CookieManager(jar));
  }

  static const host = 'https://in.zhuti.designer.intl.xiaomi.com';
  static const _dc = '/v3/designers/data-center';
  static const userAgent =
      'Mozilla/5.0 (Linux; Android 16) AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/140.0 Mobile Safari/537.36';

  final CookieJar jar;
  final Dio _dio;

  Future<DesignerInfo> designer() async =>
      DesignerInfo.fromJson(await _get('/v1/designers'));

  Future<Overview> overview(int periodDays) async => Overview.fromJson(
        await _get('$_dc/overview', {'periodDays': periodDays}),
      );

  Future<ThemePage> themes(int periodDays, {int page = 0, int size = 50}) async =>
      ThemePage.fromJson(
        await _get('$_dc/themes', {
          'periodDays': periodDays,
          'pageIndex': page,
          'sizeOfPage': size,
        }),
      );

  /// Every theme across all pages.
  Future<ThemePage> allThemes(int periodDays) async {
    final rows = <ThemeRow>[];
    var page = 0;
    ThemePage p;
    do {
      p = await themes(periodDays, page: page++);
      rows.addAll(p.rows);
    } while (p.rows.isNotEmpty && rows.length < p.total && page < 40);
    return ThemePage(rows, p.total, p.dataDate);
  }

  Future<ThemeDetail> themeDetail(String productId, int periodDays) async =>
      ThemeDetail.fromJson(
        await _get('$_dc/themes/$productId', {'periodDays': periodDays}),
      );

  /// Cover thumbnail (`showedSnapshot`, resized like the web client does).
  Future<String?> coverUrl(String productId) async {
    final d = await _get('/v3/designers/products/$productId', {
      'productType': 'THEME',
    });
    final url = d['showedSnapshot'];
    if (url is! String || url.isEmpty) return null;
    return url.replaceFirst(RegExp(r'/w.*?/'), '/w200/');
  }

  /// Revenue stats for a period ('YESTERDAY', 'CURRENT_MONTH', 'ALL').
  Future<RevenueStats> revenueStats(String period) async {
    try {
      // Try default host first
      final res = await _get('/v2/designers/revenues/stats/$period');
      return RevenueStats.fromJson(res);
    } catch (e) {
      // If 404 on in.zhuti, try global zhuti host
      try {
        final r = await _dio.get<dynamic>(
          'https://zhuti.designer.intl.xiaomi.com/v2/designers/revenues/stats/$period',
        );
        print('[XiaomiApi] global zhuti revenueStats($period) -> ${r.statusCode}: ${r.data}');
        if (r.data is Map && r.data['data'] is Map) {
          return RevenueStats.fromJson(r.data['data'] as Map<String, dynamic>);
        }
      } catch (e2) {
        print('[XiaomiApi] global zhuti revenueStats error: $e2');
      }
      return const RevenueStats();
    }
  }

  /// Withdrawable remainder revenue balance.
  Future<double> revenueRemainder() async {
    try {
      final res = await _get('/v2/designers/revenues/stats/remainders');
      final val = res['remainderAmount'] ?? res['remainder'] ?? res['amount'];
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    } catch (_) {
      try {
        final r = await _dio.get<dynamic>(
          'https://zhuti.designer.intl.xiaomi.com/v2/designers/revenues/stats/remainders',
        );
        print('[XiaomiApi] global zhuti remainders -> ${r.statusCode}: ${r.data}');
        if (r.data is Map && r.data['data'] is Map) {
          final m = r.data['data'] as Map;
          final val = m['remainderAmount'] ?? m['remainder'] ?? m['amount'];
          if (val is num) return val.toDouble();
          if (val is String) return double.tryParse(val) ?? 0.0;
        }
      } catch (_) {}
      return 0.0;
    }
  }

  /// Itemized revenue per theme (sales, orders, pricing, designer share %).
  Future<List<ThemeRevenueItem>> revenueDetail({
    int page = 1,
    int size = 100,
    String period = 'CURRENT_MONTH',
  }) async {
    try {
      final now = DateTime.now();
      final DateTime start;
      final DateTime end;
      if (period == 'YESTERDAY') {
        final y = now.subtract(const Duration(days: 1));
        start = DateTime(y.year, y.month, y.day);
        end = DateTime(now.year, now.month, now.day);
      } else if (period == 'ALL') {
        start = DateTime(2020, 1, 1);
        end = now.add(const Duration(days: 1));
      } else {
        start = DateTime(now.year, now.month, 1);
        end = now.add(const Duration(days: 1));
      }

      final payload = {
        'startTime': start.millisecondsSinceEpoch,
        'endTime': end.millisecondsSinceEpoch,
        'productName': '',
        'sizeOfPage': size,
        'pageIndex': page,
      };

      final res = await _postJson('/v3/designers/revenues/stats/detail', payload);
      return ThemeRevenueItem.parseList(res);
    } catch (e) {
      print('[XiaomiApi] revenueDetail error: $e');
      return const [];
    }
  }

  /// List of submissions in review, approved, or rejected.
  Future<List<AuditItem>> audits({int page = 0, int size = 30}) async {
    try {
      final res = await _get('/v3/designers/audits', {
        'productType': 'THEME',
        'pageIndex': page,
        'sizeOfPage': size,
      });
      return AuditItem.parseList(res);
    } catch (e) {
      print('[XiaomiApi] audits error: $e');
      return const [];
    }
  }

  /// Detailed audit state, test progress, and rejection reasons.
  Future<AuditDetail?> auditDetail(String auditId) async {
    try {
      final res = await _get('/v3/designers/audits/$auditId');
      return AuditDetail.fromJson(res);
    } catch (_) {
      return null;
    }
  }

  /// Number of unread notices / alerts.
  Future<int> unreadNotices() async {
    try {
      final res = await _get('/v3/notice/getUnreadNum');
      final n = res['unreadNum'] ?? res['unreadCount'] ?? res['count'];
      return n is num ? n.toInt() : int.tryParse('$n') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// System notices, audit alerts, and policy updates.
  Future<List<NoticeItem>> notices({int page = 0, int size = 20}) async {
    try {
      final res = await _get('/v3/notice/getNoticeByPage', {
        'pageIndex': page,
        'sizeOfPage': size,
      });
      return NoticeItem.parseList(res);
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
    bool retried = false,
  ]) async {
    final r = await _dio.get<dynamic>(path, queryParameters: query);
    print('[XiaomiApi] GET $path ${query ?? ""} -> ${r.statusCode}: ${r.data}');
    final body = r.data;
    if (r.statusCode == 401 || (body is Map && body['code'] == 401)) {
      final login = body is Map ? body['loginUrl'] as String? : null;
      if (!retried && login != null && await _renew(login)) {
        return _get(path, query, true);
      }
      throw const AuthExpired();
    }
    if (r.statusCode != 200 || body is! Map) {
      throw ApiError('HTTP ${r.statusCode} for $path: ${r.data}');
    }
    final data = body['data'];
    if (data is Map) return data.cast<String, dynamic>();
    if (data is List) return {'data': data};
    return body.cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> data, [
    bool retried = false,
  ]) async {
    final r = await _dio.post<dynamic>(
      path,
      data: data,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
    print('[XiaomiApi] POST $path $data -> ${r.statusCode}: ${r.data}');
    final body = r.data;
    if (r.statusCode == 401 || (body is Map && body['code'] == 401)) {
      final login = body is Map ? body['loginUrl'] as String? : null;
      if (!retried && login != null && await _renew(login)) {
        return _postJson(path, data, true);
      }
      throw const AuthExpired();
    }
    if (r.statusCode != 200 || body is! Map) {
      throw ApiError('HTTP ${r.statusCode} for $path');
    }
    final d = body['data'];
    if (d is Map) return d.cast<String, dynamic>();
    if (d is List) return {'data': d};
    return body.cast<String, dynamic>();
  }

  /// Follows Xiaomi SSO redirects with the stored account cookies; if the
  /// account login (passToken) is still valid, this mints a fresh session.
  Future<bool> _renew(String loginUrl) async {
    var url = loginUrl;
    for (var hop = 0; hop < 12; hop++) {
      final r = await _dio.get<dynamic>(
        url,
        options: Options(followRedirects: false, responseType: ResponseType.plain),
      );
      final loc = r.headers.value('location');
      if (r.statusCode == null || r.statusCode! < 300 || r.statusCode! >= 400 || loc == null) {
        break;
      }
      url = Uri.parse(url).resolve(loc).toString();
      if (Uri.parse(url).host == Uri.parse(host).host &&
          !url.contains('/sts')) {
        return true;
      }
    }
    final check = await _dio.get<dynamic>('/v1/designers');
    return check.statusCode == 200 &&
        !(check.data is Map && (check.data as Map)['code'] == 401);
  }
}
