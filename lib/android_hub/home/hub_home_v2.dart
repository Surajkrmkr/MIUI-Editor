import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../admob/admob_module.dart';
import '../hub_background.dart';
import '../hub_cache.dart';
import '../hub_home.dart'
    show BrandTile, hubModuleEntries, showHubSettingsSheet;
import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../purchase_alerts.dart';
import '../revenue/play_data.dart';
import '../telegram/telegram_module.dart';
import '../theme_stats/state/providers.dart'
    show dashboardProvider, themeModeProvider;
import '../threads/threads_module.dart';
import 'home_data.dart';

typedef HubEntry = ({
  String title,
  String subtitle,
  String icon,
  Color color,
  Widget Function() builder,
});

/// What Theme Stats contributes to the home screen.
class ThemeGlance {
  const ThemeGlance({
    required this.latestDay,
    this.change,
    this.series = const [],
  });
  final int latestDay;
  final double? change;
  final List<int> series;
}

/// The home screen: today's earnings up top, then every dashboard as a tile
/// that already shows its key number and trend.
class HubHomeV2 extends ConsumerStatefulWidget {
  const HubHomeV2({super.key});
  @override
  ConsumerState<HubHomeV2> createState() => _HubHomeV2State();
}

class _HubHomeV2State extends ConsumerState<HubHomeV2> {
  HomeGlance _g = HomeGlance();
  bool _loading = false;
  StreamSubscription<Uri?>? _widgetClicks;
  bool _widgetNavigationPending = false;
  Offset? _moduleRevealOrigin;

  @override
  void initState() {
    super.initState();
    _restore().then((_) => _refresh());
    HubBackground.schedule();
    PurchaseAlerts.resume();
    _widgetClicks = HomeWidget.widgetClicked.listen(
      _openWidget,
      onError: (Object _) {},
    );
    HomeWidget.initiallyLaunchedFromHomeWidget()
        .then(_openWidget)
        .catchError((Object _) {});
  }

  void _openWidget(Uri? uri) {
    if (!mounted ||
        _widgetNavigationPending ||
        uri == null ||
        uri.scheme != 'teamshadow' ||
        uri.host != 'module' ||
        uri.pathSegments.length != 1)
      return;
    for (final entry in hubModuleEntries) {
      if (entry.icon != uri.pathSegments.first) continue;
      _widgetNavigationPending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _widgetNavigationPending = false;
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        _moduleRevealOrigin = null;
        _open(entry);
      });
      WidgetsBinding.instance.ensureVisualUpdate();
      break;
    }
  }

  @override
  void dispose() {
    _widgetClicks?.cancel();
    super.dispose();
  }

  Future<void> _restore() async {
    final saved =
        HomeGlance.tryParse(await HubCache.read('glance2')) ??
        HomeGlance.tryParse(await HubCache.read('glance'));
    if (saved != null && mounted) setState(() => _g = saved);
  }

  void _save() => HubCache.write('glance2', jsonEncode(_g.toJson()));

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future.wait([
      // A failed refresh (offline, signed out) keeps the saved number instead of blanking it.
      admobGlance().then((v) async {
        if (v == null || !mounted) return;
        final week = await admobWeek();
        if (!mounted) return;
        setState(() {
          _g.admobToday = v.today;
          _g.admobYesterday = v.yesterday;
          _g.admobCurrency = v.currency;
          if (week != null && week.isNotEmpty) _g.admobWeek = week;
        });
      }),
      threadsGlance().then(
        (v) => mounted && v != null ? setState(() => _g.threads = v) : null,
      ),
      telegramGlance().then(
        (v) => mounted && v != null ? setState(() => _g.telegram = v) : null,
      ),
      loadPlayData()
          .then<void>((d) {
            final t = PlayData.today();
            if (!mounted) return;
            setState(() {
              _g.playToday = d.revenue(t, PlayData.dayOffset(1));
              _g.playYesterday = d.revenue(PlayData.dayOffset(-1), t);
              _g.playWeek = [
                for (var i = -6; i <= 0; i++)
                  d.revenue(PlayData.dayOffset(i), PlayData.dayOffset(i + 1)),
              ];
            });
          })
          .catchError((Object _) {}),
    ]);
    if (mounted) setState(() => _loading = false);
    _save();
    HubBackground.updateWidget(
      Summary(
        admob: _g.admobToday,
        admobYesterday: _g.admobYesterday,
        admobCurrency: _g.admobCurrency,
        play: _g.playToday,
        playYesterday: _g.playYesterday,
      ),
    );
  }

  Future<void> _open(HubEntry module) async {
    final navigator = Navigator.of(context);
    final viewport = navigator.context.findRenderObject();
    final touch = _moduleRevealOrigin;
    _moduleRevealOrigin = null;
    await navigator.push(
      HubModuleRevealRoute(
        origin: touch != null && viewport is RenderBox
            ? viewport.globalToLocal(touch)
            : touch,
        reducedMotion: MediaQuery.disableAnimationsOf(context),
        builder: (_) =>
            HubModuleTheme(module: module.icon, child: module.builder()),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    const next = {
      ThemeMode.system: ThemeMode.light,
      ThemeMode.light: ThemeMode.dark,
      ThemeMode.dark: ThemeMode.system,
    };
    final modeIcon = switch (mode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
    };
    final d = ref.watch(dashboardProvider).value;
    final themes = d == null || d.empty
        ? null
        : ThemeGlance(
            latestDay: d.lastDayValue,
            change: d.lastDayChange,
            series: [
              for (final p
                  in d.series.length > 14
                      ? d.series.sublist(d.series.length - 14)
                      : d.series)
                p.$2,
            ],
          );
    final now = DateTime.now();

    return Listener(
      onPointerDown: (event) => _moduleRevealOrigin = event.position,
      child: Scaffold(
        body: RefreshIndicator(
          color: AppColors.accentOf(context),
          backgroundColor: AppColors.cardOf(context),
          edgeOffset: 100,
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/hub_icons/app_logo.png',
                              width: 38,
                              height: 38,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'TEAM SHADOW',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textOf(context),
                                ),
                              ),
                            ),
                            HeaderButton(
                              icon: Icons.refresh_rounded,
                              tooltip: 'Refresh',
                              busy: _loading,
                              onTap: _refresh,
                            ),
                            HeaderButton(
                              icon: modeIcon,
                              tooltip: 'Theme',
                              onTap: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setMode(next[mode]!),
                            ),
                            HeaderButton(
                              icon: Icons.tune_rounded,
                              tooltip: 'Settings',
                              onTap: () async {
                                await showHubSettingsSheet(context);
                                if (mounted) setState(() {});
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Text(
                          DateFormat('EEEE, d MMMM').format(now),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          greeting(now),
                          style: TextStyle(
                            fontSize: 30,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOf(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Piyush.',
                          style: TextStyle(
                            fontSize: 30,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accentOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
                sliver: SliverToBoxAdapter(
                  child: HubHomeBody(
                    glance: _g,
                    themes: themes,
                    entries: hubModuleEntries,
                    onOpen: _open,
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _QuickDock(
          entries: hubModuleEntries,
          onOpen: _open,
        ),
      ),
    );
  }
}

/// The scrolling content of the home screen. Takes plain data, so it can be
/// drawn without any network.
///
/// A plain earnings card, then every dashboard as one row of a single list:
/// icon, name, its key number and a small trend.
class HubHomeBody extends StatefulWidget {
  const HubHomeBody({
    super.key,
    required this.glance,
    required this.themes,
    required this.entries,
    required this.onOpen,
  });
  final HomeGlance glance;
  final ThemeGlance? themes;
  final List<HubEntry> entries;
  final void Function(HubEntry) onOpen;

  @override
  State<HubHomeBody> createState() => _HubHomeBodyState();
}

class _HubHomeBodyState extends State<HubHomeBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final g = widget.glance;
    final themes = widget.themes;
    final entries = widget.entries
        .where(
          (entry) =>
              '${entry.title} ${entry.subtitle}'.toLowerCase().contains(_query),
        )
        .toList();
    final adWeek = sumOf(g.admobWeek), playWeek = sumOf(g.playWeek);

    // What each dashboard shows on its row, by icon.
    ({String? value, String? label, double? change, List<num> spark}) info(
      String icon,
    ) {
      switch (icon) {
        case 'xiaomi':
          return (
            value: themes == null ? null : Fmt.compact(themes.latestDay),
            label: 'latest day',
            change: themes?.change,
            spark: themes?.series ?? const <num>[],
          );
        case 'threads':
          return (
            value: g.threads == null ? null : compactNum(g.threads!),
            label: 'views, 7 days',
            change: null,
            spark: const <num>[],
          );
        case 'telegram':
          return (
            value: g.telegram == null ? null : compactNum(g.telegram!),
            label: 'subscribers',
            change: null,
            spark: const <num>[],
          );
        case 'googleadmob':
          return (
            value: g.admobToday == null
                ? null
                : money(
                    g.admobWeek.isEmpty ? g.admobToday! : adWeek,
                    g.admobCurrency,
                  ),
            label: g.admobWeek.isEmpty ? 'today' : 'last 7 days',
            change: null,
            spark: g.admobWeek,
          );
        case 'googleplay':
          return (
            value: g.playToday == null
                ? null
                : money(g.playWeek.isEmpty ? g.playToday! : playWeek, 'USD'),
            label: g.playWeek.isEmpty ? 'today' : 'last 7 days',
            change: null,
            spark: g.playWeek,
          );
        default:
          return (value: null, label: null, change: null, spark: const <num>[]);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(child: _EarningsCard(glance: g)),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Your workspace',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOf(context),
                ),
              ),
            ),
            Text(
              '${widget.entries.length} apps',
              style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Find an app',
            prefixIcon: const Icon(Icons.search_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
            fillColor: AppColors.cardHiOf(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720
                ? 4
                : constraints.maxWidth >= 480
                ? 3
                : 2;
            final tileWidth =
                (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (index, entry) in entries.indexed)
                  SizedBox(
                    width: tileWidth,
                    child: FadeSlideIn(
                      key: ValueKey(entry.icon),
                      delay: Duration(milliseconds: 70 + (index % 6) * 35),
                      child: _DashboardRow(
                        entry: entry,
                        data: info(entry.icon),
                        onTap: () => widget.onOpen(entry),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'No matching apps',
                style: TextStyle(color: AppColors.mutedOf(context)),
              ),
            ),
          ),
        const SizedBox(height: 24),
        const Caption(
          'AdMob figures are estimates. Play figures are before tax and Google\'s fee, and can lag by a day.',
          align: TextAlign.center,
        ),
      ],
    );
  }
}

class _QuickDock extends StatelessWidget {
  const _QuickDock({required this.entries, required this.onOpen});
  final List<HubEntry> entries;
  final void Function(HubEntry) onOpen;

  @override
  Widget build(BuildContext context) {
    final shortcuts = entries
        .where(
          (entry) =>
              const {'coach', 'googleadmob', 'widgets'}.contains(entry.icon),
        )
        .toList();
    return SafeArea(
      top: false,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: Material(
          color: AppColors.textOf(context),
          elevation: 10,
          shadowColor: Colors.black.withValues(alpha: .2),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in shortcuts)
                  Expanded(
                    child: Tooltip(
                      message: entry.title,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onOpen(entry);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                switch (entry.icon) {
                                  'coach' => Icons.task_alt_rounded,
                                  'googleadmob' =>
                                    Icons.account_balance_wallet_rounded,
                                  _ => Icons.widgets_rounded,
                                },
                                color: AppColors.bgOf(context),
                                size: 22,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.icon == 'googleadmob'
                                    ? 'Earnings'
                                    : entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.bgOf(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Earnings card ─────────────────────────────

class _EarningsCard extends StatefulWidget {
  const _EarningsCard({required this.glance});
  final HomeGlance glance;

  @override
  State<_EarningsCard> createState() => _EarningsCardState();
}

class _EarningsCardState extends State<_EarningsCard> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.glance;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? AppColors.text : Colors.white;
    final muted = text.withValues(alpha: .72);
    final usd = g.playToday != null || (g.admobUsd && g.admobToday != null);
    final currency = usd ? 'USD' : g.admobCurrency;
    final series = usd ? g.week : g.admobWeek;
    final today = usd ? g.today : g.admobToday ?? 0;
    final yesterday = usd ? g.yesterday : g.admobYesterday ?? 0;
    final total = _weekly ? sumOf(series) : today;
    final change = g.hasMoney && !_weekly ? pctChange(today, yesterday) : null;

    Widget source(String label, String value, Color dot) => Expanded(
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: dot,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppFonts.number(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: dark ? AppColors.lime : AppColors.accent,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: text,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Earnings',
                    style: TextStyle(
                      color: text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: text,
                    onPrimary: dark ? AppColors.lime : AppColors.accent,
                    onSurface: text,
                    outline: text.withValues(alpha: .3),
                  ),
                ),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    textStyle: WidgetStateProperty.all(
                      const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  segments: [
                    const ButtonSegment(value: false, label: Text('Today')),
                    ButtonSegment(
                      value: true,
                      label: const Text('Week'),
                      enabled: series.isNotEmpty,
                    ),
                  ],
                  selected: {_weekly},
                  onSelectionChanged: (selection) =>
                      setState(() => _weekly = selection.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _weekly ? 'LAST 7 DAYS' : 'EARNED TODAY',
                      style: TextStyle(
                        fontSize: 10,
                        color: muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: total),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Text(
                          g.hasMoney ? money(value, currency) : '—',
                          maxLines: 1,
                          style: AppFonts.number(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: text,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (g.hasMoney)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (change != null)
                            Icon(
                              change >= 0
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              color: text,
                              size: 18,
                            ),
                          if (change != null)
                            Text(
                              '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          Text(
                            _weekly
                                ? currency
                                : 'vs yesterday ${money(yesterday, currency)}',
                            style: TextStyle(fontSize: 11, color: muted),
                          ),
                        ],
                      )
                    else
                      Text(
                        'Open AdMob or Play Console to connect your earnings',
                        style: TextStyle(fontSize: 12.5, color: muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (series.length >= 2) ...[
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) => Sparkline(
                series,
                color: text,
                height: 45,
                width: constraints.maxWidth,
              ),
            ),
          ],
          if (g.hasMoney) ...[
            const SizedBox(height: 16),
            Divider(height: 1, color: text.withValues(alpha: .2)),
            const SizedBox(height: 14),
            Row(
              children: [
                if (g.admobToday != null)
                  source(
                    'AdMob',
                    _weekly && g.admobWeek.isEmpty
                        ? '—'
                        : money(
                            _weekly ? sumOf(g.admobWeek) : g.admobToday!,
                            g.admobCurrency,
                          ),
                    dark ? AppColors.accent : AppColors.coral,
                  ),
                if (g.admobToday != null && g.playToday != null)
                  const SizedBox(width: 12),
                if (g.playToday != null)
                  source(
                    'Google Play',
                    _weekly && g.playWeek.isEmpty
                        ? '—'
                        : money(
                            _weekly ? sumOf(g.playWeek) : g.playToday!,
                            'USD',
                          ),
                    dark ? const Color(0xFF286580) : AppColors.sky,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────── Dashboard rows ─────────────────────────────

/// Short descriptions for the list, so they never get cut off beside the
/// trend and number. Anything not listed keeps its full subtitle.
const _shortSubtitle = {
  'xiaomi': 'Theme downloads',
  'threads': 'Posts and reach',
  'telegram': 'Channel posts',
  'googleadmob': 'Ad earnings',
  'googleplay': 'Sales and subscriptions',
  'funnel': 'Paywall, offers, revenue',
  'jobs': 'Applications pipeline',
  'fonts': 'Daily font uploads',
  'coach': 'Plan, streaks, learn, speak',
  'widgets': 'Home-screen widgets',
};

class _DashboardRow extends StatelessWidget {
  const _DashboardRow({
    required this.entry,
    required this.data,
    required this.onTap,
  });
  final HubEntry entry;
  final ({String? value, String? label, double? change, List<num> spark}) data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tone = switch (entry.icon) {
      'coach' => AppColors.lime,
      'googleadmob' => AppColors.coral,
      'googleplay' => AppColors.sky,
      'xiaomi' => const Color(0xFFD8EEDC),
      _ => AppColors.cardOf(context),
    };
    final colorful = const {
      'coach',
      'googleadmob',
      'googleplay',
      'xiaomi',
    }.contains(entry.icon);
    final text = colorful ? AppColors.text : AppColors.textOf(context);
    final muted = text.withValues(alpha: .65);
    final sparkColor = entry.color.computeLuminance() < .05
        ? AppColors.accentOf(context)
        : entry.color;
    return PressScale(
      onTap: onTap,
      child: Semantics(
        button: true,
        child: Container(
          height:
              188 +
              (MediaQuery.textScalerOf(context).scale(15) - 15).clamp(
                    0.0,
                    60.0,
                  ) *
                  8,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tone,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: dark && !colorful
                  ? AppColors.lineOf(context)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  BrandTile(entry.icon, entry.color, size: 32),
                  const Spacer(),
                  Icon(Icons.north_east_rounded, size: 17, color: muted),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: text,
                ),
              ),
              const SizedBox(height: 4),
              if (data.value == null)
                Text(
                  _shortSubtitle[entry.icon] ?? entry.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, height: 1.35, color: muted),
                ),
              const Spacer(),
              if (data.value != null) ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    data.value!,
                    style: AppFonts.number(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: text,
                    ),
                  ),
                ),
                if (data.label != null)
                  Text(
                    data.label!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: muted),
                  ),
              ] else
                Icon(
                  switch (entry.icon) {
                    'coach' => Icons.task_alt_rounded,
                    'jobs' => Icons.work_outline_rounded,
                    'fonts' => Icons.font_download_outlined,
                    'widgets' => Icons.widgets_outlined,
                    _ => Icons.arrow_forward_rounded,
                  },
                  size: 26,
                  color: text.withValues(alpha: .7),
                ),
              if (data.spark.length >= 2) ...[
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) => Sparkline(
                    data.spark,
                    color: sparkColor,
                    height: 20,
                    width: constraints.maxWidth,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
