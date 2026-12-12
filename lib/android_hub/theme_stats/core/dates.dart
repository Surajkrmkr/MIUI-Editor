import 'package:intl/intl.dart';

/// Xiaomi's data-center dates are `yyyymmdd` integers (GMT+8 calendar days).
abstract final class Ymd {
  static DateTime toDate(int ymd) =>
      DateTime.utc(ymd ~/ 10000, ymd ~/ 100 % 100, ymd % 100);

  static int fromDate(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  static int addDays(int ymd, int days) =>
      fromDate(toDate(ymd).add(Duration(days: days)));

  /// Accepts `20261015`, `"20261015"`, `"2026-10-15"` or epoch millis.
  static int? parse(Object? v) {
    if (v == null) return null;
    if (v is num) {
      final n = v.toInt();
      if (n > 19000101 && n < 30000101) return n;
      if (n > 100000000000) {
        return fromDate(
          DateTime.fromMillisecondsSinceEpoch(n, isUtc: true)
              .add(const Duration(hours: 8)),
        );
      }
      return null;
    }
    final s = v.toString().trim();
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 8) return int.tryParse(digits);
    final n = int.tryParse(s);
    return n == null ? null : parse(n);
  }

  static String short(int ymd) => DateFormat('d MMM').format(toDate(ymd));
  static String long(int ymd) => DateFormat('d MMM yyyy').format(toDate(ymd));
}
