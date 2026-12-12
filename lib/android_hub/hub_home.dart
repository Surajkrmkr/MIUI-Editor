import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'admob/admob_module.dart';
import 'pinterest/pinterest_module.dart';
import 'app_lock.dart';
import 'funnel/funnel_module.dart';
import 'home/hub_home_v2.dart';
import 'hub_background.dart';
import 'hub_cache.dart';
import 'hub_ui.dart';
import 'purchase_alerts.dart';
import 'hub_widgets.dart';
import 'revenue/play_data.dart';
import 'revenue/play_revenue_module.dart';
import 'theme_stats/state/providers.dart' show themeModeProvider, dashboardProvider;
import 'theme_stats/theme_stats_module.dart';
import 'telegram/telegram_module.dart';
import 'threads/threads_module.dart';
import 'jobs/jobs_module.dart';
import 'coach/coach_module.dart';
import 'fonts_hub/fonts_module.dart';
import 'widgets_hub/widgets_module.dart';

/// Root of the Android build: only the four dashboards, no editor modules.
/// One theme (Theme Stats' design system) and one light/dark setting for all of it.
class AndroidHubApp extends ConsumerWidget {
  const AndroidHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Team Shadow',
        debugShowCheckedModeBanner: false,
        themeMode: ref.watch(themeModeProvider),
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        builder: (context, child) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
              statusBarBrightness: dark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: AppColors.bgOf(context),
              systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            ),
            child: AppLockGate(child: child ?? const SizedBox()),
          );
        },
        home: const _Splash(),
      );
}

// ───────────────────────────── Splash ─────────────────────────────

/// Short branded splash. Always dark so it continues the native launch screen.
class _Splash extends StatefulWidget {
  const _Splash();
  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, a, _) => FadeTransition(opacity: a, child: const HubHomeV2()),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: _c, curve: const Interval(0, .7, curve: Curves.easeOut));
    final text = CurvedAnimation(parent: _c, curve: const Interval(.35, 1, curve: Curves.easeOut));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: AppColors.darkBg),
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FadeTransition(
              opacity: fade,
              child: ScaleTransition(
                scale: Tween(begin: .82, end: 1.0).animate(scale),
                // The app's own logo, with a soft glow behind it.
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.accentOf(context).withValues(alpha: .16), blurRadius: 24, spreadRadius: 0)],
                  ),
                  child: Image.asset('assets/hub_icons/app_logo.png', filterQuality: FilterQuality.high),
                ),
              ),
            ),
            const SizedBox(height: 26),
            FadeTransition(
              opacity: text,
              child: Column(children: [
                const Text('Team Shadow', style: TextStyle(color: AppColors.darkText, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
                const SizedBox(height: 6),
                Text('Themes · Threads · Telegram · AdMob · Play',style: TextStyle(color: AppColors.darkMuted, fontSize: 13, letterSpacing: .2)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ───────────────────────────── Home ─────────────────────────────

class _Module {
  const _Module(this.title, this.subtitle, this.icon, this.color, this.builder);
  final String title, subtitle, icon;
  final Color color;
  final Widget Function() builder;
}

const _modules = [
  _Module('Coach', 'Daily plan, streaks, learning and English practice', 'coach', coachColor, CoachModule.new),
  _Module('Theme Stats', 'Xiaomi theme downloads and earnings', 'xiaomi', Color(0xFFFF6900), ThemeStatsModule.new),
  _Module('Threads', 'Posts, reach and link clicks', 'threads', Color(0xFF000000), ThreadsModule.new),
  _Module('Telegram', 'Scheduled and published channel posts', 'telegram', Color(0xFF26A5E4), TelegramModule.new),
  _Module('Pinterest', 'Pins, saves and store clicks', 'pinterest', Color(0xFFE60023), PinterestModule.new),
  _Module('AdMob', 'Ad earnings, eCPM and apps', 'googleadmob', Color(0xFFEA4335), AdMobModule.new),
  _Module('Play Console', 'Sales, subscriptions and refunds', 'googleplay', Color(0xFF1A73E8), PlayRevenueModule.new),
  _Module('Widgets', 'Home-screen widgets from every module', 'widgets', widgetsColor, WidgetsModule.new),
  _Module('Job Hunt', 'Pipeline, job search and AI resume tailoring', 'jobs', jobsColor, JobsModule.new),
  _Module('Fonts', 'Daily font uploads, previews, languages and collections', 'fonts', fontsColor, FontsModule.new),
  _Module('WallRio Funnel', 'Paywall funnel, offers and revenue', 'funnel', Color(0xFF12B76A), FunnelModule.new),
];

/// Official brand mark on its brand colour.
class BrandTile extends StatelessWidget {
  const BrandTile(this.icon, this.color, {super.key, this.size = 50});
  final String icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * .3),
          border: color.computeLuminance() < .05 ? Border.all(color: Colors.white.withValues(alpha: .16)) : null,
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          'assets/hub_icons/$icon.svg',
          width: size * .5,
          height: size * .5,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      );
}

class HubHome extends ConsumerStatefulWidget {
  const HubHome({super.key});
  @override
  ConsumerState<HubHome> createState() => _HubHomeState();
}

class _HubHomeState extends ConsumerState<HubHome> {
  ({double today, double yesterday, String currency})? _admob;
  ({double today, double yesterday})? _play;
  int? _threads;
  int? _telegram;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _restore().then((_) => _refresh());
    HubBackground.schedule();
    PurchaseAlerts.resume();
  }

  Future<void> _restore() async {
    final raw = await HubCache.read('glance');
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        final a = j['admob'] as Map<String, dynamic>?, p = j['play'] as Map<String, dynamic>?;
        _admob = a == null ? null : (today: (a['t'] as num).toDouble(), yesterday: (a['y'] as num).toDouble(), currency: a['c'] as String);
        _play = p == null ? null : (today: (p['t'] as num).toDouble(), yesterday: (p['y'] as num).toDouble());
        _threads = j['threads'] as int?;
        _telegram = j['telegram'] as int?;
      });
    } catch (_) {}
  }

  void _save() => HubCache.write(
        'glance',
        jsonEncode({
          'admob': _admob == null ? null : {'t': _admob!.today, 'y': _admob!.yesterday, 'c': _admob!.currency},
          'play': _play == null ? null : {'t': _play!.today, 'y': _play!.yesterday},
          'threads': _threads,
          'telegram': _telegram,
        }),
      );

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future.wait([
      // A failed refresh (offline, signed out) keeps the saved number instead of blanking it.
      admobGlance().then((v) => mounted && v != null ? setState(() => _admob = v) : null),
      threadsGlance().then((v) => mounted && v != null ? setState(() => _threads = v) : null),
      telegramGlance().then((v) => mounted && v != null ? setState(() => _telegram = v) : null),
      loadPlayData().then<void>((d) {
        final t = PlayData.today();
        if (mounted) {
          setState(() => _play = (
                today: d.revenue(t, PlayData.dayOffset(1)),
                yesterday: d.revenue(PlayData.dayOffset(-1), t),
              ));
        }
      }).catchError((Object _) {}),
    ]);
    if (mounted) setState(() => _loading = false);
    _save();
    HubBackground.updateWidget(Summary(
      admob: _admob?.today,
      admobYesterday: _admob?.yesterday,
      admobCurrency: _admob?.currency ?? 'USD',
      play: _play?.today,
      playYesterday: _play?.yesterday,
    ));
  }

  Future<void> _settings(BuildContext context) async {
    final summary = await HubBackground.summaryEnabled();
    final alerts = await PurchaseAlerts.enabled();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => _SettingsSheet(summaryOn: summary, alertsOn: alerts),
    );
    if (mounted) setState(() {});
  }

  Future<void> _open(_Module m) async {
    await Navigator.of(context).push(HubModuleRevealRoute(reducedMotion: MediaQuery.disableAnimationsOf(context), builder: (_) => HubModuleTheme(module: m.icon, child: m.builder())));
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    const next = {ThemeMode.system: ThemeMode.light, ThemeMode.light: ThemeMode.dark, ThemeMode.dark: ThemeMode.system};
    final modeIcon = switch (mode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
    };
    final themes = ref.watch(dashboardProvider).value;
    final usd = _admob == null || _admob!.currency == 'USD';
    final hasMoney = _admob != null || _play != null;
    final double today = (usd ? (_admob?.today ?? 0.0) : 0.0) + (_play?.today ?? 0.0);
    final double yesterday = (usd ? (_admob?.yesterday ?? 0.0) : 0.0) + (_play?.yesterday ?? 0.0);

    // Right-hand number on each card.
    (String, String)? glance(_Module m) => switch (m.icon) {
          'xiaomi' => themes == null || themes.lastDay == null ? null : (Fmt.compact(themes.lastDayValue), 'downloads, latest day'),
          'threads' => _threads == null ? null : (compactNum(_threads!), 'views, 7 days'),
          'telegram' => _telegram == null ? null : (compactNum(_telegram!), 'subscribers'),
          'googleadmob' => _admob == null ? null : (money(_admob!.today, _admob!.currency), 'today'),
          'funnel' => null,
          _ => _play == null ? null : (money(_play!.today, 'USD'), 'today'),
        };

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.accentOf(context),
        backgroundColor: AppColors.cardOf(context),
        edgeOffset: 100,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            PageHeader(
              title: 'Team Shadow',
              subtitle: DateFormat('EEEE, d MMMM').format(DateTime.now()),
              actions: [
                HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', busy: _loading, onTap: _refresh),
                HeaderButton(icon: modeIcon, tooltip: 'Theme', onTap: () => ref.read(themeModeProvider.notifier).setMode(next[mode]!)),
                HeaderButton(icon: Icons.tune_rounded, tooltip: 'Settings', onTap: () => _settings(context)),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              sliver: SliverList.list(children: [
                if (hasMoney)
                  FadeSlideIn(
                    child: Panel(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        HeroStat(
                          label: 'Earned today',
                          value: money(today, 'USD'),
                          change: pctChange(today, yesterday),
                          changeLabel: 'vs yesterday (${money(yesterday, 'USD')})',
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        if (_admob != null) StatLine(label: 'AdMob', value: money(_admob!.today, _admob!.currency), dot: const Color(0xFFEA4335)),
                        if (_play != null) StatLine(label: 'Google Play', value: money(_play!.today, 'USD'), dot: const Color(0xFF1A73E8)),
                      ]),
                    ),
                  ),
                const SectionTitle('Dashboards'),
                for (final (i, m) in _modules.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 60 * i),
                      child: Panel(
                        onTap: () => _open(m),
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          BrandTile(m.icon, m.color),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(m.title, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: AppColors.textOf(context))),
                              const SizedBox(height: 2),
                              Caption(m.subtitle),
                            ]),
                          ),
                          const SizedBox(width: 10),
                          if (glance(m) case final g?)
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(g.$1, style: AppFonts.number(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
                              Text(g.$2, style: TextStyle(fontSize: 10.5, color: AppColors.mutedOf(context))),
                            ])
                          else
                            Icon(Icons.chevron_right_rounded, color: AppColors.mutedOf(context)),
                        ]),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const Caption('AdMob figures are estimates. Play figures are before tax and Google\'s fee, and can lag by a day.', align: TextAlign.center),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// The modules in home-screen order, for the redesigned home.
List<({String title, String subtitle, String icon, Color color, Widget Function() builder})> get hubModuleEntries => [
      for (final m in _modules) (title: m.title, subtitle: m.subtitle, icon: m.icon, color: m.color, builder: m.builder),
    ];

/// The settings sheet (app lock, daily summary, purchase alerts).
Future<void> showHubSettingsSheet(BuildContext context) async {
  final summary = await HubBackground.summaryEnabled();
  final alerts = await PurchaseAlerts.enabled();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    builder: (_) => _SettingsSheet(summaryOn: summary, alertsOn: alerts),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.summaryOn, required this.alertsOn});
  final bool summaryOn, alertsOn;
  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late bool _summary = widget.summaryOn;
  late bool _alerts = widget.alertsOn;
  String? _note, _alertNote;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textOf(context))),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: appLockEnabled,
              builder: (_, on, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('App lock'),
                subtitle: const Caption('Ask for fingerprint or screen lock when opening the app'),
                value: on,
                onChanged: setAppLock,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Daily summary'),
              subtitle: Caption(_note ?? 'A notification at 9:00 with yesterday\'s earnings'),
              value: _summary,
              onChanged: (v) async {
                final ok = await HubBackground.setSummary(v);
                if (!mounted) return;
                setState(() {
                  _summary = ok && v;
                  _note = ok ? null : 'Notifications are blocked for this app in system settings.';
                });
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Purchase alerts'),
              subtitle: Caption(_alertNote ?? 'A notification the moment someone buys, renews or cancels'),
              value: _alerts,
              onChanged: (v) async {
                setState(() => _alertNote = v ? 'Turning on…' : null);
                String? err;
                if (v) {
                  err = await PurchaseAlerts.enable();
                } else {
                  await PurchaseAlerts.disable();
                }
                if (!mounted) return;
                setState(() {
                  _alerts = v && err == null;
                  _alertNote = err;
                });
              },
            ),
            const SizedBox(height: 4),
            const Caption('Earnings widget: long-press the home screen, choose Widgets, then Team Shadow.'),
          ]),
        ),
      );
}
