import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_ui.dart';
import 'data.dart';

const _blue = Color(0xFF0A66C2);

Future<void> _launch(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Full job sheet: follow-ups, resume used, interview + calendar, AI prep/outreach/salary/referral.
Future<void> showJobDetail(BuildContext context, {required FeedJob job, required String adminKey, required List<Resume> resumes, required VoidCallback onChanged}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cardOf(context),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .85,
        maxChildSize: .95,
        builder: (_, scroll) => _JobDetail(job: job, adminKey: adminKey, resumes: resumes, onChanged: onChanged, scroll: scroll),
      ),
    );

class _JobDetail extends StatefulWidget {
  const _JobDetail({required this.job, required this.adminKey, required this.resumes, required this.onChanged, required this.scroll});
  final FeedJob job;
  final String adminKey;
  final List<Resume> resumes;
  final VoidCallback onChanged;
  final ScrollController scroll;
  @override
  State<_JobDetail> createState() => _JobDetailState();
}

class _JobDetailState extends State<_JobDetail> {
  final _texts = <String, String>{};
  final _busy = <String>{};

  FeedJob get j => widget.job;

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _assist(String kind, {bool refresh = false}) async {
    setState(() => _busy.add(kind));
    try {
      final t = await assistJob(widget.adminKey, j.id, kind, refresh: refresh);
      if (mounted) setState(() => _texts[kind] = t);
    } catch (e) {
      _toast('$e');
    } finally {
      if (mounted) setState(() => _busy.remove(kind));
    }
  }

  Future<void> _followedUp() async {
    try {
      await decideJob(widget.adminKey, j.id, 'followed_up');
      j.j['followUps'] = j.followUps + 1;
      j.j['nextFollowUpAt'] = j.followUps < 2 ? DateTime.now().add(const Duration(days: 7)).toIso8601String() : null;
      setState(() {});
      widget.onChanged();
    } catch (e) {
      _toast('$e');
    }
  }

  Future<void> _pickInterview() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, firstDate: now.subtract(const Duration(days: 1)), lastDate: now.add(const Duration(days: 120)), initialDate: j.interviewAt ?? now);
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 11, minute: 0));
    if (t == null) return;
    final at = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    try {
      await setJobMeta(widget.adminKey, j.id, {'interviewAt': at.toUtc().toIso8601String()});
      j.j['interviewAt'] = at.toIso8601String();
      if (j.status != 'interview') {
        await decideJob(widget.adminKey, j.id, 'interview');
        j.j['status'] = 'interview';
      }
      setState(() {});
      widget.onChanged();
      _addToCalendar(at);
    } catch (e) {
      _toast('$e');
    }
  }

  void _addToCalendar(DateTime at) {
    String f(DateTime x) => DateFormat("yyyyMMdd'T'HHmmss'Z'").format(x.toUtc());
    final q = {
      'action': 'TEMPLATE',
      'text': 'Interview: ${j.title} — ${j.company}',
      'dates': '${f(at)}/${f(at.add(const Duration(hours: 1)))}',
      'details': 'Job: ${j.url}\nPrep pack: Job Hunt app → Applied → ${j.company}',
    };
    _launch(Uri.https('calendar.google.com', '/calendar/render', q).toString());
  }

  Future<void> _setResume(String id) async {
    try {
      await setJobMeta(widget.adminKey, j.id, {'resumeId': id});
      j.j['resumeId'] = id;
      setState(() {});
      widget.onChanged();
    } catch (e) {
      _toast('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final resume = widget.resumes.where((r) => r.j['id'] == j.resumeId).firstOrNull;
    final peopleSearch = Uri.https('www.linkedin.com', '/search/results/people/', {
      'keywords': j.company,
      'network': '["F","S"]',
    }).toString();
    return ListView(controller: widget.scroll, padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
      Text(j.title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: text)),
      const SizedBox(height: 4),
      Caption([j.company, j.location, j.source].where((s) => s.isNotEmpty).join(' · ')),
      const SizedBox(height: 10),
      Wrap(spacing: 6, runSpacing: 6, children: [
        TagPill(j.status, _blue),
        if (j.fit > 0) TagPill('★' * j.fit, _blue),
        if (j.expectedCtc.isNotEmpty) TagPill('Ask ${j.expectedCtc}', AppColors.up),
      ]),
      if (j.verdict.isNotEmpty) ...[const SizedBox(height: 8), Text(j.verdict, style: TextStyle(color: text))],
      const SizedBox(height: 10),
      Row(children: [
        if (j.url.isNotEmpty) Expanded(child: OutlinedButton.icon(onPressed: () => _launch(j.url), icon: const Icon(Icons.open_in_new_rounded, size: 18), label: const Text('Job post'))),
        if (j.url.isNotEmpty) const SizedBox(width: 8),
        Expanded(child: OutlinedButton.icon(onPressed: () => _launch(peopleSearch), icon: const Icon(Icons.people_alt_outlined, size: 18), label: const Text('Find referrals'))),
      ]),

      // Follow-up
      if ({'applied', 'screening'}.contains(j.status)) ...[
        SectionTitle('Follow-up', subtitle: j.followUps >= 2 ? 'Followed up twice — let it rest' : j.nextFollowUpAt == null ? null : j.followUpDue ? 'Due now' : 'Next on ${DateFormat('d MMM').format(j.nextFollowUpAt!)}'),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SelectableText(j.followUpDraft ?? 'A ready follow-up note appears here 7 days after you apply.', style: TextStyle(fontSize: 13.5, height: 1.4, color: text)),
            const SizedBox(height: 10),
            Row(children: [
              if (j.followUpDraft != null)
                Expanded(child: OutlinedButton(onPressed: () => Clipboard.setData(ClipboardData(text: j.followUpDraft!)), child: const Text('Copy note'))),
              if (j.followUpDraft != null) const SizedBox(width: 8),
              Expanded(child: FilledButton(onPressed: j.followUps >= 2 ? null : _followedUp, child: Text('Followed up (${j.followUps}/2)'))),
            ]),
          ]),
        ),
      ],

      // Resume used
      SectionTitle('Resume used', subtitle: resume == null ? 'Link the PDF you sent' : resume.name),
      Panel(
        padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
        child: Row(children: [
          Expanded(
            child: DropdownButton<String>(
              isExpanded: true,
              underline: const SizedBox.shrink(),
              value: resume?.j['id'] as String?,
              hint: const Text('Choose resume'),
              items: [for (final r in widget.resumes) DropdownMenuItem(value: r.j['id'] as String, child: Text(r.name, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => v == null ? null : _setResume(v),
            ),
          ),
          if (resume?.url != null) IconButton(icon: const Icon(Icons.picture_as_pdf_outlined), onPressed: () => _launch(resume!.url!)),
        ]),
      ),

      // Interview
      SectionTitle('Interview', subtitle: j.interviewAt == null ? 'Set a time to get a calendar event' : DateFormat('EEE d MMM, h:mm a').format(j.interviewAt!.toLocal())),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: _pickInterview, icon: const Icon(Icons.event_rounded, size: 18), label: Text(j.interviewAt == null ? 'Schedule' : 'Change'))),
        if (j.interviewAt != null) ...[
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _addToCalendar(j.interviewAt!.toLocal()), icon: const Icon(Icons.calendar_month_rounded, size: 18), label: const Text('Add to Calendar'))),
        ],
      ]),

      // AI help
      const SectionTitle('AI help', subtitle: 'Generated from your real profile'),
      for (final (kind, label, icon) in [
        ('prep', 'Interview prep pack', Icons.school_outlined),
        ('outreach', 'Recruiter & hiring manager notes', Icons.mail_outline_rounded),
        ('referral', 'Referral request', Icons.handshake_outlined),
        ('salary', 'Salary & negotiation', Icons.currency_rupee_rounded),
      ]) ...[
        Panel(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(icon, color: _blue),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: text))),
              if (_busy.contains(kind))
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              else if (_texts[kind] == null)
                TextButton(onPressed: () => _assist(kind), child: const Text('Generate'))
              else ...[
                IconButton(icon: const Icon(Icons.copy_rounded, size: 18), onPressed: () => Clipboard.setData(ClipboardData(text: _texts[kind]!))),
                IconButton(icon: const Icon(Icons.refresh_rounded, size: 18), onPressed: () => _assist(kind, refresh: true)),
              ],
            ]),
            if (_texts[kind] != null) ...[
              const SizedBox(height: 8),
              SelectableText(_texts[kind]!, style: TextStyle(fontSize: 13.5, height: 1.45, color: text)),
            ],
          ]),
        ),
        const SizedBox(height: 8),
      ],
    ]);
  }
}
