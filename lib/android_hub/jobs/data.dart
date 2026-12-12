import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Piyush's profile, the source of truth for fit scoring and tailoring.
/// Mirrors Resume/AGENTS.md. Never invent metrics beyond these.
const candidateProfile = '''
Piyush Varshney — Growth Product Manager. Immediate joiner. Current CTC 6.1 LPA.
Product Manager, Xiaomi Technology India, Bangalore, Sep 2022 – Jun 2026 (MIUI Themes, Xiaomi TV+ CTV/FAST, 100M+ users):
- \$1.8M+ ad revenue (+44.78%); 29.87% global / 46.13% India revenue growth; TV+ DAU +53.25%
- CTR +31.44% / +25.26% via segmentation and event-driven targeting (CPI/CPM/CPS)
- A/B experiments on onboarding, pricing, content placement, localization
- Instagram followers 14K → 200K (~14x, ~30% of app downloads); 2K+ creator ecosystem
- 8-language AI content strategy; \$150K+ sponsorships; 3 global competitions with Google Gemini & Amazon Music; led MIPC 2025–26
Product Specialist, Nuntiare Promotions, Pune, Nov 2020 – Aug 2022: UA +15–25%, conversion +18%, ROI +20%, drop-offs −12%.
Project: BuffyWalls (founder) — 600K+ downloads, 4.7★, retention +30%, 75%+ monthly active.
Skills: product strategy, experimentation, monetization, funnels, GTM, pricing, SQL, Looker, Power BI, Firebase, GA, AppsFlyer, Branch, Figma, GPT/Gemini/Claude.
Education: BCA, Manipal University Jaipur (online), 2023–2026. No MBA.
Targets: PM, APM, Product Ops, PMM. India (Bangalore, Gurugram, Noida, Delhi, Mumbai), remote, abroad (UAE, Singapore, Germany, Netherlands).
Avoid Indian startups; abroad only well-funded startups or established companies. Skip MBA-only or very senior (8+ yrs) roles.
''';

const targetRoles = [
  'Product Manager',
  'Associate Product Manager',
  'Growth Product Manager',
  'Product Operations Manager',
  'Product Marketing Manager',
];

const targetLocations = <(String, String)>[
  // (label, LinkedIn location text)
  ('Bengaluru', 'Bengaluru, Karnataka, India'),
  ('Gurugram', 'Gurugram, Haryana, India'),
  ('Noida', 'Noida, Uttar Pradesh, India'),
  ('Delhi', 'Delhi, India'),
  ('Mumbai', 'Mumbai, Maharashtra, India'),
  ('Remote', 'India'),
  ('Dubai', 'Dubai, United Arab Emirates'),
  ('Singapore', 'Singapore'),
  ('Berlin', 'Berlin, Germany'),
  ('Netherlands', 'Netherlands'),
];

/// LinkedIn search, last 24h, mid-level + associate, company size 201+ (skips most startups).
String linkedInUrl(String role, (String, String) loc) {
  final q = {
    'keywords': role,
    'location': loc.$2,
    'f_TPR': 'r86400',
    'f_E': '2,3,4',
    if (loc.$1 == 'Remote') 'f_WT': '2',
    'sortBy': 'DD',
  };
  return Uri.https('www.linkedin.com', '/jobs/search/', q).toString();
}

String naukriUrl(String role, String city) {
  final slug = role.toLowerCase().replaceAll(' ', '-');
  final c = city == 'Remote' ? '' : '-in-${city.toLowerCase()}';
  return 'https://www.naukri.com/$slug-jobs$c?experience=3&jobAge=1&qcompanyType=1&qcompanyType=2';
}

const naukriProfileUrl = 'https://www.naukri.com/mnjuser/profile';

enum JobStatus { found, tailored, applied, interview, offer, rejected }

extension JobStatusX on JobStatus {
  String get label => switch (this) {
        JobStatus.found => 'Found',
        JobStatus.tailored => 'Ready',
        JobStatus.applied => 'Applied',
        JobStatus.interview => 'Interview',
        JobStatus.offer => 'Offer',
        JobStatus.rejected => 'Closed',
      };
}

class Job {
  Job({
    required this.id,
    required this.company,
    required this.role,
    this.location = '',
    this.url = '',
    this.fit = 0,
    this.status = JobStatus.found,
    this.notes = '',
    this.tailored = '',
    DateTime? added,
    this.updated,
  }) : added = added ?? DateTime.now();

  final String id;
  String company, role, location, url, notes, tailored;
  int fit;
  JobStatus status;
  final DateTime added;
  DateTime? updated;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'location': location,
        'url': url,
        'fit': fit,
        'status': status.name,
        'notes': notes,
        'tailored': tailored,
        'added': added.toIso8601String(),
        'updated': updated?.toIso8601String(),
      };

  factory Job.fromJson(Map<String, dynamic> j) => Job(
        id: j['id'] as String,
        company: j['company'] as String? ?? '',
        role: j['role'] as String? ?? '',
        location: j['location'] as String? ?? '',
        url: j['url'] as String? ?? '',
        fit: (j['fit'] as num?)?.toInt() ?? 0,
        status: JobStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => JobStatus.found),
        notes: j['notes'] as String? ?? '',
        tailored: j['tailored'] as String? ?? '',
        added: DateTime.tryParse(j['added'] as String? ?? ''),
        updated: DateTime.tryParse(j['updated'] as String? ?? ''),
      );
}

/// Local pipeline store (SharedPreferences JSON).
class JobStore {
  static const _k = 'jobhunt_jobs_v1', _refresh = 'jobhunt_naukri_refresh';

  static Future<List<Job>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_k);
    if (raw == null) return _seed();
    return [for (final e in jsonDecode(raw) as List) Job.fromJson(e as Map<String, dynamic>)];
  }

  static Future<void> save(List<Job> jobs) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_k, jsonEncode([for (final j in jobs) j.toJson()]));
  }

  /// Days on which the Naukri profile was refreshed (yyyy-mm-dd).
  static Future<List<String>> refreshDays() async =>
      (await SharedPreferences.getInstance()).getStringList(_refresh) ?? [];

  static Future<void> markRefreshed() async {
    final p = await SharedPreferences.getInstance();
    final d = DateTime.now().toIso8601String().substring(0, 10);
    final list = p.getStringList(_refresh) ?? [];
    if (!list.contains(d)) await p.setStringList(_refresh, [...list, d]);
  }

  static int streak(List<String> days) {
    final set = days.toSet();
    var n = 0;
    var d = DateTime.now();
    if (!set.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    while (set.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  static List<Job> _seed() {
    Job j(String c, String r, String l, int f, String n) =>
        Job(id: '$c-$r'.hashCode.toString(), company: c, role: r, location: l, fit: f, notes: n, added: DateTime(2026, 11, 28));
    return [
      j('PhonePe', 'Product Manager', 'Bengaluru', 5, 'Easy Apply'),
      j('MakeMyTrip', 'Associate Product Manager - Connect', 'Gurgaon', 5, 'Company site'),
      j('Target', 'Product Manager - Organic Social', 'Bengaluru', 5, 'Creator/content growth match'),
      j('Amazon', 'Product Manager II - Smart Commerce', 'Bengaluru', 4, 'Amazon Jobs'),
      j('Razorpay', 'Product Manager II', 'Bengaluru', 4, 'Large unicorn'),
      j('JPMorgan Chase', 'Product Associate', 'Bengaluru', 4, 'Company site'),
      j('Meta', 'Product Manager - Enterprise Solutions', 'Bengaluru', 3, 'Stretch'),
      j('Deloitte', 'Product Owner', 'Bengaluru (Hybrid)', 3, 'Easy Apply'),
    ];
  }
}

// ---- Gemini ----

const _secure = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
const _geminiKey = 'jobhunt_gemini_key';
Future<String?> readGeminiKey() => _secure.read(key: _geminiKey);
Future<void> saveGeminiKey(String k) => _secure.write(key: _geminiKey, value: k.trim());

class JobAnalysis {
  JobAnalysis(this.j);
  final Map<String, dynamic> j;
  String get company => j['company'] as String? ?? '';
  String get role => j['role'] as String? ?? '';
  String get location => j['location'] as String? ?? '';
  int get fit => (j['fit'] as num?)?.toInt() ?? 0;
  String get verdict => j['verdict'] as String? ?? '';
  bool get isIndianStartup => j['is_indian_startup'] == true;
  List<String> get strengths => [for (final s in (j['strengths'] as List? ?? [])) '$s'];
  List<String> get gaps => [for (final s in (j['gaps'] as List? ?? [])) '$s'];
  List<String> get keywords => [for (final s in (j['missing_keywords'] as List? ?? [])) '$s'];
  String get expectedCtc => j['expected_ctc'] as String? ?? '';
  String get headline => j['headline'] as String? ?? '';
  String get summary => j['summary'] as String? ?? '';
  List<String> get bullets => [for (final s in (j['bullets'] as List? ?? [])) '$s'];
  String get outreach => j['outreach'] as String? ?? '';

  String get tailoredText => [
        headline,
        '',
        summary,
        '',
        for (final b in bullets) '• $b',
      ].join('\n');
}

Future<JobAnalysis> analyzeJob(String apiKey, String jd) async {
  final prompt = '''
You are a senior tech recruiter and ATS expert. Compare the candidate with the job description.
Rules: use ONLY the candidate's real facts and numbers; never invent experience. Be honest about fit.

CANDIDATE:
$candidateProfile

JOB DESCRIPTION:
$jd

Return JSON with keys:
company, role, location,
fit (integer 1-5),
verdict (one sentence: apply or skip and why),
is_indian_startup (bool: true if an India-based startup, not a large established company),
strengths (3 strings), gaps (up to 3 strings),
missing_keywords (JD keywords to add to the resume where truthful, up to 10),
expected_ctc (market-rate ask for this company/location with one short reason; India in LPA, never below 14 LPA for PM roles),
headline (resume headline tuned to this JD),
summary (2-3 line resume summary tuned to this JD),
bullets (6 Xiaomi resume bullets reordered/reworded with JD keywords, keeping real numbers),
outreach (a 60-90 word LinkedIn note to the recruiter/hiring manager, warm and specific, no greeting placeholders other than [Name]).
''';
  final res = await http.post(
    Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent'),
    headers: {'Content-Type': 'application/json', 'x-goog-api-key': apiKey},
    body: jsonEncode({
      'contents': [
        {'parts': [{'text': prompt}]}
      ],
      'generationConfig': {'responseMimeType': 'application/json', 'temperature': 0.3},
    }),
  );
  if (res.statusCode != 200) throw Exception('Gemini error ${res.statusCode}: ${res.body}');
  final body = jsonDecode(res.body) as Map<String, dynamic>;
  final text = (((body['candidates'] as List).first as Map)['content']['parts'] as List).map((p) => p['text'] ?? '').join();
  final start = text.indexOf('{'), end = text.lastIndexOf('}');
  return JobAnalysis(jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>);
}

// ---- Cloud feed (Wallrio-Promo backend, every-2-hours hunt) ----

const _fnBase = 'https://asia-south1-wallrio-promo.cloudfunctions.net';

class FeedJob {
  FeedJob(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String;
  String get title => j['title'] as String? ?? '';
  String get company => j['company'] as String? ?? '';
  String get location => j['location'] as String? ?? '';
  String get url => j['url'] as String? ?? '';
  int get fit => (j['fit'] as num?)?.toInt() ?? 0;
  String get verdict => j['verdict'] as String? ?? '';
  String get expectedCtc => j['expectedCtc'] as String? ?? '';
  String get yearsRequired => j['yearsRequired'] as String? ?? '';
  String get status => j['status'] as String? ?? 'new';
  List<String> get keywords => [for (final k in (j['keywords'] as List? ?? [])) '$k'];
  DateTime? get foundAt => DateTime.tryParse(j['foundAt'] as String? ?? '');
}

Future<List<FeedJob>> fetchFeed(String adminKey) async {
  final res = await http.get(Uri.parse('$_fnBase/jobsFeed'), headers: {'x-admin-key': adminKey}).timeout(const Duration(seconds: 30));
  if (res.statusCode == 403) throw Exception('Admin key rejected');
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
  return [for (final e in (jsonDecode(res.body)['jobs'] as List)) FeedJob(e as Map<String, dynamic>)];
}

Future<void> decideJob(String adminKey, String id, String action) async {
  final res = await http
      .post(Uri.parse('$_fnBase/jobDecision'),
          headers: {'x-admin-key': adminKey, 'content-type': 'application/json'}, body: jsonEncode({'id': id, 'action': action}))
      .timeout(const Duration(seconds: 30));
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
}

extension FeedJobMore on FeedJob {
  String get source => j['source'] as String? ?? 'LinkedIn';
  String get note => j['note'] as String? ?? '';
  DateTime? get appliedAt => DateTime.tryParse(j['appliedAt'] as String? ?? '');
  DateTime? get decidedAt => DateTime.tryParse(j['decidedAt'] as String? ?? '');
}

class Resume {
  Resume(this.j);
  final Map<String, dynamic> j;
  String get name => j['name'] as String? ?? '';
  String get company => j['company'] as String? ?? '';
  String get role => j['role'] as String? ?? '';
  String? get url => j['url'] as String?;
  int get bytes => (j['bytes'] as num?)?.toInt() ?? 0;
  DateTime? get updatedAt => DateTime.tryParse(j['updatedAt'] as String? ?? '');
}

Future<List<Resume>> fetchResumes(String adminKey) async {
  final res = await http.get(Uri.parse('$_fnBase/resumesList'), headers: {'x-admin-key': adminKey}).timeout(const Duration(seconds: 30));
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
  return [for (final e in (jsonDecode(res.body)['resumes'] as List)) Resume(e as Map<String, dynamic>)];
}

Future<void> upsertJob(String adminKey, Map<String, dynamic> job) async {
  final res = await http
      .post(Uri.parse('$_fnBase/jobUpsert'), headers: {'x-admin-key': adminKey, 'content-type': 'application/json'}, body: jsonEncode(job))
      .timeout(const Duration(seconds: 30));
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
}

extension FeedJobAssist on FeedJob {
  String? get followUpDraft => j['followUpDraft'] as String?;
  DateTime? get nextFollowUpAt => DateTime.tryParse(j['nextFollowUpAt'] as String? ?? '');
  int get followUps => (j['followUps'] as num?)?.toInt() ?? 0;
  DateTime? get interviewAt => DateTime.tryParse(j['interviewAt'] as String? ?? '');
  String? get resumeId => j['resumeId'] as String?;
  bool get followUpDue => nextFollowUpAt != null && !nextFollowUpAt!.isAfter(DateTime.now());
}

Future<String> assistJob(String adminKey, String id, String kind, {bool refresh = false}) async {
  final res = await http
      .post(Uri.parse('$_fnBase/jobAssist'),
          headers: {'x-admin-key': adminKey, 'content-type': 'application/json'}, body: jsonEncode({'id': id, 'kind': kind, 'refresh': refresh}))
      .timeout(const Duration(seconds: 130));
  if (res.statusCode != 200) throw Exception(res.body.isEmpty ? 'Server returned ${res.statusCode}' : res.body);
  return jsonDecode(res.body)['text'] as String;
}

Future<void> setJobMeta(String adminKey, String id, Map<String, dynamic> meta) async {
  final res = await http
      .post(Uri.parse('$_fnBase/jobMeta'), headers: {'x-admin-key': adminKey, 'content-type': 'application/json'}, body: jsonEncode({'id': id, ...meta}))
      .timeout(const Duration(seconds: 30));
  if (res.statusCode != 200) throw Exception('Server returned ${res.statusCode}');
}

Future<void> uploadResumePdf(String adminKey, String name, List<int> bytes) async {
  final q = {'name': name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf', 'company': 'Uploaded', 'role': 'Your upload'};
  final res = await http
      .post(Uri.parse('$_fnBase/uploadResume').replace(queryParameters: q), headers: {'x-admin-key': adminKey, 'content-type': 'application/pdf'}, body: bytes)
      .timeout(const Duration(seconds: 60));
  if (res.statusCode != 200) throw Exception(res.body.isEmpty ? 'Server returned ${res.statusCode}' : res.body);
}
