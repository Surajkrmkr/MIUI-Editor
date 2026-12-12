import 'package:intl/intl.dart';

final _compact = NumberFormat.compact();
String compactNum(num n) => _compact.format(n);

String money(double v, String currency) {
  final f = NumberFormat.currency(name: currency, symbol: _sym(currency), decimalDigits: v.abs() >= 100 ? 0 : 2);
  return f.format(v);
}

String _sym(String c) => switch (c) { 'USD' => '\$', 'INR' => '₹', 'EUR' => '€', 'GBP' => '£', _ => '$c ' };

double? pctChange(num now, num before) => before == 0 ? null : (now - before) / before * 100;
