import 'dart:convert';

import 'package:http/http.dart' as http;

const _base = 'https://asia-south1-wallrio-promo.cloudfunctions.net';

/// One font as reported by the FontAutopilot pipeline.
class FontItem {
  FontItem(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String;
  String get family => (j['family'] as String?) ?? id;
  String get language => (j['language'] as String?) ?? '';
  String get category => (j['category'] as String?) ?? '';
  double get price => ((j['price'] as num?) ?? 0).toDouble();
  List<String> get tags => [for (final t in (j['tags'] as List? ?? const [])) '$t'];
  String get caption => (j['caption'] as String?) ?? '';
  String get base => (j['base'] as String?) ?? '';
  String get status => (j['status'] as String?) ?? 'planned';
  String? get error => j['error'] as String?;
  bool get isUp => status == 'uploaded' || status == 'live';
}

/// One day's batch: a festival collection or an evergreen mix.
class FontBatch {
  FontBatch(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String;
  String get date => (j['date'] as String?) ?? '';
  bool get festival => j['mode'] == 'festival';
  String? get event => j['event'] as String?;
  String? get collection => j['collection'] as String?;
  String get language => (j['language'] as String?) ?? '';
  Map<String, dynamic> get summary => (j['summary'] as Map?)?.cast<String, dynamic>() ?? const {};
  int get count => (summary['count'] as num?)?.toInt() ?? 0;
  int get uploaded => (summary['uploaded'] as num?)?.toInt() ?? 0;
  int get failed => (summary['failed'] as num?)?.toInt() ?? 0;
  double get value => ((summary['revenuePotential'] as num?) ?? 0).toDouble();
  Map<String, int> get prices => {for (final e in ((summary['price'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()};
  Map<String, int> get categories => {for (final e in ((summary['category'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()};
  String get title => collection ?? '$language mix';
  List<FontItem> get items => [for (final i in (j['items'] as List? ?? const [])) FontItem((i as Map).cast<String, dynamic>())];
}

Map<String, String> mediaHeaders(String key) => {'x-admin-key': key};

String mediaUrl(String batch, String kind, {String? id}) =>
    '$_base/fontsMedia?batch=${Uri.encodeQueryComponent(batch)}&kind=$kind${id == null ? '' : '&id=${Uri.encodeQueryComponent(id)}'}';

Future<List<FontBatch>> fetchBatches(String key) async {
  final r = await http.get(Uri.parse('$_base/fontsFeed'), headers: mediaHeaders(key)).timeout(const Duration(seconds: 40));
  if (r.statusCode == 403) throw Exception('The admin key was rejected.');
  if (r.statusCode != 200) throw Exception('Server returned ${r.statusCode}');
  final j = jsonDecode(r.body) as Map<String, dynamic>;
  return [for (final b in (j['batches'] as List)) FontBatch((b as Map).cast<String, dynamic>())];
}

Future<FontBatch> fetchBatch(String key, String id) async {
  final r = await http.get(Uri.parse('$_base/fontsFeed?batch=${Uri.encodeQueryComponent(id)}'), headers: mediaHeaders(key)).timeout(const Duration(seconds: 40));
  if (r.statusCode != 200) throw Exception('Server returned ${r.statusCode}');
  final list = (jsonDecode(r.body) as Map<String, dynamic>)['batches'] as List;
  if (list.isEmpty) throw Exception('Batch not found');
  return FontBatch((list.first as Map).cast<String, dynamic>());
}
