import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme_stats/core/app_theme.dart';
import 'theme_stats/ui/floating_nav_bar.dart';
import 'theme_stats/ui/widgets.dart';

// One design system for the whole Android hub: Theme Stats' tokens and widgets.
export 'theme_stats/core/app_theme.dart';
export 'theme_stats/ui/floating_nav_bar.dart';
export 'theme_stats/ui/widgets.dart';

class HubModuleRevealRoute extends PageRouteBuilder<void> {
  HubModuleRevealRoute({
    required WidgetBuilder builder,
    Offset? origin,
    bool reducedMotion = false,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionDuration: reducedMotion
             ? Duration.zero
             : const Duration(milliseconds: 480),
         reverseTransitionDuration: reducedMotion
             ? Duration.zero
             : const Duration(milliseconds: 320),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final skipMotion =
               reducedMotion ||
               MediaQuery.disableAnimationsOf(context) ||
               animation.value >= 1;
           final curve = animation.status == AnimationStatus.reverse
               ? Curves.easeInCubic
               : Motion.emphasized;
           return ClipPath(
             clipBehavior: skipMotion ? Clip.none : Clip.antiAlias,
             clipper: _ModuleRevealClipper(
               origin: origin,
               progress: skipMotion
                   ? 1
                   : curve.transform(animation.value.clamp(0.0, 1.0)),
             ),
             child: RepaintBoundary(child: child),
           );
         },
       );
}

class _ModuleRevealClipper extends CustomClipper<Path> {
  const _ModuleRevealClipper({required this.origin, required this.progress});
  final Offset? origin;
  final double progress;

  @override
  Path getClip(Size size) {
    final center = Offset(
      (origin?.dx ?? size.width / 2).clamp(0.0, size.width),
      (origin?.dy ?? size.height * .82).clamp(0.0, size.height),
    );
    final horizontal = math.max(center.dx, size.width - center.dx);
    final vertical = math.max(center.dy, size.height - center.dy);
    final radius =
        math.sqrt(horizontal * horizontal + vertical * vertical) * progress;
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(_ModuleRevealClipper oldClipper) =>
      oldClipper.origin != origin || oldClipper.progress != progress;
}

class HubModuleTheme extends StatelessWidget {
  const HubModuleTheme({super.key, required this.module, required this.child});
  final String module;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: buildTheme(Theme.of(context).brightness, switch (module) {
      'coach' => const Color(0xFF48732D),
      'jobs' => const Color(0xFF007D83),
      'xiaomi' => const Color(0xFFB75237),
      'threads' => const Color(0xFF6E596D),
      'telegram' => const Color(0xFF176BA0),
      'pinterest' => const Color(0xFFB32750),
      'googleadmob' => const Color(0xFFAE4940),
      'googleplay' => const Color(0xFF236A9F),
      'funnel' => const Color(0xFF007F68),
      'fonts' => const Color(0xFF91632B),
      'widgets' => const Color(0xFF736A2C),
      _ => AppColors.accent,
    }),
    child: child,
  );
}

/// Header button that returns to the hub home from any module page.
Widget hubHomeButton(BuildContext context) => HeaderButton(
  icon: Icons.apps_rounded,
  tooltip: 'Hub',
  onTap: () => Navigator.of(context, rootNavigator: true).maybePop(),
);

class HubTab {
  const HubTab({
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.page,
  });
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final Widget page;
}

/// Every module uses this: tabs in an IndexedStack with the floating pill nav.
class HubShell extends StatefulWidget {
  const HubShell({super.key, required this.tabs, this.onTab});
  final List<HubTab> tabs;
  final ValueChanged<int>? onTab;
  @override
  State<HubShell> createState() => _HubShellState();
}

class _HubShellState extends State<HubShell> {
  int _i = 0;
  final Set<int> _visited = {0};

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: IndexedStack(
      index: _i,
      children: [
        for (final (index, tab) in widget.tabs.indexed)
          TickerMode(
            enabled: index == _i,
            child: _visited.contains(index)
                ? tab.page
                : const SizedBox.shrink(),
          ),
      ],
    ),
    bottomNavigationBar: FloatingPillNavBar(
      currentIndex: _i,
      onTap: (i) {
        setState(() {
          _i = i;
          _visited.add(i);
        });
        widget.onTab?.call(i);
      },
      items: [
        for (final t in widget.tabs)
          FloatingPillNavItem(
            icon: t.icon,
            selectedIcon: t.selectedIcon,
            label: t.label,
          ),
      ],
    ),
  );
}

/// Standard page: collapsing header + padded list, pull to refresh.
class HubPage extends StatelessWidget {
  const HubPage({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.children,
    this.onRefresh,
  });
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        PageHeader(
          title: title,
          subtitle: subtitle,
          actions: actions,
          hubButton: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
    if (onRefresh == null) return scroll;
    return RefreshIndicator(
      color: AppColors.accentOf(context),
      backgroundColor: AppColors.cardOf(context),
      edgeOffset: 100,
      onRefresh: onRefresh!,
      child: scroll,
    );
  }
}

/// Small coloured label.
class TagPill extends StatelessWidget {
  const TagPill(this.text, this.color, {super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Label, value and a proportional bar.
class BarRow extends StatelessWidget {
  const BarRow({
    super.key,
    required this.label,
    required this.value,
    required this.fraction,
    this.hint,
    this.color,
  });
  final String label, value;
  final String? hint;
  final double fraction;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textOf(context),
                ),
              ),
            ),
            Text(
              value,
              style: AppFonts.number(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textOf(context),
              ),
            ),
          ],
        ),
        if (hint != null) Caption(hint!),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: AppColors.pillBgOf(context),
            valueColor: AlwaysStoppedAnimation(
              color ?? AppColors.accentOf(context),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Centered message used while loading or after an error.
class HubStatus extends StatelessWidget {
  const HubStatus({
    super.key,
    this.loading = false,
    this.icon = Icons.info_outline_rounded,
    this.title = '',
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });
  final bool loading;
  final IconData icon;
  final String title;
  final String? subtitle, actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingSkeleton();
    return EmptyState(
      icon: icon,
      title: title,
      subtitle: subtitle,
      action: actionLabel == null
          ? null
          : FilledButton(onPressed: onAction, child: Text(actionLabel!)),
    );
  }
}
