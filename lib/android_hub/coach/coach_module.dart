import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_ui.dart';
import '../threads/api.dart' show readAdminKey;
import 'api.dart';
import 'stats_page.dart';
import 'today_page.dart';
import '../widgets_hub/render.dart';

const coachColor = Color(0xFFF04438);

Future<void> _open(String? url) async {
  if (url != null && url.isNotEmpty) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}


/// Coach: daily planner with streaks and penalties, learning feed, and English speaking practice.
class CoachModule extends StatefulWidget {
  const CoachModule({super.key});
  @override
  State<CoachModule> createState() => _CoachModuleState();
}

class _CoachModuleState extends State<CoachModule> {
  String? _key, _error;
  CoachData? _d;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _key ??= await readAdminKey();
      if (_key == null || _key!.isEmpty) throw Exception('Open Threads once and enter the admin key first.');
      final d = await fetchCoach(_key!);
      if (mounted) setState(() => (_d = d, _error = null));
      HubWidgets.renderCoach(d);
    } catch (e) {
      if (mounted) setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _log(Map<String, dynamic> body) async {
    try {
      await coachLog(_key!, body);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _gate(String title, Widget Function(CoachData d) build) {
    if (_error != null) {
      return HubPage(title: title, onRefresh: _load, children: [
        HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load coach', subtitle: _error, actionLabel: 'Retry', onAction: _load),
      ]);
    }
    if (_d == null) return HubPage(title: title, children: const [HubStatus(loading: true)]);
    return build(_d!);
  }

  @override
  Widget build(BuildContext context) => HubShell(tabs: [
        HubTab(icon: Icons.today_outlined, selectedIcon: Icons.today_rounded, label: 'Today', page: _gate('Today', (d) => TodayPage(d: d, onLog: _log, onRefresh: _load))),
        HubTab(icon: Icons.insights_outlined, selectedIcon: Icons.insights_rounded, label: 'Stats', page: _gate('Stats', (d) => StatsPage(d: d, onLog: _log, onRefresh: _load))),
        HubTab(icon: Icons.auto_stories_outlined, selectedIcon: Icons.auto_stories_rounded, label: 'Learn', page: _gate('Learn', (d) => _LearnPage(d: d, adminKey: _key!, onRefresh: _load))),
        HubTab(
          icon: Icons.record_voice_over_outlined,
          selectedIcon: Icons.record_voice_over_rounded,
          label: 'Speak',
          page: _gate('Speak', (d) => _SpeakPage(d: d, adminKey: _key!, onDone: _load)),
        ),
      ]);
}

String _steps(dynamic how) => how is List ? [for (final (i, s) in how.indexed) '${i + 1}. $s'].join('\n') : '$how';

// ---------------- Learn ----------------

class _LearnPage extends StatefulWidget {
  const _LearnPage({required this.d, required this.adminKey, required this.onRefresh});
  final CoachData d;
  final String adminKey;
  final Future<void> Function() onRefresh;
  @override
  State<_LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<_LearnPage> {
  String _type = 'all';

  Future<void> _save(Map<String, dynamic> body) async {
    try {
      await learnSave(widget.adminKey, body);
      await widget.onRefresh();
      if (mounted && body['remove'] != true) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to Learn → Saved')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _addLink() async {
    final url = TextEditingController(), title = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Save an article or video'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Link (YouTube, article…)')),
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Title (optional)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && url.text.trim().isNotEmpty) {
      await _save({'url': url.text.trim(), 'title': title.text.trim()});
      setState(() => _type = 'saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final savedUrls = {for (final x in widget.d.saved) x['url']};
    final items = (_type == 'saved' ? widget.d.saved : widget.d.learn.where((i) => _type == 'all' || i['type'] == _type || i['tag'] == _type)).toList();
    final take = widget.d.digest?['takeaways'];
    return HubPage(
      title: 'Learn',
      subtitle: 'AI & product — refreshed every morning',
      onRefresh: widget.onRefresh,
      actions: [HeaderButton(icon: Icons.add_link_rounded, tooltip: 'Save a link', onTap: _addLink)],
      children: [
        if (take is List && take.isNotEmpty && _type != 'saved') ...[
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('What matters today', style: TextStyle(fontWeight: FontWeight.w700, color: text)),
              const SizedBox(height: 6),
              for (final t in take) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text('• $t', style: TextStyle(height: 1.4, color: text))),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final (k, l) in [('all', 'All'), ('saved', 'Saved ${widget.d.saved.length}'), ('video', 'Videos'), ('article', 'Articles'), ('AI', 'AI'), ('Product', 'Product')])
              Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(l), selected: _type == k, onSelected: (_) => setState(() => _type = k))),
          ]),
        ),
        const SizedBox(height: 10),
        for (final i in items) ...[
          Panel(
            padding: EdgeInsets.zero,
            onTap: () => _open(i['url'] as String?),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (i['thumb'] != null)
                AspectRatio(aspectRatio: 16 / 9, child: Image.network('${i['thumb']}', fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    TagPill(i['type'] == 'video' ? '▶ Video' : 'Article', i['type'] == 'video' ? coachColor : const Color(0xFF2E90FA)),
                    const SizedBox(width: 6),
                    Expanded(child: Caption('${i['source']}')),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: savedUrls.contains(i['url']) ? 'Remove from saved' : 'Save',
                      icon: Icon(savedUrls.contains(i['url']) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 20),
                      onPressed: () => _save({'url': i['url'], 'title': i['title'], 'type': i['type'], if (savedUrls.contains(i['url'])) 'remove': true}),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text('${i['title']}', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: text)),
                  if ((i['summary'] as String? ?? '').isNotEmpty) ...[const SizedBox(height: 4), Text('${i['summary']}', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.mutedOf(context)))],
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

// ---------------- Speak: English practice ----------------

class _SpeakPage extends StatefulWidget {
  const _SpeakPage({required this.d, required this.adminKey, required this.onDone});
  final CoachData d;
  final String adminKey;
  final Future<void> Function() onDone;
  @override
  State<_SpeakPage> createState() => _SpeakPageState();
}

class _SpeakPageState extends State<_SpeakPage> {
  final _answer = TextEditingController();
  late String _prompt = '${widget.d.digest?['speaking']?['prompt'] ?? 'Tell me about yourself.'}';
  Map<String, dynamic>? _fb;
  bool _busy = false;
  String? _error;

  static const _practice = [
    'Tell me about yourself.',
    'What is your biggest achievement as a product manager?',
    'Why are you looking for a change?',
    'How would you improve retention for a streaming app?',
    'Tell me about a time an experiment failed.',
    'How do you prioritise features?',
    'What metrics would you track for an ads product?',
  ];

  Future<void> _submit() async {
    setState(() => (_busy = true, _error = null));
    try {
      final fb = await coachSpeak(widget.adminKey, _prompt, _answer.text);
      setState(() => _fb = fb);
      widget.onDone();
    } catch (e) {
      setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final sp = widget.d.digest?['speaking'] as Map<String, dynamic>?;
    final fb = _fb;
    return HubPage(
      title: 'Speak',
      subtitle: 'Daily English speaking drill',
      children: [
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Caption('TODAY\'S QUESTION'),
            const SizedBox(height: 4),
            Text(_prompt, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text)),
            if (sp != null && _prompt == sp['prompt']) ...[
              const SizedBox(height: 10),
              const Caption('Structure your answer'),
              Text(_steps(sp['structure']), style: TextStyle(height: 1.45, color: text)),
            ],
          ]),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            if (sp != null) Padding(padding: const EdgeInsets.only(right: 8), child: ActionChip(label: const Text('Today'), onPressed: () => setState(() => _prompt = '${sp['prompt']}'))),
            for (final q in _practice) Padding(padding: const EdgeInsets.only(right: 8), child: ActionChip(label: Text(q, overflow: TextOverflow.ellipsis), onPressed: () => setState(() => _prompt = q))),
          ]),
        ),
        if (sp?['phrases'] is List) ...[
          const SectionTitle('Phrases to use'),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final p in sp!['phrases']) TagPill('$p', const Color(0xFF7A5AF8))]),
        ],
        if (sp?['words'] is List) ...[
          const SectionTitle('Power words'),
          Panel(child: Text([for (final w in sp!['words']) '• $w'].join('\n'), style: TextStyle(height: 1.5, color: text))),
        ],
        const SectionTitle('Your answer', subtitle: 'Tap the 🎤 on your keyboard and speak for 1–2 minutes'),
        TextField(
          controller: _answer,
          minLines: 5,
          maxLines: 12,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Speak using your keyboard mic. Don\'t stop to fix mistakes — just keep talking.'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: coachColor),
          onPressed: _busy || _answer.text.trim().length < 20 ? null : _submit,
          icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.graphic_eq_rounded),
          label: Text(_busy ? 'Coach is listening…' : 'Get feedback'),
        ),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: TextStyle(color: AppColors.down))),
        if (fb != null) ...[
          SectionTitle('Score ${fb['score']}/10', subtitle: 'Read the better version out loud 3 times'),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SelectableText('${fb['better']}', style: TextStyle(fontSize: 15, height: 1.5, color: text)),
              Align(alignment: Alignment.centerRight, child: IconButton(icon: const Icon(Icons.copy_rounded, size: 18), onPressed: () => Clipboard.setData(ClipboardData(text: '${fb['better']}')))),
            ]),
          ),
          if (fb['fixes'] is List && (fb['fixes'] as List).isNotEmpty) ...[
            const SectionTitle('Fix these'),
            for (final f in fb['fixes']) ...[
              Panel(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('✗ ${f['said']}', style: TextStyle(color: AppColors.down, decoration: TextDecoration.lineThrough)),
                  Text('✓ ${f['say']}', style: const TextStyle(color: AppColors.up, fontWeight: FontWeight.w600)),
                  Caption('${f['why']}'),
                ]),
              ),
              const SizedBox(height: 6),
            ],
          ],
          if (fb['fillers'] is List) ...[
            const SectionTitle('When you get stuck, say…'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final p in fb['fillers']) TagPill('$p', const Color(0xFF2E90FA))]),
          ],
          const SectionTitle('Confidence tip'),
          Panel(child: Text('${fb['confidence_tip']}', style: TextStyle(color: text))),
          if (fb['next'] != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() {
                _prompt = '${fb['next']}';
                _answer.clear();
                _fb = null;
              }),
              icon: const Icon(Icons.skip_next_rounded),
              label: Text('Next: ${fb['next']}', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ],
      ],
    );
  }
}

