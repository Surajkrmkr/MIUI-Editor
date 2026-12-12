import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_ui.dart';
import '../threads/api.dart' show readAdminKey;
import 'data.dart';
import 'job_detail.dart';
import '../widgets_hub/render.dart';

const jobsColor = Color(0xFF0A66C2);

Future<void> _open(String? url) async {
  if (url != null && url.isNotEmpty) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Application stages, in funnel order.
const _stages = <(String, String)>[
  ('applied', 'Applied'),
  ('screening', 'Screening'),
  ('interview', 'Interview'),
  ('offer', 'Offer'),
  ('rejected', 'Rejected'),
  ('withdrawn', 'Withdrawn'),
];
const _inbox = <(String, String)>[('new', 'New'), ('saved', 'Saved'), ('approved', 'Approved'), ('skipped', 'Skipped')];

String _label(String s) => [..._inbox, ..._stages].firstWhere((e) => e.$1 == s, orElse: () => (s, s)).$2;

Color _stageColor(BuildContext c, String s) => switch (s) {
      'new' => jobsColor,
      'saved' => AppColors.warn,
      'approved' => const Color(0xFF7A5AF8),
      'applied' => const Color(0xFF2E90FA),
      'screening' || 'interview' => AppColors.warn,
      'offer' => AppColors.up,
      'rejected' => AppColors.down,
      _ => AppColors.mutedOf(c),
    };

String _ago(DateTime? d) {
  if (d == null) return '';
  final h = DateTime.now().difference(d).inHours;
  if (h < 1) return 'just now';
  if (h < 24) return '${h}h ago';
  return '${(h / 24).floor()}d ago';
}

/// Count of active applications for the hub home card.
Future<int?> jobsGlance() async {
  try {
    final key = await readAdminKey();
    if (key == null || key.isEmpty) return null;
    final jobs = await fetchFeed(key);
    return jobs.where((j) => {'applied', 'screening', 'interview', 'offer'}.contains(j.status)).length;
  } catch (_) {
    return null;
  }
}

/// Job Hunt: a full job dashboard backed by the cloud hunt (every 2 hours, 7 sources).
class JobsModule extends StatefulWidget {
  const JobsModule({super.key});
  @override
  State<JobsModule> createState() => _JobsModuleState();
}

class _JobsModuleState extends State<JobsModule> {
  String? _key, _error;
  List<FeedJob>? _jobs;
  List<Resume>? _resumes;
  List<String> _refreshDays = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _key ??= await readAdminKey();
      if (_key == null || _key!.isEmpty) throw Exception('Open Threads once and enter the admin key first.');
      final r = await Future.wait([fetchFeed(_key!), fetchResumes(_key!), JobStore.refreshDays()]);
      if (mounted) {
        setState(() {
          _jobs = r[0] as List<FeedJob>;
          _resumes = r[1] as List<Resume>;
          _refreshDays = r[2] as List<String>;
          _error = null;
        });
        HubWidgets.renderJobs(_jobs!);
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _move(FeedJob j, String action) async {
    final before = j.status;
    final to = {'approve': 'approved', 'skip': 'skipped', 'save': 'saved', 'reset': 'new'}[action] ?? action;
    setState(() => j.j['status'] = to);
    try {
      await decideJob(_key!, j.id, action);
      if (to == 'applied') j.j['appliedAt'] = DateTime.now().toIso8601String();
    } catch (e) {
      if (mounted) {
        setState(() => j.j['status'] = before);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  void _detail(FeedJob j) {
    if (_key == null) return;
    showJobDetail(context, job: j, adminKey: _key!, resumes: _resumes ?? [], onChanged: () => setState(() {}));
  }

  Widget _gate(Widget Function(List<FeedJob> jobs) build, {String title = 'Job Hunt'}) {
    if (_error != null) {
      return HubPage(title: title, onRefresh: _load, children: [
        HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load jobs', subtitle: _error, actionLabel: 'Retry', onAction: _load),
      ]);
    }
    if (_jobs == null) return HubPage(title: title, children: const [HubStatus(loading: true)]);
    return build(_jobs!);
  }

  @override
  Widget build(BuildContext context) => HubShell(tabs: [
        HubTab(
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard_rounded,
          label: 'Home',
          page: _gate((jobs) => _DashboardPage(
                jobs: jobs,
                onOpen: _detail,
                resumes: _resumes ?? [],
                refreshDays: _refreshDays,
                onRefresh: _load,
                onNaukriDone: () async {
                  await JobStore.markRefreshed();
                  await _load();
                },
              )),
        ),
        HubTab(
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox_rounded,
          label: 'Inbox',
          page: _gate((jobs) => _InboxPage(jobs: jobs, onMove: _move, onRefresh: _load, onOpen: _detail), title: 'Job inbox'),
        ),
        HubTab(
          icon: Icons.timeline_outlined,
          selectedIcon: Icons.timeline_rounded,
          label: 'Applied',
          page: _gate((jobs) => _AppliedPage(jobs: jobs, onMove: _move, onRefresh: _load, onAdd: _addManual, onOpen: _detail), title: 'Applications'),
        ),
        HubTab(
          icon: Icons.folder_outlined,
          selectedIcon: Icons.folder_rounded,
          label: 'Resources',
          page: _ResourcesPage(resumes: _resumes, error: _error, onRefresh: _load, onUpload: _upload),
        ),
        HubTab(
          icon: Icons.auto_awesome_outlined,
          selectedIcon: Icons.auto_awesome_rounded,
          label: 'Tools',
          page: _ToolsPage(adminKey: () => _key, onSaved: _load),
        ),
      ]);

  Future<void> _upload() async {
    if (_key == null) return;
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], withData: true);
    final f = r?.files.single;
    if (f == null || f.bytes == null) return;
    try {
      await uploadResumePdf(_key!, f.name, f.bytes!);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${f.name} saved to Resources')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _addManual() async {
    final r = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cardOf(context),
      builder: (_) => const _ManualJobSheet(),
    );
    if (r == null || _key == null) return;
    try {
      await upsertJob(_key!, r);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}

// ---------------- Home dashboard ----------------

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({required this.onOpen, required this.jobs, required this.resumes, required this.refreshDays, required this.onRefresh, required this.onNaukriDone});
  final List<FeedJob> jobs;
  final List<Resume> resumes;
  final List<String> refreshDays;
  final Future<void> Function() onRefresh, onNaukriDone;
  final ValueChanged<FeedJob> onOpen;

  @override
  Widget build(BuildContext context) {
    int n(Set<String> s) => jobs.where((j) => s.contains(j.status)).length;
    final applied = n({'applied', 'screening', 'interview', 'offer', 'rejected', 'withdrawn'});
    final active = n({'applied', 'screening', 'interview'});
    final funnel = [
      ('New matches', n({'new'})),
      ('Saved', n({'saved'})),
      ('Approved', n({'approved'})),
      ('Applied', applied),
      ('Screening+', n({'screening', 'interview', 'offer'})),
      ('Interview+', n({'interview', 'offer'})),
      ('Offer', n({'offer'})),
    ];
    final maxF = funnel.map((e) => e.$2).fold<int>(1, (a, b) => b > a ? b : a);
    final bySource = <String, int>{};
    for (final j in jobs) {
      bySource[j.source] = (bySource[j.source] ?? 0) + 1;
    }
    final sources = bySource.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxS = sources.isEmpty ? 1 : sources.first.value;
    final responseRate = applied == 0 ? null : (n({'screening', 'interview', 'offer'}) / applied * 100).round();
    final top = jobs.where((j) => j.status == 'new').toList()..sort((a, b) => b.fit.compareTo(a.fit));
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final refreshed = refreshDays.contains(today);

    return HubPage(
      title: 'Job Hunt',
      subtitle: 'Your job search dashboard',
      onRefresh: onRefresh,
      actions: [HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', onTap: onRefresh)],
      children: [
        MetricGrid([
          StatCard(label: 'Applied', value: '$applied', icon: Icons.send_rounded),
          StatCard(label: 'In progress', value: '$active', icon: Icons.hourglass_top_rounded),
          StatCard(label: 'Interviews', value: '${n({'interview'})}', icon: Icons.record_voice_over_outlined),
          StatCard(label: 'Offers', value: '${n({'offer'})}', icon: Icons.celebration_outlined),
          StatCard(label: 'Rejected', value: '${n({'rejected'})}', icon: Icons.block_rounded),
          StatCard(label: 'Response rate', value: responseRate == null ? '—' : '$responseRate%', icon: Icons.insights_rounded),
        ]),
        if (jobs.any((j) => j.followUpDue) || jobs.any((j) => j.interviewAt != null && j.interviewAt!.isAfter(DateTime.now()))) ...[
          const SectionTitle('Needs you'),
          for (final j in jobs.where((j) => j.interviewAt != null && j.interviewAt!.isAfter(DateTime.now())).toList()..sort((a, b) => a.interviewAt!.compareTo(b.interviewAt!))) ...[
            Panel(
              padding: const EdgeInsets.all(14),
              onTap: () => onOpen(j),
              child: Row(children: [
                const Icon(Icons.event_rounded, color: AppColors.warn),
                const SizedBox(width: 10),
                Expanded(child: Text('Interview · ${j.company}', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context)))),
                Caption('${j.interviewAt!.toLocal().day}/${j.interviewAt!.toLocal().month}'),
              ]),
            ),
            const SizedBox(height: 8),
          ],
          for (final j in jobs.where((j) => j.followUpDue)) ...[
            Panel(
              padding: const EdgeInsets.all(14),
              onTap: () => onOpen(j),
              child: Row(children: [
                const Icon(Icons.reply_rounded, color: jobsColor),
                const SizedBox(width: 10),
                Expanded(child: Text('Follow up · ${j.company}', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context)))),
                const Caption('note ready'),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SectionTitle('Pipeline', subtitle: 'How far each job has gone'),
        Panel(child: Column(children: [for (final (l, v) in funnel) BarRow(label: l, value: '$v', fraction: v / maxF, color: jobsColor)])),
        if (top.isNotEmpty) ...[
          const SectionTitle('Top new matches', subtitle: 'Review them in Inbox'),
          for (final j in top.take(3)) ...[
            Panel(
              padding: const EdgeInsets.all(14),
              onTap: () => onOpen(j),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(j.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                    Caption('${j.company} · ${j.location}'),
                  ]),
                ),
                TagPill('★' * j.fit, jobsColor),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SectionTitle('Jobs by platform', subtitle: 'Every source the hunt checks'),
        Panel(
          child: sources.isEmpty
              ? const Caption('No jobs yet. The hunt runs every 2 hours.')
              : Column(children: [for (final e in sources) BarRow(label: e.key, value: '${e.value}', fraction: e.value / maxS)]),
        ),
        const SectionTitle('Daily habit'),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(refreshed ? Icons.check_circle_rounded : Icons.bolt_rounded, color: refreshed ? AppColors.up : AppColors.warn),
              const SizedBox(width: 8),
              Expanded(
                child: Text(refreshed ? 'Naukri refreshed today' : 'Refresh your Naukri profile',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
              ),
              TagPill('${JobStore.streak(refreshDays)}-day streak', jobsColor),
            ]),
            const SizedBox(height: 6),
            const Caption('Open profile → Edit any section → Save. Keeps you at the top of recruiter searches.'),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => _open(naukriProfileUrl), child: const Text('Open Naukri'))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: refreshed ? null : onNaukriDone, child: const Text('Mark done'))),
            ]),
          ]),
        ),
        const SizedBox(height: 8),
        Caption('${resumes.length} resume${resumes.length == 1 ? '' : 's'} in Resources'),
      ],
    );
  }
}

// ---------------- Inbox ----------------

class _InboxPage extends StatefulWidget {
  const _InboxPage({required this.jobs, required this.onMove, required this.onRefresh, required this.onOpen});
  final ValueChanged<FeedJob> onOpen;
  final List<FeedJob> jobs;
  final Future<void> Function(FeedJob, String) onMove;
  final Future<void> Function() onRefresh;
  @override
  State<_InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<_InboxPage> {
  String _tab = 'new';
  String? _source;

  @override
  Widget build(BuildContext context) {
    final inTab = widget.jobs.where((j) => j.status == _tab).toList();
    final sources = {for (final j in inTab) j.source}.toList()..sort();
    final list = inTab.where((j) => _source == null || j.source == _source).toList()..sort((a, b) => b.fit.compareTo(a.fit));
    int n(String s) => widget.jobs.where((j) => j.status == s).length;
    return HubPage(
      title: 'Job inbox',
      subtitle: 'New matches every 2 hours',
      onRefresh: widget.onRefresh,
      children: [
        _Chips(items: [for (final (k, l) in _inbox) (k, '$l ${n(k)}')], selected: _tab, onSelect: (k) => setState(() => (_tab = k, _source = null))),
        if (sources.length > 1) ...[
          const SizedBox(height: 8),
          _Chips(items: [('', 'All platforms'), for (final s in sources) (s, s)], selected: _source ?? '', onSelect: (k) => setState(() => _source = k.isEmpty ? null : k)),
        ],
        if (_tab == 'approved' && list.isNotEmpty)
          const Padding(padding: EdgeInsets.only(top: 12), child: Caption('Tell Claude "apply to approved jobs" to submit these from your browser.')),
        const SizedBox(height: 10),
        if (list.isEmpty)
          const HubStatus(icon: Icons.inbox_outlined, title: 'Nothing here', subtitle: 'New matches arrive every 2 hours.')
        else
          for (final j in list) ...[
            _JobCard(job: j, actions: _actions(j), onTap: () => widget.onOpen(j)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _actions(FeedJob j) => switch (j.status) {
        'new' || 'saved' => Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => widget.onMove(j, 'skip'), child: const Text('Skip'))),
            const SizedBox(width: 8),
            if (j.status == 'new') ...[
              Expanded(child: OutlinedButton.icon(onPressed: () => widget.onMove(j, 'save'), icon: const Icon(Icons.bookmark_add_outlined, size: 18), label: const Text('Later'))),
              const SizedBox(width: 8),
            ],
            Expanded(child: FilledButton(onPressed: () => widget.onMove(j, 'approve'), child: const Text('Approve'))),
          ]),
        'approved' => Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => widget.onMove(j, 'reset'), child: const Text('Undo'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton(onPressed: () => widget.onMove(j, 'applied'), child: const Text('Mark applied'))),
          ]),
        _ => Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => widget.onMove(j, 'reset'), child: const Text('Move back to New'))),
      };
}

// ---------------- Applied (tracker) ----------------

class _AppliedPage extends StatefulWidget {
  const _AppliedPage({required this.jobs, required this.onMove, required this.onRefresh, required this.onAdd, required this.onOpen});
  final ValueChanged<FeedJob> onOpen;
  final List<FeedJob> jobs;
  final Future<void> Function(FeedJob, String) onMove;
  final Future<void> Function() onRefresh;
  final VoidCallback onAdd;
  @override
  State<_AppliedPage> createState() => _AppliedPageState();
}

class _AppliedPageState extends State<_AppliedPage> {
  String? _stage;

  @override
  Widget build(BuildContext context) {
    final stageKeys = {for (final s in _stages) s.$1};
    final all = widget.jobs.where((j) => stageKeys.contains(j.status)).toList()
      ..sort((a, b) => (b.appliedAt ?? b.decidedAt ?? DateTime(2000)).compareTo(a.appliedAt ?? a.decidedAt ?? DateTime(2000)));
    final list = all.where((j) => _stage == null || j.status == _stage).toList();
    int n(String s) => all.where((j) => j.status == s).length;
    return HubPage(
      title: 'Applications',
      subtitle: '${all.length} total · ${n('rejected')} rejected',
      onRefresh: widget.onRefresh,
      actions: [HeaderButton(icon: Icons.add_rounded, tooltip: 'Add application', onTap: widget.onAdd)],
      children: [
        _Chips(items: [('', 'All ${all.length}'), for (final (k, l) in _stages) (k, '$l ${n(k)}')], selected: _stage ?? '', onSelect: (k) => setState(() => _stage = k.isEmpty ? null : k)),
        const SizedBox(height: 10),
        if (list.isEmpty)
          const HubStatus(icon: Icons.timeline_rounded, title: 'No applications here', subtitle: 'Approved jobs move here once applied.')
        else
          for (final j in list) ...[
            _JobCard(
              job: j,
              showStage: true,
              onTap: () => widget.onOpen(j),
              actions: Row(children: [
                Caption(j.appliedAt != null ? 'Applied ${_ago(j.appliedAt)}' : ''),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (s) => widget.onMove(j, s),
                  itemBuilder: (_) => [for (final (k, l) in _stages) if (k != j.status) PopupMenuItem(value: k, child: Text('Move to $l'))],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Update stage', style: TextStyle(color: jobsColor, fontWeight: FontWeight.w600)),
                      const Icon(Icons.arrow_drop_down_rounded, color: jobsColor),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

// ---------------- Resources ----------------

class _ResourcesPage extends StatelessWidget {
  const _ResourcesPage({required this.resumes, required this.error, required this.onRefresh, required this.onUpload});
  final VoidCallback onUpload;
  final List<Resume>? resumes;
  final String? error;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => HubPage(
        title: 'Resources',
        subtitle: 'Resumes and job-search links',
        onRefresh: onRefresh,
        actions: [HeaderButton(icon: Icons.upload_file_rounded, tooltip: 'Upload your resume (PDF)', onTap: onUpload)],
        children: [
          const SectionTitle('Resumes', subtitle: 'One-page PDFs, tailored per job'),
          if (resumes == null)
            HubStatus(loading: error == null, title: error ?? '')
          else if (resumes!.isEmpty)
            const HubStatus(icon: Icons.description_outlined, title: 'No resumes yet', subtitle: 'Tailored resumes appear here as Claude creates them.')
          else
            for (final r in resumes!) ...[
              Panel(
                padding: const EdgeInsets.all(14),
                onTap: () => _open(r.url),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 48,
                    decoration: BoxDecoration(color: AppColors.down.withValues(alpha: .12), borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: Text('PDF', style: TextStyle(color: AppColors.down, fontWeight: FontWeight.w800, fontSize: 11)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                      Caption([if (r.role.isNotEmpty) r.role, if (r.company.isNotEmpty && r.company != 'Master') r.company, '${(r.bytes / 1024).round()} KB', _ago(r.updatedAt)].join(' · ')),
                    ]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.link_rounded, size: 20),
                    tooltip: 'Copy link',
                    onPressed: r.url == null ? null : () => Clipboard.setData(ClipboardData(text: r.url!)),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
            ],
          const SectionTitle('Quick links'),
          for (final (label, url, icon) in [
            ('Naukri profile', naukriProfileUrl, Icons.person_outline_rounded),
            ('LinkedIn applied jobs', 'https://www.linkedin.com/my-items/saved-jobs/?cardType=APPLIED', Icons.work_history_outlined),
            ('Hirist', 'https://www.hirist.tech/', Icons.travel_explore_rounded),
            ('Singapore Gov jobs (MyCareersFuture)', 'https://www.mycareersfuture.gov.sg/search?search=product%20manager', Icons.public_rounded),
            ('Germany Gov jobs (Bundesagentur)', 'https://www.arbeitsagentur.de/jobsuche/suche?was=Product%20Manager', Icons.public_rounded),
            ('Japan Dev', 'https://japan-dev.com/jobs', Icons.public_rounded),
          ]) ...[
            Panel(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              onTap: () => _open(url),
              child: Row(children: [
                Icon(icon, color: jobsColor),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textOf(context)))),
                const Icon(Icons.open_in_new_rounded, size: 18),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
}

// ---------------- Tools: search shortcuts + JD match ----------------

class _ToolsPage extends StatefulWidget {
  const _ToolsPage({required this.adminKey, required this.onSaved});
  final String? Function() adminKey;
  final Future<void> Function() onSaved;
  @override
  State<_ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<_ToolsPage> {
  String _role = targetRoles.first;

  @override
  Widget build(BuildContext context) => HubPage(
        title: 'Tools',
        subtitle: 'Search and AI job matching',
        children: [
          Panel(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: _MatchPage(adminKey: widget.adminKey, onSaved: widget.onSaved)))),
            child: Row(children: [
              const Icon(Icons.auto_awesome_rounded, color: jobsColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Match a job description', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                  const Caption('Fit score, gaps, tailored bullets and a recruiter note'),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded),
            ]),
          ),
          const SectionTitle('Search now'),
          _Chips(items: [for (final r in targetRoles) (r, r)], selected: _role, onSelect: (r) => setState(() => _role = r)),
          const SizedBox(height: 10),
          for (final loc in targetLocations) ...[
            Panel(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(children: [
                Expanded(child: Text(loc.$1, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context)))),
                TextButton(onPressed: () => _open('${linkedInUrl(_role, loc)}&f_CS=D%2CE%2CF%2CG%2CH%2CI'), child: const Text('LinkedIn')),
                if (!{'Dubai', 'Singapore', 'Berlin', 'Netherlands'}.contains(loc.$1))
                  TextButton(onPressed: () => _open(naukriUrl(_role, loc.$1)), child: const Text('Naukri')),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
}

class _MatchPage extends StatefulWidget {
  const _MatchPage({required this.adminKey, required this.onSaved});
  final String? Function() adminKey;
  final Future<void> Function() onSaved;
  @override
  State<_MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<_MatchPage> {
  final _jd = TextEditingController();
  final _url = TextEditingController();
  JobAnalysis? _a;
  String? _error;
  bool _busy = false;

  Future<String?> _askKey() {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Gemini API key'),
        content: TextField(controller: c, obscureText: true, decoration: const InputDecoration(hintText: 'Paste key from aistudio.google.com')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Save')),
        ],
      ),
    );
  }

  Future<void> _run() async {
    var key = await readGeminiKey();
    if (key == null || key.isEmpty) {
      key = await _askKey();
      if (key == null || key.isEmpty) return;
      await saveGeminiKey(key);
    }
    setState(() => (_busy = true, _error = null));
    try {
      final a = await analyzeJob(key, _jd.text);
      setState(() => _a = a);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final a = _a!, key = widget.adminKey();
    if (key == null) return;
    try {
      await upsertJob(key, {
        'title': a.role,
        'company': a.company,
        'location': a.location,
        'url': _url.text.trim(),
        'source': 'Manual (Match)',
        'status': 'saved',
        'fit': a.fit.clamp(1, 5),
        'verdict': a.verdict,
        'expectedCtc': a.expectedCtc,
      });
      await widget.onSaved();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved for later in Inbox')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _a;
    return HubPage(
      title: 'Match & tailor',
      subtitle: 'Paste a job description',
      children: [
        TextField(controller: _url, decoration: const InputDecoration(labelText: 'Job link (optional)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
          controller: _jd,
          minLines: 6,
          maxLines: 12,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Job description', border: OutlineInputBorder(), alignLabelWithHint: true),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy || _jd.text.trim().length < 80 ? null : _run,
          icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome_rounded),
          label: Text(_busy ? 'Analyzing…' : 'Analyze fit'),
        ),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: TextStyle(color: AppColors.down))),
        if (a != null) ...[
          SectionTitle('${a.role} · ${a.company}', subtitle: a.location),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                TagPill('Fit ${'★' * a.fit.clamp(0, 5)}', jobsColor),
                const SizedBox(width: 6),
                if (a.isIndianStartup) TagPill('Indian startup', AppColors.down),
              ]),
              const SizedBox(height: 8),
              Text(a.verdict, style: TextStyle(color: AppColors.textOf(context))),
              const SizedBox(height: 6),
              Caption('Expected CTC: ${a.expectedCtc}'),
            ]),
          ),
          if (a.keywords.isNotEmpty) ...[
            const SectionTitle('Keywords to add'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final k in a.keywords) TagPill(k, jobsColor)]),
          ],
          for (final (t, body) in [('Tailored resume', a.tailoredText), ('Recruiter message', a.outreach)]) ...[
            SectionTitle(t,
                trailing: IconButton(icon: const Icon(Icons.copy_rounded, size: 20), onPressed: () => Clipboard.setData(ClipboardData(text: body)))),
            Panel(child: SelectableText(body, style: TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textOf(context)))),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.bookmark_add_rounded), label: const Text('Save for later')),
        ],
      ],
    );
  }
}

// ---------------- Shared widgets ----------------

class _Chips extends StatelessWidget {
  const _Chips({required this.items, required this.selected, required this.onSelect});
  final List<(String, String)> items;
  final String selected;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (k, l) in items)
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(l), selected: selected == k, onSelected: (_) => onSelect(k))),
        ]),
      );
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.actions, this.showStage = false, this.onTap});
  final VoidCallback? onTap;
  final FeedJob job;
  final Widget actions;
  final bool showStage;
  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(job.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                const SizedBox(height: 3),
                Text([if (job.company.isNotEmpty) job.company, if (job.location.isNotEmpty) job.location].join(' · '),
                    style: TextStyle(fontSize: 13, color: AppColors.mutedOf(context))),
              ]),
            ),
            if (job.url.isNotEmpty) IconButton(icon: const Icon(Icons.open_in_new_rounded, size: 20), onPressed: () => _open(job.url)),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (showStage) TagPill(_label(job.status), _stageColor(context, job.status)),
            if (job.followUpDue) const TagPill('Follow up due', AppColors.warn),
            if (job.interviewAt != null) TagPill('Interview ${job.interviewAt!.toLocal().day}/${job.interviewAt!.toLocal().month}', AppColors.up),
            if (job.fit > 0) TagPill('★' * job.fit, jobsColor),
            TagPill(job.source, AppColors.mutedOf(context)),
            if (job.yearsRequired.isNotEmpty) TagPill(job.yearsRequired, AppColors.mutedOf(context)),
            if (job.expectedCtc.isNotEmpty) TagPill('Ask ${job.expectedCtc}', AppColors.up),
          ]),
          if (job.verdict.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(job.verdict, style: TextStyle(fontSize: 13.5, color: AppColors.textOf(context))),
          ],
          if (job.source == 'LinkedIn saved post' && job.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(job.note, maxLines: 6, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.mutedOf(context))),
          ],
          if (!showStage && job.foundAt != null) ...[const SizedBox(height: 4), Caption('Found ${_ago(job.foundAt)}')],
          const SizedBox(height: 10),
          actions,
        ]),
      );
}

class _ManualJobSheet extends StatefulWidget {
  const _ManualJobSheet();
  @override
  State<_ManualJobSheet> createState() => _ManualJobSheetState();
}

class _ManualJobSheetState extends State<_ManualJobSheet> {
  final _company = TextEditingController(), _role = TextEditingController(), _loc = TextEditingController(), _url = TextEditingController();
  String _status = 'applied';

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(controller: c, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Add application', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
          const SizedBox(height: 12),
          field(_company, 'Company'),
          field(_role, 'Role'),
          field(_loc, 'Location'),
          field(_url, 'Job link'),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final (k, l) in _stages) ChoiceChip(label: Text(l), selected: _status == k, onSelected: (_) => setState(() => _status = k)),
          ]),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              if (_company.text.trim().isEmpty || _role.text.trim().isEmpty) return;
              Navigator.pop(context, {
                'company': _company.text.trim(),
                'title': _role.text.trim(),
                'location': _loc.text.trim(),
                'url': _url.text.trim(),
                'status': _status,
                'source': 'Manual',
              });
            },
            child: const Text('Save'),
          ),
        ]),
      ),
    );
  }
}
