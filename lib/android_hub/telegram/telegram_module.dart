import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../threads/api.dart' show AuthError, clearAdminKey, readAdminKey, saveAdminKey;
import 'api.dart';

const _telegramBlue = Color(0xFF26A5E4);

/// Telegram mark on its brand colour, matching the hub's other module tiles.
class _TelegramTile extends StatelessWidget {
  const _TelegramTile({this.size = 50});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: _telegramBlue, borderRadius: BorderRadius.circular(size * .3)),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          'assets/hub_icons/telegram.svg',
          width: size * .5,
          height: size * .5,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      );
}

Future<void> _openUrl(String? url) async {
  if (url != null) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Last loaded data, kept so re-opening the module shows it instantly.
TelegramQueue? _lastQueue;
TelegramStats? _lastStats;

/// Subscriber count for the hub home card; null when locked or offline.
Future<int?> telegramGlance() async {
  try {
    final key = await readAdminKey();
    if (key == null || key.isEmpty) return null;
    final q = await fetchTelegramQueue(key);
    _lastQueue = q;
    return q.subscribers;
  } catch (_) {
    return null;
  }
}

Color _statusColor(BuildContext c, String status) => switch (status) {
      'published' => AppColors.up,
      'scheduled' => _telegramBlue,
      'needs_review' || 'failed' || 'invalid' => AppColors.down,
      'expired' => AppColors.warn,
      _ => AppColors.mutedOf(c),
    };

String _statusLabel(String status) => switch (status) {
      'needs_review' => 'Needs review',
      'scheduled' => 'Scheduled',
      'published' => 'Published',
      'failed' => 'Failed',
      'invalid' => 'Invalid',
      'expired' => 'Expired',
      'cancelled' => 'Cancelled',
      _ => status,
    };

/// Entry point used by the Android hub. It shares the admin key with Threads.
class TelegramModule extends StatefulWidget {
  const TelegramModule({super.key});
  @override
  State<TelegramModule> createState() => _TelegramModuleState();
}

class _TelegramModuleState extends State<TelegramModule> {
  String? _key;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    readAdminKey().then((k) {
      if (mounted) {
        setState(() {
          _key = k;
          _loaded = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_key == null || _key!.isEmpty) return _KeyScreen(onSaved: (k) => setState(() => _key = k));
    return _Console(
      adminKey: _key!,
      onSignOut: () async {
        await clearAdminKey();
        _lastQueue = null;
        if (mounted) setState(() => _key = null);
      },
    );
  }
}

class _KeyScreen extends StatefulWidget {
  final ValueChanged<String> onSaved;
  const _KeyScreen({required this.onSaved});
  @override
  State<_KeyScreen> createState() => _KeyScreenState();
}

class _KeyScreenState extends State<_KeyScreen> {
  final _c = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final k = _c.text.trim();
    if (k.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await fetchTelegramQueue(k);
      await saveAdminKey(k);
      widget.onSaved(k);
    } on AuthError {
      setState(() => _error = 'That key was rejected.');
    } catch (_) {
      setState(() => _error = 'Could not reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Align(alignment: Alignment.centerLeft, child: _TelegramTile(size: 64)),
              const SizedBox(height: 22),
              Text('Telegram', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -1, color: AppColors.textOf(context))),
              const SizedBox(height: 6),
              const Caption('Scheduled posts and published posts for your Telegram channel.'),
              const SizedBox(height: 28),
              TextField(
                controller: _c,
                obscureText: true,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(hintText: 'Admin key', errorText: _error, contentPadding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Verifying…' : 'Unlock')),
              const SizedBox(height: 12),
              const Caption('Same key as Threads. Stored encrypted on this device.', align: TextAlign.center),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.of(context, rootNavigator: true).maybePop(), child: const Text('Back to hub')),
            ]),
          ),
        ),
      );
}

class _Console extends StatefulWidget {
  final String adminKey;
  final VoidCallback onSignOut;
  const _Console({required this.adminKey, required this.onSignOut});
  @override
  State<_Console> createState() => _ConsoleState();
}

class _ConsoleState extends State<_Console> {
  TelegramQueue? _data = _lastQueue;
  TelegramStats? _stats = _lastStats;
  Object? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (_data == null) {
      cachedTelegramQueue().then((c) {
        if (c != null && mounted && _data == null) setState(() => _data = c);
      });
    }
    if (_stats == null) {
      cachedTelegramStats().then((c) {
        if (c != null && mounted && _stats == null) setState(() => _stats = c);
      });
    }
    _load();
  }

  /// Growth and revenue load on their own, so a stats problem never blocks the post queue.
  Future<void> _loadStats() async {
    try {
      final s = await fetchTelegramStats(widget.adminKey);
      _lastStats = s;
      if (mounted) setState(() => _stats = s);
    } on AuthError {
      widget.onSignOut();
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _loadStats();
    try {
      final d = await fetchTelegramQueue(widget.adminKey);
      _lastQueue = d;
      if (mounted) {
        setState(() {
          _data = d;
          _error = null;
        });
      }
    } on AuthError {
      widget.onSignOut();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Cancel or reschedule from the post sheet, then refresh.
  Future<void> _change(BuildContext context, TelegramPost p, {DateTime? at}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await changeTelegramPost(widget.adminKey, p.id, at: at);
      messenger.showSnackBar(SnackBar(content: Text(at == null ? 'Post cancelled' : 'Moved to ${DateFormat('EEE d MMM, h:mm a').format(at)}')));
      await _load();
    } on AuthError {
      widget.onSignOut();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))));
    }
  }

  List<Widget> _actions() => [
        HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _load),
        HeaderButton(icon: Icons.lock_outline_rounded, tooltip: 'Remove admin key', onTap: widget.onSignOut),
      ];

  Widget _page(String title, String about, List<Widget> Function(TelegramQueue d) body) {
    final d = _data;
    return HubPage(
      title: title,
      subtitle: d == null ? 'Loading…' : about,
      actions: _actions(),
      onRefresh: _load,
      children: d == null
          ? [
              _error == null
                  ? const HubStatus(loading: true)
                  : HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load data', actionLabel: 'Retry', onAction: _load),
            ]
          : body(d),
    );
  }

  @override
  Widget build(BuildContext context) => HubShell(
        tabs: [
          HubTab(
            icon: Icons.schedule_outlined,
            selectedIcon: Icons.schedule_rounded,
            label: 'Queue',
            page: _page('Telegram', 'Updated ${_data == null ? '' : DateFormat('h:mm a').format(_data!.generatedAt)}', _queueBody),
          ),
          HubTab(
            icon: Icons.check_circle_outline_rounded,
            selectedIcon: Icons.check_circle_rounded,
            label: 'Posted',
            page: _page('Posted', 'Everything published to the channel', _postedBody),
          ),
          HubTab(
            icon: Icons.trending_up_rounded,
            label: 'Growth',
            page: HubPage(
              title: 'Growth',
              subtitle: 'Subscribers and ad revenue',
              actions: _actions(),
              onRefresh: _load,
              children: _stats == null
                  ? [_error == null ? const HubStatus(loading: true) : HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load data', actionLabel: 'Retry', onAction: _load)]
                  : _growthBody(_stats!),
            ),
          ),
        ],
      );

  static String _grams(double? g) => g == null ? '—' : '${g.toStringAsFixed(g >= 100 ? 1 : 4)} Grams';
  static String _usd(double? v) => v == null ? '' : '≈ \$${v.toStringAsFixed(2)}';

  String _signed(int? n) => n == null ? '—' : (n > 0 ? '+${Fmt.count(n)}' : Fmt.count(n));

  Widget _chip(String label, int? value, {String? note}) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_signed(value), style: AppFonts.number(fontSize: 20, fontWeight: FontWeight.w700, color: value == null ? AppColors.mutedOf(context) : (value >= 0 ? AppColors.up : AppColors.down))),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: AppColors.mutedOf(context))),
          if (note != null) Text(note, style: TextStyle(fontSize: 10, color: AppColors.mutedOf(context))),
        ]),
      );

  List<Widget> _growthBody(TelegramStats s) {
    final rev = s.revenue;
    final history = s.history.take(14).toList();
    return [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Subscribers', style: TextStyle(fontSize: 13, color: AppColors.mutedOf(context))),
          const SizedBox(height: 4),
          Text(s.subscribers == null ? '—' : Fmt.count(s.subscribers!), style: AppFonts.number(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.textOf(context))),
          const SizedBox(height: 14),
          Row(children: [
            _chip('today', s.addedToday),
            _chip('7 days', s.addedWeek),
            _chip('30 days', s.addedMonth, note: s.monthSource == 'reported' ? 'from Telegram' : null),
          ]),
          if (s.addedToday == null || s.addedWeek == null) ...[
            const SizedBox(height: 10),
            const Caption('Daily changes appear as the channel is counted each night, starting today.'),
          ],
        ]),
      ),
      const SectionTitle('Ad revenue', subtitle: 'From the channel\'s Monetization page'),
      if (rev == null)
        const EmptyState(icon: Icons.payments_outlined, title: 'No revenue recorded yet', subtitle: 'Revenue is copied from Telegram\'s Monetization page.')
      else
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Available to withdraw', style: TextStyle(fontSize: 13, color: AppColors.mutedOf(context))),
            const SizedBox(height: 4),
            Text(_grams(rev.balanceGrams), style: AppFonts.number(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textOf(context))),
            Caption(_usd(rev.balanceUsd)),
            BarRow(
              label: 'Toward the ${(rev.withdrawMinGrams ?? 10).toStringAsFixed(0)}-Gram minimum',
              value: '${(rev.withdrawProgress * 100).round()}%',
              fraction: rev.withdrawProgress,
              color: _telegramBlue,
              hint: rev.withdrawProgress >= 1 ? 'You can withdraw via Fragment.' : 'Withdrawals via Fragment open at ${(rev.withdrawMinGrams ?? 10).toStringAsFixed(0)} Grams.',
            ),
            const Divider(),
            StatLine(label: 'Since last collection', value: '${_grams(rev.sinceCollectionGrams)} ${_usd(rev.sinceCollectionUsd)}'.trim(), dot: _telegramBlue),
            StatLine(label: 'Lifetime rewards', value: '${_grams(rev.lifetimeGrams)} ${_usd(rev.lifetimeUsd)}'.trim(), dot: AppColors.up),
            const SizedBox(height: 8),
            Caption(rev.ageDays == null || rev.ageDays! <= 0 ? 'Recorded today.' : 'Recorded ${rev.date} (${rev.ageDays} days ago).'),
          ]),
        ),
      if (s.earned.isEmpty)
        const SectionTitle('Ad revenue by day', subtitle: 'Fills in from tomorrow night')
      else ...[
        const SectionTitle('Ad revenue by day', subtitle: 'Grams earned, from the nightly record'),
        for (final e in s.earned.take(14))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Expanded(
                child: Text(
                  DateFormat('EEE d MMM').format(DateTime.parse(e.date)) + (e.days > 1 ? ' · ${e.days} days' : ''),
                  style: TextStyle(color: AppColors.textOf(context)),
                ),
              ),
              Text('+${e.grams.toStringAsFixed(4)}', style: AppFonts.number(fontSize: 14.5, fontWeight: FontWeight.w600, color: e.grams > 0 ? AppColors.up : AppColors.mutedOf(context))),
              if (rev?.lifetimeGrams != null && rev?.lifetimeUsd != null && rev!.lifetimeGrams! > 0)
                SizedBox(
                  width: 78,
                  child: Text('≈ \$${(e.grams * rev.lifetimeUsd! / rev.lifetimeGrams!).toStringAsFixed(2)}', textAlign: TextAlign.right, style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
                ),
            ]),
          ),
      ],
      const SectionTitle('Subscribers by day'),
      if (history.isEmpty)
        const EmptyState(icon: Icons.groups_outlined, title: 'No daily counts yet')
      else
        for (final h in history)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Expanded(child: Text(DateFormat('EEE d MMM').format(DateTime.parse(h.date)), style: TextStyle(color: AppColors.textOf(context)))),
              Text(Fmt.count(h.subscribers), style: AppFonts.number(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
              SizedBox(
                width: 64,
                child: Text(_signed(h.change), textAlign: TextAlign.right, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: h.change == null ? AppColors.mutedOf(context) : (h.change! >= 0 ? AppColors.up : AppColors.down))),
              ),
            ]),
          ),
    ];
  }

  List<Widget> _queueBody(TelegramQueue d) {
    final upcoming = d.upcoming, attention = d.attention;
    return [
      Panel(
        child: Row(children: [
          const _TelegramTile(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('@${d.channel}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
              const SizedBox(height: 2),
              Caption(upcoming.isEmpty ? 'Nothing scheduled' : 'Next: ${DateFormat('EEE d MMM, h:mm a').format(upcoming.first.scheduledAt!)}'),
            ]),
          ),
          if (d.subscribers != null)
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(compactNum(d.subscribers!), style: AppFonts.number(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
              Text('subscribers', style: TextStyle(fontSize: 10.5, color: AppColors.mutedOf(context))),
            ]),
        ]),
      ),
      if (attention.isNotEmpty) ...[
        const SectionTitle('Needs attention'),
        for (final p in attention) _PostRow(p, onTap: () => _showPost(context, p)),
      ],
      SectionTitle('Upcoming', subtitle: upcoming.isEmpty ? null : '${upcoming.length} scheduled'),
      if (upcoming.isEmpty)
        const EmptyState(icon: Icons.event_available_rounded, title: 'No posts scheduled', subtitle: 'New posts are queued from the posting scripts.')
      else
        for (final p in upcoming) _PostRow(p, onTap: () => _showPost(context, p)),
    ];
  }

  List<Widget> _postedBody(TelegramQueue d) {
    final done = d.published;
    if (done.isEmpty) return const [EmptyState(icon: Icons.send_rounded, title: 'Nothing published yet')];
    return [for (final p in done) _PostRow(p, onTap: () => _showPost(context, p))];
  }

  void _showPost(BuildContext context, TelegramPost p) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          builder: (_, scroll) => ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
            if (p.thumbnail != null) ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(p.thumbnail!, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox())),
            const SizedBox(height: 16),
            Row(children: [
              TagPill(_statusLabel(p.status), _statusColor(ctx, p.status)),
              const SizedBox(width: 8),
              Text(p.images == 1 ? '1 image' : '${p.images} images', style: TextStyle(color: AppColors.mutedOf(ctx), fontSize: 12)),
            ]),
            const SizedBox(height: 8),
            if (p.scheduledAt != null)
              Text(DateFormat('EEEE d MMMM, h:mm a').format(p.scheduledAt!), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(ctx))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.pillBgOf(ctx), borderRadius: BorderRadius.circular(14)),
              child: SelectableText(p.text, style: const TextStyle(height: 1.4)),
            ),
            if (p.error != null) ...[
              const SizedBox(height: 10),
              Text(p.error!, style: const TextStyle(color: AppColors.down, fontSize: 12.5)),
              if (p.status == 'needs_review')
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Caption('Telegram may already have posted this. Check the channel before doing anything else; it is never sent again automatically.'),
                ),
            ],
            if (p.permalink != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(onPressed: () => _openUrl(p.permalink), icon: const Icon(Icons.open_in_new_rounded, size: 18), label: const Text('Open on Telegram')),
            ],
            if (p.canCancel) ...[
              const SizedBox(height: 14),
              Row(children: [
                if (p.canReschedule) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: const Text('Reschedule'),
                      onPressed: () async {
                        final base = (p.scheduledAt ?? DateTime.now()).isAfter(DateTime.now()) ? p.scheduledAt! : DateTime.now().add(const Duration(hours: 1));
                        final date = await showDatePicker(context: ctx, initialDate: base, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                        if (date == null || !ctx.mounted) return;
                        final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(base));
                        if (time == null || !ctx.mounted) return;
                        final at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        if (!at.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Pick a time at least 5 minutes from now')));
                          return;
                        }
                        Navigator.of(ctx).pop();
                        if (context.mounted) _change(context, p, at: at);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.down),
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Cancel post'),
                    onPressed: () async {
                      final yes = await showDialog<bool>(
                        context: ctx,
                        builder: (d) => AlertDialog(
                          title: const Text('Cancel this post?'),
                          content: const Text('It will not be published. This cannot be undone from the app.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep')),
                            TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Cancel post')),
                          ],
                        ),
                      );
                      if (yes != true || !ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (context.mounted) _change(context, p);
                    },
                  ),
                ),
              ]),
            ],
          ]),
        ),
      );
}

class _PostRow extends StatelessWidget {
  final TelegramPost p;
  final VoidCallback onTap;
  const _PostRow(this.p, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 60,
              height: 60,
              child: ColoredBox(
                color: AppColors.pillBgOf(context),
                child: p.thumbnail == null
                    ? Icon(Icons.image_outlined, color: muted)
                    : Image.network(p.thumbnail!, fit: BoxFit.cover, cacheWidth: 240, errorBuilder: (_, _, _) => Icon(Icons.image_outlined, color: muted)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.headline, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
              const SizedBox(height: 5),
              Row(children: [
                TagPill(_statusLabel(p.status), _statusColor(context, p.status)),
                const SizedBox(width: 6),
                Text(p.images == 1 ? '1 image' : '${p.images} images', style: TextStyle(color: muted, fontSize: 11)),
              ]),
              if (p.error != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(p.error!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.down, fontSize: 11))),
            ]),
          ),
          const SizedBox(width: 8),
          if (p.scheduledAt != null)
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(DateFormat('h:mm').format(p.scheduledAt!), style: AppFonts.number(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
              Text(DateFormat('a · d MMM').format(p.scheduledAt!), style: TextStyle(color: muted, fontSize: 11)),
            ]),
        ]),
      ),
    );
  }
}
