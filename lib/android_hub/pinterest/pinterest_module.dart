import 'dart:convert';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hub_cache.dart';
import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../theme_stats/core/dates.dart';
import 'pinterest_api.dart';

const _pinRed = Color(0xFFE60023);
const _defaultAppId = '1641921';

PinMetrics _sum(Iterable<DayMetrics> days) => days.fold(const PinMetrics(), (t, d) => t + d.m);
DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Pinterest dashboard: account totals, every pin with its numbers, and boards.
class PinterestModule extends StatefulWidget {
  const PinterestModule({super.key});
  @override
  State<PinterestModule> createState() => _PinterestModuleState();
}

class _PinterestModuleState extends State<PinterestModule> {
  final _h = HubPinterest.instance;
  bool _ready = false, _signedIn = false, _loading = false;
  String? _error, _pinSort = 'new';
  int _days = 30;

  PinterestAccount? _account;
  List<DayMetrics> _cur = const [], _prev = const [];
  List<PinItem> _pins = const [];
  List<BoardItem> _boards = const [];
  final Map<String, PinMetrics> _pinStats = {};

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final signed = await _h.signedIn();
    if (!mounted) return;
    setState(() {
      _signedIn = signed;
      _ready = true;
    });
    if (!signed) return;
    final acct = await HubPinterest.cachedAccount();
    final an = await HubPinterest.cachedAnalytics(min(_days * 2, 90));
    final ps = await HubCache.read('pinterest_pin_stats');
    if (!mounted) return;
    setState(() {
      _account ??= acct;
      if (an != null) _split(an);
      if (ps != null) {
        (jsonDecode(ps) as Map<String, dynamic>).forEach((k, v) => _pinStats[k] = PinMetrics.fromJson(v as Map<String, dynamic>));
      }
    });
    _reload();
  }

  void _split(List<DayMetrics> all) {
    final today = _day(DateTime.now().toUtc());
    final startCur = today.subtract(Duration(days: _days - 1));
    _cur = all.where((d) => !_day(d.date).isBefore(startCur)).toList();
    _prev = _days * 2 <= 90 ? all.where((d) => _day(d.date).isBefore(startCur)).toList() : const [];
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final a = await _h.account();
      final an = await _h.analytics(min(_days * 2, 90));
      final pins = await _h.pins(limit: 40);
      final boards = await _h.boards();
      if (!mounted) return;
      setState(() {
        _account = a;
        _split(an);
        _pins = pins;
        _boards = boards;
      });
      _loadPinStats(pins);
    } on PinterestAuthError catch (e) {
      if (mounted) {
        setState(() {
          _signedIn = false;
          _error = e.message;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Per-pin numbers need one request each, so fetch a few at a time.
  Future<void> _loadPinStats(List<PinItem> pins) async {
    for (var i = 0; i < pins.length; i += 4) {
      final chunk = pins.skip(i).take(4);
      await Future.wait(chunk.map((p) async {
        try {
          final m = await _h.pinMetrics(p.id, 30);
          if (mounted) setState(() => _pinStats[p.id] = m);
        } catch (_) {}
      }));
      if (!mounted) return;
    }
    await HubCache.write('pinterest_pin_stats', jsonEncode({for (final e in _pinStats.entries) e.key: e.value.toJson()}));
  }

  void _setDays(int v) {
    _days = v;
    _reload();
  }

  Future<void> _signOut() async {
    await _h.signOut();
    if (mounted) setState(() => _signedIn = false);
  }

  List<Widget> _actions() => [
        HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _reload),
        HeaderButton(icon: Icons.logout_rounded, tooltip: 'Disconnect', onTap: _signOut),
      ];

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!_signedIn) {
      return Scaffold(
        body: _ConnectPage(
          message: _error,
          onDone: () {
            setState(() => _signedIn = true);
            _reload();
          },
        ),
      );
    }
    return HubShell(tabs: [
      HubTab(icon: Icons.insights_outlined, selectedIcon: Icons.insights_rounded, label: 'Overview', page: _overview()),
      HubTab(icon: Icons.push_pin_outlined, selectedIcon: Icons.push_pin_rounded, label: 'Pins', page: _pinsPage()),
      HubTab(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, label: 'Boards', page: _boardsPage()),
    ]);
  }

  Widget _errorPanel() => _error == null
      ? const SizedBox()
      : Panel(child: Text('Could not load everything: $_error', style: TextStyle(color: AppColors.down, fontSize: 13)));

  Widget _overview() {
    final a = _account;
    final cur = _sum(_cur), prev = _sum(_prev);
    final hasPrev = _prev.isNotEmpty;
    double? ch(num now, num before) => hasPrev ? pctChange(now, before) : null;
    final ctr = cur.impressions == 0 ? 0.0 : cur.outbound / cur.impressions * 100;
    final per1k = cur.impressions == 0 ? 0.0 : cur.outbound / cur.impressions * 1000;
    return HubPage(
      title: 'Pinterest',
      subtitle: a == null || a.username.isEmpty ? 'Pin performance' : '@${a.username} · ${compactNum(a.followers)} followers',
      actions: _actions(),
      onRefresh: _reload,
      children: [
        _errorPanel(),
        if (_cur.isEmpty && _loading)
          const HubStatus(loading: true)
        else ...[
          const SizedBox(height: 4),
          Segmented<int>(values: const [7, 30, 90], value: _days, label: (v) => '${v}D', onChanged: _setDays),
          const SectionTitle('Traffic to your apps', subtitle: 'Outbound clicks are people who tapped through to the store'),
          MetricGrid([
            StatCard(
              label: 'Outbound clicks',
              value: compactNum(cur.outbound),
              icon: Icons.ads_click_rounded,
              change: ch(cur.outbound, prev.outbound),
              caption: 'to App Store / Play',
              valueColor: _pinRed,
            ),
            StatCard(label: 'Impressions', value: compactNum(cur.impressions), icon: Icons.visibility_outlined, change: ch(cur.impressions, prev.impressions)),
            StatCard(label: 'Saves', value: compactNum(cur.saves), icon: Icons.bookmark_border_rounded, change: ch(cur.saves, prev.saves)),
            StatCard(label: 'Pin clicks', value: compactNum(cur.clicks), icon: Icons.touch_app_outlined, change: ch(cur.clicks, prev.clicks)),
          ]),
          const SectionTitle('Conversion', subtitle: 'From view to store tap'),
          MetricGrid([
            StatCard(label: 'Click-through', value: '${ctr.toStringAsFixed(2)}%', icon: Icons.percent_rounded, caption: 'outbound ÷ impressions'),
            StatCard(label: 'Per 1,000 views', value: per1k.toStringAsFixed(1), icon: Icons.trending_up_rounded, caption: 'store taps'),
          ]),
          const SectionTitle('Impressions per day'),
          Panel(
            padding: const EdgeInsets.fromLTRB(8, 16, 12, 8),
            child: AreaTrendChart([for (final d in _cur) (Ymd.fromDate(d.date), d.m.impressions)], color: _pinRed),
          ),
          const SectionTitle('Outbound clicks per day'),
          Panel(
            padding: const EdgeInsets.fromLTRB(8, 16, 12, 8),
            child: AreaTrendChart([for (final d in _cur) (Ymd.fromDate(d.date), d.m.outbound)], color: AppColors.accentOf(context)),
          ),
          if (a != null) ...[
            const SectionTitle('Account'),
            Panel(
              child: Column(children: [
                StatLine(label: 'Followers', value: Fmt.count(a.followers)),
                StatLine(label: 'Pins', value: Fmt.count(a.pins)),
                StatLine(label: 'Boards', value: Fmt.count(a.boards)),
                StatLine(label: 'Monthly views', value: Fmt.count(a.monthlyViews)),
              ]),
            ),
          ],
          const SizedBox(height: 8),
          const Caption('Pinterest reports with a delay of about a day, and the last day is partial.'),
        ],
      ],
    );
  }

  List<PinItem> _sortedPins() {
    final l = [..._pins];
    int by(PinItem p) => switch (_pinSort) {
          'views' => _pinStats[p.id]?.impressions ?? -1,
          'out' => _pinStats[p.id]?.outbound ?? -1,
          _ => p.created?.millisecondsSinceEpoch ?? 0,
        };
    l.sort((a, b) => by(b).compareTo(by(a)));
    return l;
  }

  Widget _pinsPage() {
    final pins = _sortedPins();
    return HubPage(
      title: 'Pins',
      subtitle: '${_pins.length} recent pins · last 30 days',
      actions: _actions(),
      onRefresh: _reload,
      children: [
        _errorPanel(),
        Segmented<String>(
          values: const ['new', 'views', 'out'],
          value: _pinSort ?? 'new',
          label: (v) => switch (v) { 'views' => 'Most views', 'out' => 'Most clicks', _ => 'Newest' },
          onChanged: (v) => setState(() => _pinSort = v),
        ),
        const SizedBox(height: 12),
        if (pins.isEmpty && _loading) const HubStatus(loading: true),
        if (pins.isEmpty && !_loading)
          const HubStatus(icon: Icons.push_pin_outlined, title: 'No pins yet', subtitle: 'Published pins show up here.'),
        for (final p in pins) ...[_PinRow(p, _pinStats[p.id]), const SizedBox(height: 10)],
      ],
    );
  }

  Widget _boardsPage() {
    final maxPins = _boards.fold<int>(1, (m, b) => max(m, b.pins));
    return HubPage(
      title: 'Boards',
      subtitle: '${_boards.length} boards',
      actions: _actions(),
      onRefresh: _reload,
      children: [
        _errorPanel(),
        if (_boards.isEmpty && _loading) const HubStatus(loading: true),
        if (_boards.isNotEmpty)
          Panel(
            child: Column(children: [
              for (final b in _boards) BarRow(label: b.name, value: '${b.pins} pins', fraction: b.pins / maxPins, color: _pinRed),
            ]),
          ),
      ],
    );
  }
}

class _PinRow extends StatelessWidget {
  const _PinRow(this.pin, this.m);
  final PinItem pin;
  final PinMetrics? m;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    return Panel(
      padding: const EdgeInsets.all(12),
      onTap: () => launchUrl(Uri.parse('https://www.pinterest.com/pin/${pin.id}/'), mode: LaunchMode.externalApplication),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 64,
            height: 96,
            child: pin.image == null
                ? ColoredBox(color: AppColors.pillBgOf(context))
                : CachedNetworkImage(
                    imageUrl: pin.image!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => ColoredBox(color: AppColors.pillBgOf(context)),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pin.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
            const SizedBox(height: 4),
            Text(pin.created == null ? '' : DateFormat('d MMM yyyy').format(pin.created!.toLocal()), style: TextStyle(fontSize: 12, color: muted)),
            const SizedBox(height: 10),
            if (m == null)
              Text('Loading numbers…', style: TextStyle(fontSize: 12, color: muted))
            else
              Wrap(spacing: 6, runSpacing: 6, children: [
                TagPill('${compactNum(m!.impressions)} views', AppColors.accentOf(context)),
                TagPill('${compactNum(m!.saves)} saves', muted),
                TagPill('${compactNum(m!.clicks)} clicks', muted),
                TagPill('${compactNum(m!.outbound)} to store', _pinRed),
              ]),
          ]),
        ),
      ]),
    );
  }
}

/// First-run page: enter the Pinterest app ID and secret, then sign in.
class _ConnectPage extends StatefulWidget {
  const _ConnectPage({required this.onDone, this.message});
  final VoidCallback onDone;
  final String? message;
  @override
  State<_ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<_ConnectPage> {
  final _id = TextEditingController(text: _defaultAppId), _secret = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    HubPinterest.instance.app().then((a) {
      if (!mounted) return;
      if (a.id.isNotEmpty) _id.text = a.id;
      if (a.secret.isNotEmpty) _secret.text = a.secret;
    });
  }

  @override
  void dispose() {
    _id.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_id.text.trim().isEmpty || _secret.text.trim().isEmpty) {
      setState(() => _error = 'Enter both the app ID and the app secret.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final h = HubPinterest.instance;
    await h.saveApp(_id.text, _secret.text);
    final ok = await h.signIn();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ok ? null : h.lastError;
    });
    if (ok) widget.onDone();
  }

  @override
  Widget build(BuildContext context) => HubPage(
        title: 'Pinterest',
        subtitle: 'Connect your business account',
        children: [
          if (widget.message != null) Panel(child: Text(widget.message!, style: TextStyle(color: AppColors.down, fontSize: 13))),
          const SizedBox(height: 8),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Pinterest app', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
              const SizedBox(height: 6),
              const Caption('From developers.pinterest.com → your app. The secret stays on this phone only.'),
              const SizedBox(height: 14),
              TextField(controller: _id, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'App ID')),
              const SizedBox(height: 12),
              TextField(controller: _secret, obscureText: true, decoration: const InputDecoration(labelText: 'App secret key')),
              const SizedBox(height: 14),
              Caption('Add this under "Redirect URIs" in the app settings if it is not there yet:\n$pinterestRedirect'),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: TextStyle(color: AppColors.down, fontSize: 13)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _pinRed, foregroundColor: Colors.white),
                  onPressed: _busy ? null : _go,
                  child: Text(_busy ? 'Waiting for Pinterest…' : 'Save and sign in'),
                ),
              ),
            ]),
          ),
        ],
      );
}
