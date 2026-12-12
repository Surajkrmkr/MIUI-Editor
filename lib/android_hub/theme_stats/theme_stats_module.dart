import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'data/background_sync.dart';
import 'data/stats_db.dart';
import 'state/providers.dart';
import 'ui/earnings_page.dart';
import 'ui/floating_nav_bar.dart';
import 'ui/onboarding_screen.dart';
import 'ui/overview_page.dart';
import 'ui/reports_page.dart';
import 'ui/settings_page.dart';
import 'ui/themes_page.dart';

/// Entry point used by the Android hub. The DB provider is overridden at the app
/// root (see [openThemeStatsDb]); this widget gives the module its own Navigator
/// and the Theme Stats look.
Future<StatsDb> openThemeStatsDb() async {
  final db = await StatsDb.open();
  try {
    await BackgroundSync.init();
  } catch (_) {}
  return db;
}

class ThemeStatsModule extends ConsumerStatefulWidget {
  const ThemeStatsModule({super.key});
  @override
  ConsumerState<ThemeStatsModule> createState() => _ThemeStatsModuleState();
}

class _ThemeStatsModuleState extends ConsumerState<ThemeStatsModule> {
  final _nav = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // Theme comes from the hub's MaterialApp, so every module looks the same.
    return NavigatorPopHandler(
        onPopWithResult: (_) => _nav.currentState?.maybePop(),
        child: Navigator(
          key: _nav,
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (_) => const _Gate(),
          ),
        ),
    );
  }
}

/// No splash: straight to the dashboard, or to sign-in on first run. After the
/// first sync finishes on the sign-in screen, moves on to the dashboard.
class _Gate extends ConsumerStatefulWidget {
  const _Gate();
  @override
  ConsumerState<_Gate> createState() => _GateState();
}

class _GateState extends ConsumerState<_Gate> {
  bool? _home;

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesProvider);
    ref.listen(syncProvider, (prev, next) {
      if (prev?.running == true && !next.running && (ref.read(profilesProvider).value ?? const []).isNotEmpty) {
        setState(() => _home = true);
      }
    });
    if (_home == null) {
      if (profiles.isLoading && !profiles.hasValue) return const Scaffold(body: SizedBox.shrink());
      _home = (profiles.value ?? const []).isNotEmpty;
    }
    return _home! ? const HomeShell() : const OnboardingScreen();
  }
}

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;
  static bool _didInitialSync = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_didInitialSync) {
        _didInitialSync = true;
        ref.read(syncProvider.notifier).run(interactive: false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background sync may have written new rows while the app was hidden.
    if (state == AppLifecycleState.resumed) {
      ref.read(dataVersionProvider.notifier).bump();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(syncProvider, (prev, next) {
      if (prev?.running == true && !next.running && next.message != null && next.message!.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.message!), duration: const Duration(seconds: 2)));
      }
    });
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _tab,
        children: [
          for (final (i, page) in const [
            OverviewPage(),
            ReportsPage(),
            ThemesPage(),
            EarningsPage(),
            SettingsPage(),
          ].indexed)
            // Fade the incoming tab in; IndexedStack keeps each tab's scroll position.
            AnimatedOpacity(
              opacity: i == _tab ? 1 : 0,
              duration: Motion.medium,
              curve: Motion.curve,
              child: page,
            ),
        ],
      ),
      bottomNavigationBar: FloatingPillNavBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          FloatingPillNavItem(icon: Icons.space_dashboard_outlined, selectedIcon: Icons.space_dashboard_rounded, label: 'Overview'),
          FloatingPillNavItem(icon: Icons.bar_chart_rounded, label: 'Reports'),
          FloatingPillNavItem(icon: Icons.palette_outlined, selectedIcon: Icons.palette_rounded, label: 'Themes'),
          FloatingPillNavItem(icon: Icons.account_balance_wallet_outlined, selectedIcon: Icons.account_balance_wallet_rounded, label: 'Earnings'),
          FloatingPillNavItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: 'Settings'),
        ],
      ),
    );
  }
}
