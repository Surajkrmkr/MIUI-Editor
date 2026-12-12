import 'dart:convert';

import 'package:http/http.dart' as http;

const _base = 'https://asia-south1-wallrio-promo.cloudfunctions.net';

class CoachData {
  CoachData(this.j);
  final Map<String, dynamic> j;
  String get today => j['today'] as String;
  List<Map<String, dynamic>> get habits => [for (final h in (j['config']['habits'] as List)) if (h['id'] != 'clean') h as Map<String, dynamic>];
  List<String> get penaltyList => [for (final p in (j['config']['penalties'] as List)) '$p'];
  Map<String, dynamic> get days => (j['days'] as Map).cast<String, dynamic>();
  Map<String, dynamic> get streaks => (j['streaks'] as Map).cast<String, dynamic>();
  List<Map<String, dynamic>> get owed => [for (final o in (j['owed'] as List)) o as Map<String, dynamic>];
  Map<String, dynamic>? get digest => j['digest'] as Map<String, dynamic>?;
  List<Map<String, dynamic>> get learn => [for (final l in (j['learn'] as List)) l as Map<String, dynamic>];

  num? value(String date, String habit) => ((days[date] as Map?)?['values'] as Map?)?[habit] as num?;

  static bool done(Map<String, dynamic> h, num? v) {
    final t = h['target'] as num;
    if (h['max'] == true) return v != null && v <= t;
    return (v ?? 0) >= t;
  }
}

Map<String, String> _h(String key, {bool json = false}) => {'x-admin-key': key, if (json) 'content-type': 'application/json'};

Future<CoachData> fetchCoach(String key) async {
  final r = await http.get(Uri.parse('$_base/coachGet'), headers: _h(key)).timeout(const Duration(seconds: 40));
  if (r.statusCode != 200) throw Exception('Server returned ${r.statusCode}');
  return CoachData(jsonDecode(r.body) as Map<String, dynamic>);
}

Future<void> coachLog(String key, Map<String, dynamic> body) async {
  final r = await http.post(Uri.parse('$_base/coachLog'), headers: _h(key, json: true), body: jsonEncode(body)).timeout(const Duration(seconds: 30));
  if (r.statusCode != 200) throw Exception('Server returned ${r.statusCode}');
}

Future<Map<String, dynamic>> coachSpeak(String key, String prompt, String text) async {
  final r = await http
      .post(Uri.parse('$_base/coachSpeak'), headers: _h(key, json: true), body: jsonEncode({'prompt': prompt, 'text': text}))
      .timeout(const Duration(seconds: 130));
  if (r.statusCode != 200) throw Exception(r.body);
  return jsonDecode(r.body) as Map<String, dynamic>;
}

extension CoachSaved on CoachData {
  List<Map<String, dynamic>> get saved => [for (final l in (j['saved'] as List? ?? [])) (l as Map).cast<String, dynamic>()];
}

Future<void> learnSave(String key, Map<String, dynamic> body) async {
  final r = await http.post(Uri.parse('$_base/learnSave'), headers: _h(key, json: true), body: jsonEncode(body)).timeout(const Duration(seconds: 30));
  if (r.statusCode != 200) throw Exception(r.body.isEmpty ? 'Server returned ${r.statusCode}' : r.body);
}
