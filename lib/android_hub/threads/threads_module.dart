import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../theme_stats/core/dates.dart';
import 'analytics.dart';
import 'api.dart';

enum AppFilter { all, wallrio, buffywalls, keyloom }

Color _appColor(BuildContext c, String app) => switch (app) { 'buffywalls' => AppColors.pink, 'keyloom' => AppColors.warn, _ => AppColors.accentOf(c) };
String _appName(String app) => switch (app) { 'buffywalls' => 'BuffyWalls', 'keyloom' => 'KeyLoom', _ => 'WallRio' };
String _fmt(num n) => n.abs() < 10000 ? Fmt.count(n.round()) : compactNum(n);
String _firstLine(String t) => t.split('\n').first.trim();

Future<void> _openUrl(String? url) async {
  if (url != null) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Last loaded data, kept so re-opening the module shows it instantly.
Dashboard? _lastDashboard;

/// Impressions over the last 7 days for the hub home card; null when locked or offline.
Future<int?> threadsGlance() async {
  try {
    final key = await readAdminKey();
    if (key == null || key.isEmpty) return null;
    final d = await fetchDashboard(key);
    _lastDashboard = d;
    return Report.build(days: 7, live: d.live, queue: d.queue).now.views;
  } catch (_) {
    return null;
  }
}

/// Entry point used by the Android hub.
class ThreadsModule extends StatefulWidget {
  const ThreadsModule({super.key});
  @override
  State<ThreadsModule> createState() => _ThreadsModuleState();
}

class _ThreadsModuleState extends State<ThreadsModule> {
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
        _lastDashboard = null;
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

  Future<void> _save() async {
    final k = _c.text.trim();
    if (k.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await fetchDashboard(k);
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
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(gradient: AppColors.brand, borderRadius: BorderRadius.circular(20)),
                  child: const Icon(Icons.forum_rounded, color: Colors.white, size: 30),
                ),
              ),
              const SizedBox(height: 22),
              Text('Threads', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -1, color: AppColors.textOf(context))),
              const SizedBox(height: 6),
              const Caption('Posts, reach and link clicks for WallRio and BuffyWalls.'),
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
              const Caption('Stored encrypted on this device.', align: TextAlign.center),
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
  Dashboard? _data = _lastDashboard;
  static _ConsoleState? _current;
  Object? _error;
  bool _loading = false;
  AppFilter _app = AppFilter.all;
  String _account = 'all';
  int _days = 7;
  final _tab = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _current = this;
    if (_data == null) {
      cachedDashboard().then((c) {
        if (c != null && mounted && _data == null) setState(() => _data = c);
      });
      _load();
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await fetchDashboard(widget.adminKey);
      _lastDashboard = d;
      setState(() {
        _data = d;
        _error = null;
      });
    } on AuthError {
      widget.onSignOut();
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    if (identical(_current, this)) _current = null;
    super.dispose();
  }

  /// Cancel or reschedule from the post sheet, then refresh.
  Future<void> _change(BuildContext context, QueuedPost p, {DateTime? at}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await updatePost(widget.adminKey, p.id, at: at);
      messenger.showSnackBar(SnackBar(content: Text(at == null ? 'Post cancelled' : 'Moved to ${DateFormat('EEE d MMM, h:mm a').format(at)}')));
      await _load();
    } on AuthError {
      widget.onSignOut();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))));
    }
  }

  bool _match(String app, String account) =>
      (_app == AppFilter.all || app == _app.name) && (_account == 'all' || account == _account);

  List<Widget> _actions() => [
        HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _load),
        HeaderButton(icon: Icons.lock_outline_rounded, tooltip: 'Remove admin key', onTap: widget.onSignOut),
      ];

  Widget _filters(List<String> accounts) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ChipRow<AppFilter>(
          values: AppFilter.values,
          value: _app,
          label: (a) => switch (a) { AppFilter.all => 'All apps', AppFilter.wallrio => 'WallRio', AppFilter.buffywalls => 'BuffyWalls', AppFilter.keyloom => 'KeyLoom' },
          onChanged: (v) => setState(() => _app = v),
        ),
        if (accounts.length > 1) ...[
          const SizedBox(height: 8),
          ChipRow<String>(
            values: ['all', ...accounts],
            value: _account,
            label: (a) => a == 'all' ? 'All accounts' : '@$a',
            onChanged: (v) => setState(() => _account = v),
          ),
        ],
        const SizedBox(height: 16),
      ]);

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final updated = d == null ? '' : 'Updated ${DateFormat('h:mm a').format(d.generatedAt)}';
    final accounts = <String>{...?d?.live.map((p) => p.accountId)}.toList()..sort();

    Widget page(String title, String about, List<Widget> Function() body, {bool filters = true}) {
      final subtitle = d == null ? 'Loading…' : about;
      if (d == null) {
        return HubPage(
          title: title,
          subtitle: subtitle,
          actions: _actions(),
          onRefresh: _load,
          children: [
            _error == null
                ? const HubStatus(loading: true)
                : HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load data', actionLabel: 'Retry', onAction: _load),
          ],
        );
      }
      return HubPage(
        title: title,
        subtitle: subtitle,
        actions: _actions(),
        onRefresh: _load,
        children: [if (filters) _filters(accounts), ...body()],
      );
    }

    final live = d?.live.where((p) => _match(p.app, p.accountId)).toList() ?? const <LivePost>[];
    final queue = d?.queue.where((p) => _match(p.app, p.accountId)).toList() ?? const <QueuedPost>[];
    final clicks = d?.clicks.where((c) => _account == 'all' || c.accountId == _account).toList() ?? const <LinkClicks>[];
    final report = Report.build(days: _days, live: live, queue: queue);

    return HubShell(
      onTab: (i) => _tab.value = i,
      tabs: [
        HubTab(
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard_rounded,
          label: 'Overview',
          page: page('Threads', 'Reach and engagement · $updated', () => _overview(report, queue, clicks)),
        ),
        HubTab(
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          label: 'Schedule',
          page: page('Schedule', 'Upcoming posts and anything needing review', () => _calendar(queue)),
        ),
        HubTab(
          icon: Icons.bar_chart_rounded,
          label: 'Posts',
          page: page('Posts', 'How every published post performed', () => [_ContentList(report: report, posts: live)]),
        ),
        HubTab(
          icon: Icons.ads_click_rounded,
          label: 'Clicks',
          page: page('Link clicks', 'Taps on your store links · last 30 days', () => _clicksBody(clicks)),
        ),
      ],
    );
  }

  // ---------- overview ----------

  List<Widget> _overview(Report r, List<QueuedPost> queue, List<LinkClicks> clicks) {
    final upcoming = queue.where((p) => p.status == 'scheduled').toList();
    final issues = queue.where((p) => p.status == 'needs_review' || p.status == 'failed').toList();
    final totalClicks = clicks.fold<int>(
        0,
        (a, c) => a +
            c.links
                .where((l) => _app == AppFilter.all || _appOf(l.url) == _app.name)
                .fold(0, (s, l) => s + l.clicks));
    final enough = r.before.posts >= 3;
    double? dl(num a, num b) => enough ? delta(a, b) : null;
    final topPosts = ([...r.current]..sort((a, b) => b.metrics.views.compareTo(a.metrics.views))).take(5).toList();

    return [
      Segmented<int>(values: const [7, 14, 30], value: _days, label: (v) => '${v}D', onChanged: (v) => setState(() => _days = v)),
      if (issues.isNotEmpty) ...[
        const SizedBox(height: 12),
        InfoBanner(
          icon: Icons.warning_amber_rounded,
          color: AppColors.down,
          title: '${issues.length} post${issues.length == 1 ? '' : 's'} need review',
          subtitle: 'Open the Schedule tab',
        ),
      ],
      const SizedBox(height: 16),
      Panel(
        child: HeroStat(
          label: 'Impressions · last $_days days',
          value: _fmt(r.now.views),
          numericValue: r.now.views,
          format: (v) => _fmt(v),
          change: dl(r.now.views, r.before.views),
          changeLabel: 'vs previous $_days days',
        ),
      ),
      const SectionTitle('Daily impressions', subtitle: 'Counted on the day each post went out'),
      Panel(
        child: AreaTrendChart([
          for (var i = 0; i < r.dailyNow.length; i++)
            (Ymd.fromDate(DateTime.now().subtract(Duration(days: _days - 1 - i))), r.dailyNow[i].round()),
        ], format: _fmt),
      ),
      SectionTitle('Engagement', subtitle: 'Last $_days days vs the $_days before'),
      MetricGrid([
        StatCard(label: 'Engagement', value: _fmt(r.now.engagement), icon: Icons.favorite_border_rounded, change: dl(r.now.engagement, r.before.engagement)),
        StatCard(label: 'Eng. rate', value: '${r.now.rate.toStringAsFixed(2)}%', icon: Icons.percent_rounded, change: dl(r.now.rate, r.before.rate)),
        StatCard(label: 'Avg views / post', value: _fmt(r.now.avgViews), icon: Icons.bar_chart_rounded, change: dl(r.now.avgViews, r.before.avgViews)),
        StatCard(label: 'Posts', value: '${r.now.posts}', icon: Icons.send_rounded, change: dl(r.now.posts, r.before.posts)),
        StatCard(label: 'Link clicks', value: _fmt(totalClicks), icon: Icons.ads_click_rounded, caption: 'last 30 days'),
      ]),
      if (_app == AppFilter.all && r.viewsByApp.isNotEmpty) ...[
        const SectionTitle('Share of impressions', subtitle: 'By app'),
        Panel(child: ShareBar(format: _fmt, parts: [for (final e in r.viewsByApp.entries) (_appName(e.key), e.value, _appColor(context, e.key))])),
      ],
      if (r.viewsByAccount.length > 1) ...[
        const SectionTitle('Accounts', subtitle: 'Impressions in period'),
        Panel(
          child: ShareBar(format: _fmt, parts: [
            for (final (i, e) in (r.viewsByAccount.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).indexed)
              ('@${e.key}', e.value, [AppColors.accentOf(context), AppColors.pink, AppColors.warn, AppColors.up, AppColors.mutedOf(context)][i % 5]),
          ]),
        ),
      ],
      if (r.formats.isNotEmpty) ...[
        const SectionTitle('Creative formats', subtitle: 'Average views per post'),
        Panel(
          child: Column(children: [
            for (final (i, f) in r.formats.indexed)
              BarRow(
                label: f.label,
                value: _fmt(f.avgViews),
                hint: '${f.posts} posts',
                fraction: f.avgViews / r.formats.first.avgViews.clamp(1, 1 << 31),
                color: i == 0 ? AppColors.accentOf(context) : AppColors.mutedOf(context),
              ),
          ]),
        ),
      ],
      const SectionTitle('Top content', subtitle: 'Ranked by impressions'),
      Panel(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        child: topPosts.isEmpty
            ? const Padding(padding: EdgeInsets.all(12), child: Caption('No posts in this period'))
            : Column(children: [for (final (i, p) in topPosts.indexed) _RankRow(rank: i + 1, post: p, tier: r.tier(p))]),
      ),
      SectionTitle('Up next', subtitle: '${upcoming.length} scheduled'),
      Panel(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        child: upcoming.isEmpty
            ? const Padding(padding: EdgeInsets.all(12), child: Caption('Queue is empty'))
            : Column(children: [for (final p in upcoming.take(3)) _QueueRow(p, compact: true)]),
      ),
    ];
  }

  // ---------- calendar ----------

  List<Widget> _calendar(List<QueuedPost> queue) {
    final upcoming = queue.where((p) => p.status == 'scheduled').toList();
    final issues = queue.where((p) => p.status == 'needs_review' || p.status == 'failed').toList();
    if (upcoming.isEmpty && issues.isEmpty) {
      return [const HubStatus(icon: Icons.event_available_rounded, title: 'Nothing scheduled')];
    }
    final byDay = <DateTime, List<QueuedPost>>{};
    for (final p in upcoming) {
      final t = p.scheduledAt ?? DateTime.now();
      byDay.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(p);
    }
    final today = DateTime.now();
    String dayLabel(DateTime d) {
      final diff = d.difference(DateTime(today.year, today.month, today.day)).inDays;
      return diff == 0 ? 'Today' : diff == 1 ? 'Tomorrow' : DateFormat('EEEE').format(d);
    }

    return [
      if (issues.isNotEmpty) ...[
        const SectionTitle('Needs review', subtitle: 'Not retried automatically'),
        Panel(padding: const EdgeInsets.fromLTRB(18, 8, 18, 8), child: Column(children: [for (final p in issues) _QueueRow(p)])),
      ],
      for (final e in byDay.entries) ...[
        SectionTitle(dayLabel(e.key), subtitle: '${DateFormat('d MMMM').format(e.key)} · ${e.value.length} post${e.value.length == 1 ? '' : 's'}'),
        Panel(padding: const EdgeInsets.fromLTRB(18, 8, 18, 8), child: Column(children: [for (final p in e.value) _QueueRow(p)])),
      ],
    ];
  }

  // ---------- clicks ----------

  static String _appOf(String url) => url.contains('buffywallsfree') ? 'buffywalls' : url.contains('keyloom') ? 'keyloom' : 'wallrio';

  static String _label(String url) {
    if (url.contains('buffywallsfree')) return 'BuffyWalls · Play Store';
    if (url.contains('keyloom')) return 'KeyLoom · Play Store';
    if (url.contains('com.shadowteam.wallrio')) return 'WallRio · Play Store';
    if (url.contains('apple.co') || (url.contains('apps.apple.com') && url.contains('wallrio'))) return 'WallRio · App Store';
    if (url.endsWith('id=com')) return 'Old broken Play link';
    return url.replaceFirst(RegExp(r'^https?://'), '');
  }

  List<Widget> _clicksBody(List<LinkClicks> clicks) {
    final rows = <({String account, String url, int clicks})>[
      for (final c in clicks)
        for (final l in c.links)
          if ((_app == AppFilter.all || _appOf(l.url) == _app.name) && l.clicks > 0) (account: c.accountId, url: l.url, clicks: l.clicks)
    ]..sort((a, b) => b.clicks.compareTo(a.clicks));
    if (rows.isEmpty) return [const HubStatus(icon: Icons.ads_click_rounded, title: 'No link clicks yet', subtitle: 'Nothing for this filter.')];
    final byDest = <String, int>{};
    for (final r in rows) {
      byDest[_label(r.url)] = (byDest[_label(r.url)] ?? 0) + r.clicks;
    }
    final total = rows.fold(0, (a, r) => a + r.clicks);
    final palette = [AppColors.accentOf(context), AppColors.pink, AppColors.warn, AppColors.up, AppColors.mutedOf(context)];
    return [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          HeroStat(label: 'Link clicks · last 30 days', value: '$total', numericValue: total, caption: 'Threads reports per link, not per post'),
          const SizedBox(height: 18),
          ShareBar(parts: [for (final (i, e) in byDest.entries.indexed) (e.key, e.value, palette[i % palette.length])]),
        ]),
      ),
      const SectionTitle('By account and link'),
      Panel(
        child: Column(children: [
          for (final r in rows)
            BarRow(
              label: _label(r.url),
              value: '${r.clicks}',
              hint: '@${r.account}',
              fraction: r.clicks / rows.first.clicks,
              color: _appColor(context, _appOf(r.url)),
            ),
        ]),
      ),
    ];
  }
}

// ---------- shared row widgets ----------

Color _tierColor(BuildContext c, String tier) => switch (tier) {
      'Viral' => AppColors.pink,
      'Above avg' => AppColors.up,
      'On track' => AppColors.accentOf(c),
      'Under' => AppColors.down,
      _ => AppColors.mutedOf(c),
    };

class _RankRow extends StatelessWidget {
  final int rank;
  final LivePost post;
  final String tier;
  const _RankRow({required this.rank, required this.post, required this.tier});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => _openUrl(post.permalink),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            SizedBox(width: 26, child: Text('$rank', style: AppFonts.number(fontSize: 17, fontWeight: FontWeight.w700, color: rank == 1 ? AppColors.warn : AppColors.mutedOf(context)))),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_firstLine(post.text), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                const SizedBox(height: 5),
                Row(children: [
                  TagPill(_appName(post.app), _appColor(context, post.app)),
                  const SizedBox(width: 6),
                  TagPill(tier, _tierColor(context, tier)),
                  const SizedBox(width: 6),
                  Flexible(child: Text('@${post.accountId}', overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.mutedOf(context), fontSize: 11))),
                ]),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_fmt(post.metrics.views), style: AppFonts.number(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
              Text('${_fmt(post.metrics.engagement)} eng.', style: TextStyle(color: AppColors.mutedOf(context), fontSize: 11)),
            ]),
          ]),
        ),
      );
}

const _formatLabel = {'phone-pair': 'Phone pair', 'ios27-hand': 'iOS 27 in hand', 'scene-raw': 'Hand scene', 'daily-mock': 'Desktop daily', 'grid': 'Grid'};

class _QueueRow extends StatelessWidget {
  final QueuedPost p;
  final bool compact;
  const _QueueRow(this.p, {this.compact = false});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 48.0 : 60.0;
    final muted = AppColors.mutedOf(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showPost(context, p),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: size,
              height: size,
              child: p.thumbnail == null
                  ? Container(color: AppColors.pillBgOf(context), child: Icon(Icons.image_outlined, color: muted))
                  : ColoredBox(
                      color: AppColors.pillBgOf(context),
                      child: Image.network(p.thumbnail!, fit: BoxFit.cover, cacheWidth: 240, errorBuilder: (_, _, _) => Icon(Icons.image_outlined, color: muted)),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_firstLine(p.text), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
              const SizedBox(height: 5),
              Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                TagPill(_appName(p.app), _appColor(context, p.app)),
                Text('@${p.accountId}', style: TextStyle(color: muted, fontSize: 11)),
                if (!compact && p.format != null) Text('· ${_formatLabel[p.format] ?? p.format}', style: TextStyle(color: muted, fontSize: 11)),
              ]),
              if (p.error != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(p.error!, maxLines: 2, style: const TextStyle(color: AppColors.down, fontSize: 11))),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(p.scheduledAt == null ? '' : DateFormat('h:mm').format(p.scheduledAt!), style: AppFonts.number(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
            Text(p.scheduledAt == null ? '' : (compact ? DateFormat('a · d MMM') : DateFormat('a')).format(p.scheduledAt!), style: TextStyle(color: muted, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}

void _showPost(BuildContext context, QueuedPost p) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (_, scroll) => ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
          if (p.thumbnail != null) ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(p.thumbnail!, fit: BoxFit.contain)),
          const SizedBox(height: 16),
          Row(children: [
            TagPill(_appName(p.app), _appColor(ctx, p.app)),
            const SizedBox(width: 8),
            Text('@${p.accountId}', style: TextStyle(color: AppColors.mutedOf(ctx))),
            const Spacer(),
            Text(p.status.toUpperCase(), style: TextStyle(color: AppColors.accentOf(ctx), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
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
          if (p.metrics != null) ...[const SizedBox(height: 14), _MetricStrip(p.metrics!)],
          if (p.permalink != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: () => _openUrl(p.permalink), icon: const Icon(Icons.open_in_new_rounded, size: 18), label: const Text('Open on Threads')),
          ],
          if (const {'scheduled', 'needs_review', 'failed'}.contains(p.status)) ...[
            const SizedBox(height: 14),
            Row(children: [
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
                    _ConsoleState._current?._change(context, p, at: at);
                  },
                ),
              ),
              const SizedBox(width: 12),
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
                    _ConsoleState._current?._change(context, p);
                  },
                ),
              ),
            ]),
          ],
        ]),
      ),
    );

enum _Sort { newest, views, rate }

class _ContentList extends StatefulWidget {
  final Report report;
  final List<LivePost> posts;
  const _ContentList({required this.report, required this.posts});
  @override
  State<_ContentList> createState() => _ContentListState();
}

class _ContentListState extends State<_ContentList> {
  _Sort _sort = _Sort.newest;

  @override
  Widget build(BuildContext context) {
    final posts = [...widget.posts];
    double rate(LivePost p) => p.metrics.views == 0 ? 0 : p.metrics.engagement / p.metrics.views;
    switch (_sort) {
      case _Sort.views:
        posts.sort((a, b) => b.metrics.views.compareTo(a.metrics.views));
      case _Sort.rate:
        posts.sort((a, b) => rate(b).compareTo(rate(a)));
      case _Sort.newest:
        break;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Segmented<_Sort>(
        values: _Sort.values,
        value: _sort,
        label: (s) => switch (s) { _Sort.newest => 'Latest', _Sort.views => 'Reach', _Sort.rate => 'Eng. %' },
        onChanged: (v) => setState(() => _sort = v),
      ),
      SectionTitle('${posts.length} posts'),
      if (posts.isEmpty) const HubStatus(icon: Icons.article_outlined, title: 'No posts yet'),
      for (final p in posts.take(150))
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PostCard(p, tier: widget.report.tier(p)),
        ),
    ]);
  }
}

class _PostCard extends StatelessWidget {
  final LivePost p;
  final String tier;
  const _PostCard(this.p, {required this.tier});

  @override
  Widget build(BuildContext context) {
    final rate = p.metrics.views == 0 ? 0.0 : p.metrics.engagement / p.metrics.views * 100;
    final muted = AppColors.mutedOf(context);
    return Panel(
      onTap: () => _openUrl(p.permalink),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          TagPill(_appName(p.app), _appColor(context, p.app)),
          const SizedBox(width: 6),
          TagPill(tier, _tierColor(context, tier)),
          const Spacer(),
          Text(p.publishedAt == null ? '' : DateFormat('d MMM, h:mm a').format(p.publishedAt!), style: TextStyle(color: muted, fontSize: 11)),
        ]),
        const SizedBox(height: 10),
        Text(_firstLine(p.text), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, height: 1.3, color: AppColors.textOf(context))),
        const SizedBox(height: 4),
        Text('@${p.accountId}${p.mediaType == 'CAROUSEL_ALBUM' ? ' · Carousel' : p.mediaType == 'IMAGE' ? ' · Image' : ''}', style: TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 12),
        _MetricStrip(p.metrics, rate: rate),
      ]),
    );
  }
}

class _MetricStrip extends StatelessWidget {
  final Metrics m;
  final double? rate;
  const _MetricStrip(this.m, {this.rate});
  @override
  Widget build(BuildContext context) {
    Widget cell(String label, String value, {Color? color}) => Expanded(
          child: Column(children: [
            Text(value, style: AppFonts.number(fontSize: 15, fontWeight: FontWeight.w700, color: color ?? AppColors.textOf(context))),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: AppColors.mutedOf(context), fontSize: 10.5)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: AppColors.pillBgOf(context), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        cell('Views', _fmt(m.views)),
        cell('Likes', _fmt(m.likes)),
        cell('Replies', _fmt(m.replies)),
        cell('Reposts', _fmt(m.reposts + m.quotes)),
        cell('Shares', _fmt(m.shares)),
        if (rate != null) cell('Eng.', '${rate!.toStringAsFixed(1)}%', color: AppColors.accentOf(context)),
      ]),
    );
  }
}
