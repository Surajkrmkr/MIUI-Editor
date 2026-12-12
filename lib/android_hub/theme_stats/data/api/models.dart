import '../../core/dates.dart';

// Field names mirror the Theme Design Station web client
// (/v3/designers/data-center/*). Parsing is defensive: missing values become
// null/0 instead of throwing, so an API tweak degrades gracefully.

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const {};
List<Map<String, dynamic>> _list(Object? v) =>
    v is List ? v.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList() : const [];
int _int(Object? v) => v is num ? v.round() : int.tryParse('$v') ?? 0;
double? _rate(Object? v) => v is num && v.isFinite ? v.toDouble() : null;
String _str(Object? v) => v == null ? '' : '$v';

class TrendPoint {
  const TrendPoint(this.date, this.downloads);
  final int date;
  final int downloads;

  static List<TrendPoint> parseAll(Object? v) => [
        for (final m in _list(v))
          if (Ymd.parse(m['date']) case final d?)
            TrendPoint(d, _int(m['downloadCount'] ?? m['downloads'])),
      ];
}

class Overview {
  const Overview({
    required this.dataDate,
    required this.downloads,
    required this.users,
    required this.downloadChange,
    required this.userChange,
    required this.trend,
    required this.topThemes,
  });

  final int? dataDate;
  final int downloads;
  final int users;
  final double? downloadChange;
  final double? userChange;
  final List<TrendPoint> trend;
  final List<ThemeRow> topThemes;

  factory Overview.fromJson(Map<String, dynamic> j) {
    final s = _map(j['summary']);
    return Overview(
      dataDate: Ymd.parse(j['dataDate']),
      downloads: _int(s['downloadCount']),
      users: _int(s['downloadUserCount']),
      downloadChange: _rate(s['downloadCountChangeRate']),
      userChange: _rate(s['downloadUserCountChangeRate']),
      trend: TrendPoint.parseAll(j['dailyTrend']),
      topThemes: _list(j['topThemes']).map(ThemeRow.fromJson).toList(),
    );
  }
}

class ThemeRow {
  const ThemeRow({
    required this.productId,
    required this.name,
    this.version = '',
    this.status = '',
    this.createdAt,
    this.priceInCent,
    this.downloads = 0,
    this.changeRate,
    this.share,
    this.rank,
  });

  final String productId;
  final String name;
  final String version;
  final String status;
  final int? createdAt;
  final int? priceInCent;
  final int downloads;
  final double? changeRate;
  final double? share;
  final int? rank;

  factory ThemeRow.fromJson(Map<String, dynamic> j) => ThemeRow(
        productId: _str(j['productId']),
        name: _str(j['productName']),
        version: _str(j['miuiVersion']),
        status: _str(j['status']),
        createdAt: j['createTime'] is num ? (j['createTime'] as num).toInt() : null,
        priceInCent: j['priceInCent'] is num ? (j['priceInCent'] as num).toInt() : null,
        downloads: _int(j['downloadCount']),
        changeRate: _rate(j['changeRate'] ?? j['downloadCountChangeRate']),
        share: _rate(j['downloadShare']),
        rank: j['rank'] is num ? (j['rank'] as num).toInt() : null,
      );
}

class ThemePage {
  const ThemePage(this.rows, this.total, this.dataDate);
  final List<ThemeRow> rows;
  final int total;
  final int? dataDate;

  factory ThemePage.fromJson(Map<String, dynamic> j) => ThemePage(
        _list(j['data']).map(ThemeRow.fromJson).toList(),
        _int(j['total']),
        Ymd.parse(j['dataDate']),
      );
}

class RegionRow {
  const RegionRow(this.code, this.downloads, this.rank);
  final String code;
  final int downloads;
  final int? rank;
}

class ThemeDetail {
  const ThemeDetail({
    required this.theme,
    required this.downloads,
    required this.changeRate,
    required this.trend,
    required this.regions,
  });

  final ThemeRow theme;
  final int downloads;
  final double? changeRate;
  final List<TrendPoint> trend;
  final List<RegionRow> regions;

  factory ThemeDetail.fromJson(Map<String, dynamic> j) {
    final d = _map(j['download']);
    return ThemeDetail(
      theme: ThemeRow.fromJson(_map(j['theme'])),
      downloads: _int(d['downloadCount']),
      changeRate: _rate(d['changeRate']),
      trend: TrendPoint.parseAll(j['dailyTrend']),
      regions: [
        for (final r in _list(j['regions']))
          RegionRow(
            _str(r['regionCode']),
            _int(r['downloadCount']),
            r['rank'] is num ? (r['rank'] as num).toInt() : null,
          ),
      ],
    );
  }
}

/// Signed-in designer (`GET /v1/designers`); only the display fields we need.
class DesignerInfo {
  const DesignerInfo(this.id, this.name, this.avatar);
  final String id;
  final String name;
  final String avatar;

  factory DesignerInfo.fromJson(Map<String, dynamic> j) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = j[k];
        if (v != null && '$v'.trim().isNotEmpty) return '$v';
      }
      return '';
    }

    return DesignerInfo(
      pick(['designerId', 'userId', 'id', 'xiaomiId']),
      pick(['designerName', 'nickName', 'nickname', 'name', 'userName']),
      pick(['avatar', 'avatarUrl', 'icon', 'headImg']),
    );
  }
}

class RevenueStats {
  const RevenueStats({
    this.paid = 0.0,
    this.flow = 0.0,
    this.total = 0.0,
    this.other = 0.0,
  });

  final double paid;   // Paid theme downloads revenue
  final double flow;   // Ad revenue (流量收入 / flow income)
  final double total;  // Total turnover
  final double other;  // Other incentives

  factory RevenueStats.fromJson(Map<String, dynamic> j) {
    double parseAmount(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      return 0.0;
    }

    return RevenueStats(
      paid: parseAmount(j['paid'] ?? j['paidIncome']),
      flow: parseAmount(j['flow'] ?? j['flowIncome']),
      total: parseAmount(j['total'] ?? j['totalTurnover'] ?? j['totalRevenue']),
      other: parseAmount(j['other'] ?? j['otherIncome']),
    );
  }
}

class ThemeRevenueItem {
  const ThemeRevenueItem({
    required this.productId,
    required this.name,
    this.productType = 'THEME',
    this.activeAmount = 0,
    this.orderCount = 0,
    this.orderCountPercent = 0.0,
    this.revenue = 0.0,
    this.revenuePercent = 0.0,
    this.price = 0.0,
    this.share = '70%',
    this.cover,
  });

  final String productId;
  final String name;
  final String productType;
  final int activeAmount;
  final int orderCount;
  final double orderCountPercent;
  final double revenue;
  final double revenuePercent;
  final double price;
  final String share;
  final String? cover;

  static List<ThemeRevenueItem> parseList(Map<String, dynamic> j) {
    final list = _list(j['detailInfoList'] ?? j['data'] ?? j['list']);
    return [
      for (final m in list)
        ThemeRevenueItem(
          productId: _str(m['productId']),
          name: _str(m['productName'] ?? m['name']),
          productType: _str(m['productType'] ?? 'THEME'),
          activeAmount: _int(m['activeAmount']),
          orderCount: _int(m['orderCount'] ?? m['totalOrderCount']),
          orderCountPercent: _rate(m['orderCountPercent']) ?? 0.0,
          revenue: (m['revenue'] as num?)?.toDouble() ??
              (m['totalRevenue'] as num?)?.toDouble() ??
              double.tryParse('${m['revenue'] ?? m['totalRevenue']}') ??
              0.0,
          revenuePercent: _rate(m['revenuePercent']) ?? 0.0,
          price: (m['priceInCent'] as num?)?.toDouble() != null
              ? (m['priceInCent'] as num).toDouble() / 100
              : double.tryParse('${m['price']}') ?? 0.0,
          share: _str(m['share'] ?? '70%'),
          cover: m['cover'] as String?,
        ),
    ];
  }
}

class AuditItem {
  const AuditItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.version,
    required this.status,
    this.statusName = '',
    this.qualityGrade,
    this.priceInCent,
    this.rejectReason,
    this.createTime,
    this.updateTime,
    this.cover,
  });

  final String id;
  final String productId;
  final String name;
  final String version;
  final String status;
  final String statusName;
  final String? qualityGrade;
  final int? priceInCent;
  final String? rejectReason;
  final int? createTime;
  final int? updateTime;
  final String? cover;

  bool get isReviewing =>
      status == 'WAIT_AUDIT' ||
      status == 'UNDER_REVIEW' ||
      status == 'AUDITING' ||
      status == 'WAITING_PRICE_REVIEW' ||
      status == 'WAITING_SUBMIT' ||
      status == 'CONTENT_REVIEW';
  bool get isRejected =>
      status == 'REJECTED' ||
      status == 'AUDIT_FAILED' ||
      status == 'REFUSED';
  bool get isPassed =>
      status == 'PASSED' ||
      status == 'ONLINE' ||
      status == 'AUDIT_SUCCESS';

  static int? _parseTimestamp(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    if (v is String) {
      final parsed = DateTime.tryParse(v);
      if (parsed != null) return parsed.millisecondsSinceEpoch;
      return int.tryParse(v);
    }
    return null;
  }

  static List<AuditItem> parseList(Map<String, dynamic> j) {
    final list = _list(j['data'] ?? j['list'] ?? j['audits']);
    return [
      for (final m in list)
        AuditItem(
          id: _str(m['id'] ?? m['auditId'] ?? m['productId']),
          productId: _str(m['productId'] ?? m['id']),
          name: _str(m['name'] ?? m['productName'] ?? m['themeName']),
          version: _str(m['version'] ?? m['auditMiuiVersion'] ?? m['miuiVersion']),
          status: _str(m['status'] ?? m['auditState'] ?? m['auditStatus']),
          statusName: _str(m['displayState'] ?? m['statusName'] ?? m['auditStatusName'] ?? m['auditState']),
          qualityGrade: m['qualityGrade'] as String?,
          priceInCent: (m['priceInCent'] as num?)?.toInt() ?? int.tryParse('${m['priceInCent']}'),
          rejectReason: m['rejectReason'] as String? ?? m['auditReason'] as String?,
          createTime: _parseTimestamp(m['createTime'] ?? m['addTime']),
          updateTime: _parseTimestamp(m['updateTime']),
          cover: m['showedSnapshot'] as String? ?? m['cover'] as String?,
        ),
    ];
  }
}

class AuditDetail {
  const AuditDetail({
    required this.id,
    required this.status,
    this.qualityGrade,
    this.allowedPriceRange,
    this.rejectReason,
    this.testPassed = false,
  });

  final String id;
  final String status;
  final String? qualityGrade;
  final String? allowedPriceRange;
  final String? rejectReason;
  final bool testPassed;

  factory AuditDetail.fromJson(Map<String, dynamic> j) => AuditDetail(
        id: _str(j['id'] ?? j['auditId']),
        status: _str(j['status'] ?? j['auditStatus']),
        qualityGrade: j['qualityGrade'] as String?,
        allowedPriceRange: j['allowedPriceRange'] as String?,
        rejectReason: j['rejectReason'] as String? ?? j['auditReason'] as String?,
        testPassed: j['testPassed'] == true || j['testStatus'] == 'PASSED',
      );
}

class NoticeItem {
  const NoticeItem({
    required this.id,
    required this.title,
    required this.content,
    required this.createTime,
    this.read = false,
    this.type = '',
  });

  final String id;
  final String title;
  final String content;
  final int createTime;
  final bool read;
  final String type;

  static List<NoticeItem> parseList(Map<String, dynamic> j) {
    final list = _list(j['data'] ?? j['list'] ?? j['notices']);
    return [
      for (final m in list)
        NoticeItem(
          id: _str(m['id'] ?? m['noticeId']),
          title: _str(m['title'] ?? m['noticeTitle'] ?? m['subject']),
          content: _str(m['content'] ?? m['noticeContent'] ?? m['body']),
          createTime: AuditItem._parseTimestamp(m['createTime'] ?? m['addTime']) ?? 0,
          read: m['read'] == true || m['isRead'] == 1,
          type: _str(m['type']),
        ),
    ];
  }
}
