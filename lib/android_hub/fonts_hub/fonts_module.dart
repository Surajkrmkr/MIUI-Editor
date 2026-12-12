import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../hub_ui.dart';
import '../purchase_alerts.dart';
import '../threads/api.dart' show readAdminKey;
import 'api.dart';
import 'batch_page.dart';

const fontsColor = Color(0xFF7C4DFF);
const _green = Color(0xFF12B76A), _red = Color(0xFFF04438), _amber = Color(0xFFF79009);

Color statusColor(String s) => switch (s) {
      'uploaded' || 'live' => _green,
      'failed' || 'rejected' => _red,
      _ => _amber,
    };

String niceDate(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day.toString().padLeft(2, '0')} ${m[d.month - 1]} ${d.year}';
}

String priceLabel(double p) => p == 0 ? 'Free' : '\$${p.toStringAsFixed(p == p.roundToDouble() ? 0 : 1)}';

/// Fonts Hub: every day's font batch from the FontAutopilot pipeline, with previews,
/// language-wise totals, festival collections and upload status.
class FontsModule extends StatefulWidget {
  const FontsModule({super.key});
  @override
  State<FontsModule> createState() => _FontsModuleState();
}

class _FontsModuleState extends State<FontsModule> {
  String? _key, _error;
  List<FontBatch>? _batches;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _key ??= await readAdminKey();
      if (_key == null || _key!.isEmpty) throw Exception('Open Threads once and enter the admin key first.');
      final b = await fetchBatches(_key!);
      if (mounted) setState(() => (_batches = b, _error = null));
    } catch (e) {
      if (mounted) setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    }
  }

  Widget _gate(String title, Widget Function(List<FontBatch> b, String key) build) {
    if (_error != null) {
      return HubPage(title: title, onRefresh: _load, children: [
        HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load fonts', subtitle: _error, actionLabel: 'Retry', onAction: _load),
      ]);
    }
    if (_batches == null) return HubPage(title: title, children: const [HubStatus(loading: true)]);
    return build(_batches!, _key!);
  }

  @override
  Widget build(BuildContext context) => HubShell(tabs: [
        HubTab(icon: Icons.calendar_month_outlined, selectedIcon: Icons.calendar_month_rounded, label: 'Days', page: _gate('Fonts', (b, k) => _DaysPage(batches: b, adminKey: k, onRefresh: _load))),
        HubTab(icon: Icons.translate_outlined, selectedIcon: Icons.translate_rounded, label: 'Languages', page: _gate('Languages', (b, k) => _LanguagesPage(batches: b, onRefresh: _load))),
        HubTab(icon: Icons.celebration_outlined, selectedIcon: Icons.celebration_rounded, label: 'Collections', page: _gate('Collections', (b, k) => _CollectionsPage(batches: b, adminKey: k, onRefresh: _load))),
        const HubTab(icon: Icons.notifications_none_rounded, selectedIcon: Icons.notifications_rounded, label: 'Alerts', page: _AlertsPage()),
      ]);
}

// ───────────────────────────── Days ─────────────────────────────

class _DaysPage extends StatefulWidget {
  const _DaysPage({required this.batches, required this.adminKey, required this.onRefresh});
  final List<FontBatch> batches;
  final String adminKey;
  final Future<void> Function() onRefresh;
  @override
  State<_DaysPage> createState() => _DaysPageState();
}

class _DaysPageState extends State<_DaysPage> {
  String _lang = 'All';

  @override
  Widget build(BuildContext context) {
    final all = widget.batches;
    final langs = ['All', ...{for (final b in all) b.language}];
    final shown = [for (final b in all) if (_lang == 'All' || b.language == _lang) b];
    final up = shown.fold<int>(0, (s, b) => s + b.uploaded);
    final value = shown.fold<double>(0, (s, b) => s + b.value);
    return HubPage(
      title: 'Fonts',
      subtitle: 'Daily uploads and previews',
      onRefresh: widget.onRefresh,
      children: [
        if (all.isEmpty)
          const HubStatus(icon: Icons.font_download_outlined, title: 'No batches yet', subtitle: 'The first daily run will appear here.')
        else ...[
          MetricGrid([
            StatCard(label: 'Fonts uploaded', value: '$up', icon: Icons.cloud_done_rounded),
            StatCard(label: 'Days', value: '${shown.length}', icon: Icons.calendar_today_rounded),
            StatCard(label: 'Collections', value: '${shown.where((b) => b.festival).length}', icon: Icons.celebration_rounded),
            StatCard(label: 'Price value', value: '\$${value.toStringAsFixed(1)}', icon: Icons.sell_rounded, caption: 'sum of list prices'),
          ]),
          const SizedBox(height: 18),
          ChipRow<String>(values: langs, value: _lang, label: (s) => s.replaceAll(' (Brazil)', ''), onChanged: (v) => setState(() => _lang = v)),
          SectionTitle('Day by day', subtitle: '${shown.length} batch${shown.length == 1 ? '' : 'es'}'),
          for (final b in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _DayCard(batch: b, adminKey: widget.adminKey),
            ),
        ],
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.batch, required this.adminKey});
  final FontBatch batch;
  final String adminKey;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context), muted = AppColors.mutedOf(context);
    final frac = batch.count == 0 ? 0.0 : batch.uploaded / batch.count;
    return Panel(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BatchPage(batch: batch, adminKey: adminKey))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 1.9,
          child: Image.network(mediaUrl(batch.id, 'sheet'), headers: mediaHeaders(adminKey), fit: BoxFit.cover, alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => ColoredBox(color: AppColors.pillBgOf(context), child: Icon(Icons.image_not_supported_outlined, color: muted))),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(batch.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text))),
              Text(niceDate(batch.date), style: TextStyle(fontSize: 12.5, color: muted)),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              TagPill(batch.language.replaceAll(' (Brazil)', ''), fontsColor),
              if (batch.festival) TagPill(batch.event ?? 'Festival', _amber) else const TagPill('Evergreen', Color(0xFF2E90FA)),
              for (final e in (batch.prices.entries.toList()..sort((a, b) => double.parse(a.key).compareTo(double.parse(b.key)))))
                TagPill('${priceLabel(double.parse(e.key))} × ${e.value}', muted),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(value: frac, minHeight: 7, backgroundColor: AppColors.pillBgOf(context), valueColor: AlwaysStoppedAnimation(batch.failed > 0 ? _amber : _green)),
            ),
            const SizedBox(height: 6),
            Caption('${batch.uploaded}/${batch.count} uploaded${batch.failed > 0 ? ' · ${batch.failed} failed' : ''}'),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────────── Languages ─────────────────────────────

class _LanguagesPage extends StatelessWidget {
  const _LanguagesPage({required this.batches, required this.onRefresh});
  final List<FontBatch> batches;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final byLang = <String, List<FontBatch>>{};
    for (final b in batches) {
      (byLang[b.language] ??= []).add(b);
    }
    final rows = byLang.entries.toList()..sort((a, b) => b.value.fold<int>(0, (s, x) => s + x.uploaded).compareTo(a.value.fold<int>(0, (s, x) => s + x.uploaded)));
    final most = rows.isEmpty ? 1 : rows.first.value.fold<int>(0, (s, x) => s + x.uploaded).clamp(1, 1 << 30);
    final cats = <String, int>{};
    for (final b in batches) {
      b.categories.forEach((k, v) => cats[k] = (cats[k] ?? 0) + v);
    }
    final catRows = cats.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return HubPage(title: 'Languages', subtitle: 'Uploads per language and category', onRefresh: onRefresh, children: [
      if (batches.isEmpty) const HubStatus(icon: Icons.translate_rounded, title: 'Nothing yet') else ...[
        Panel(child: Column(children: [
          for (final e in rows)
            BarRow(
              label: e.key,
              value: '${e.value.fold<int>(0, (s, x) => s + x.uploaded)}',
              hint: '${e.value.length} day${e.value.length == 1 ? '' : 's'} · last ${niceDate(e.value.first.date)}',
              fraction: e.value.fold<int>(0, (s, x) => s + x.uploaded) / most,
              color: fontsColor,
            ),
        ])),
        const SectionTitle('Categories', subtitle: 'Across every batch'),
        Panel(child: Column(children: [
          for (final e in catRows) BarRow(label: e.key, value: '${e.value}', fraction: e.value / catRows.first.value),
        ])),
      ],
    ]);
  }
}

// ───────────────────────────── Collections ─────────────────────────────

class _CollectionsPage extends StatelessWidget {
  const _CollectionsPage({required this.batches, required this.adminKey, required this.onRefresh});
  final List<FontBatch> batches;
  final String adminKey;
  final Future<void> Function() onRefresh;

  String _request(FontBatch b) =>
      'Collection promotion request: ${b.title}\nFestival: ${b.event} · Language: ${b.language} · Fonts: ${b.count}\n'
      'Please feature this collection on a separate page ahead of the festival, using the attached 1000×512 banner.';

  @override
  Widget build(BuildContext context) {
    final cols = [for (final b in batches) if (b.festival) b];
    return HubPage(title: 'Collections', subtitle: 'Festival sets with promo banners', onRefresh: onRefresh, children: [
      if (cols.isEmpty)
        const HubStatus(icon: Icons.celebration_outlined, title: 'No collections yet', subtitle: 'Festival batches of 20 fonts show up here with their 1000×512 banner.')
      else
        for (final b in cols)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Panel(
              padding: EdgeInsets.zero,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BatchPage(batch: b, adminKey: adminKey))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AspectRatio(
                  aspectRatio: 1000 / 512,
                  child: Image.network(mediaUrl(b.id, 'banner'), headers: mediaHeaders(adminKey), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => ColoredBox(color: AppColors.pillBgOf(context), child: const Icon(Icons.image_not_supported_outlined))),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
                      const SizedBox(height: 4),
                      Caption('${niceDate(b.date)} · ${b.uploaded}/${b.count} uploaded'),
                    ])),
                    IconButton(
                      tooltip: 'Copy promotion request',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _request(b)));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Promotion request copied')));
                      },
                    ),
                  ]),
                ),
              ]),
            ),
          ),
    ]);
  }
}

// ───────────────────────────── Alerts ─────────────────────────────

class _AlertsPage extends StatefulWidget {
  const _AlertsPage();
  @override
  State<_AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<_AlertsPage> {
  bool? _on;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    PurchaseAlerts.fontsEnabled().then((v) => mounted ? setState(() => _on = v) : null);
  }

  Future<void> _set(bool v) async {
    setState(() => _busy = true);
    final err = await PurchaseAlerts.setFonts(v);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err == null) _on = v;
    });
    if (err != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  @override
  Widget build(BuildContext context) => HubPage(title: 'Alerts', subtitle: 'Know when a batch lands', children: [
        Panel(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Batch notifications', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
            const SizedBox(height: 4),
            const Caption('A push with the preview after each daily upload. Only this phone.'),
          ])),
          Switch(value: _on ?? false, onChanged: (_on == null || _busy) ? null : _set),
        ])),
        const SectionTitle('How it works'),
        const Panel(child: Caption('The pipeline plans the day\'s 20 fonts, builds them, uploads them to the designer portal and reports here. No approval step: you get the preview for reference.')),
      ]);
}
