import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../coach/api.dart';
import '../coach/visuals.dart';
import '../jobs/data.dart';
import '../theme_stats/core/app_theme.dart';
import '../theme_stats/ui/widgets.dart' show Sparkline;

/// Home-screen widgets for every module. Each is drawn in Flutter, saved as a PNG,
/// and shown by a small Android provider (see android/.../HubImageWidgets.kt).
class HubWidget {
  const HubWidget(
    this.provider,
    this.key,
    this.title,
    this.size,
    this.cells, {
    this.module = 'coach',
    this.image = true,
  });
  final String provider, key, title, cells;
  final String module;
  final bool image;
  final Size size;
}

const hubWidgets = [
  HubWidget(
    'CoachWeekWidget',
    'w_coach_week',
    'Habit week (dot matrix)',
    Size(360, 300),
    '4 × 3',
  ),
  HubWidget(
    'CoachTodayWidget',
    'w_coach_today',
    'Today\'s habits',
    Size(170, 170),
    '2 × 2',
  ),
  HubWidget(
    'CoachHeatWidget',
    'w_coach_heat',
    'Check-in heatmap',
    Size(170, 170),
    '2 × 2',
  ),
  HubWidget(
    'JobsPipelineWidget',
    'w_jobs',
    'Job pipeline',
    Size(360, 170),
    '4 × 2',
    module: 'jobs',
  ),
  HubWidget(
    'StatsWidgetProvider',
    'native_stats',
    'Daily theme downloads',
    Size(170, 170),
    '2 × 2',
    module: 'xiaomi',
    image: false,
  ),
  HubWidget(
    'StatsDashboardWidgetProvider',
    'native_dashboard',
    'Theme dashboard',
    Size(360, 170),
    '4 × 2',
    module: 'xiaomi',
    image: false,
  ),
  HubWidget(
    'StatsEarningsWidgetProvider',
    'native_earnings',
    'Theme earnings',
    Size(260, 170),
    '3 × 2',
    module: 'xiaomi',
    image: false,
  ),
  HubWidget(
    'EarnedWidgetProvider',
    'native_total',
    'Combined earnings',
    Size(260, 170),
    '3 × 2',
    module: 'home',
    image: false,
  ),
  HubWidget(
    'AdMobRevenueWidget',
    'w_admob',
    'AdMob revenue pulse',
    Size(360, 170),
    '4 × 2',
    module: 'googleadmob',
  ),
  HubWidget(
    'PlaySalesWidget',
    'w_play',
    'Play sales pulse',
    Size(360, 170),
    '4 × 2',
    module: 'googleplay',
  ),
  HubWidget(
    'ThreadsAudienceWidget',
    'w_threads',
    'Threads weekly reach',
    Size(170, 170),
    '2 × 2',
    module: 'threads',
  ),
  HubWidget(
    'TelegramAudienceWidget',
    'w_telegram',
    'Telegram audience',
    Size(170, 170),
    '2 × 2',
    module: 'telegram',
  ),
  HubWidget(
    'PinterestShortcutWidget',
    'w_pinterest',
    'Pinterest shortcut',
    Size(170, 170),
    '2 × 2',
    module: 'pinterest',
  ),
  HubWidget(
    'FunnelShortcutWidget',
    'w_funnel',
    'Revenue funnel shortcut',
    Size(360, 170),
    '4 × 2',
    module: 'funnel',
  ),
  HubWidget(
    'FontsShortcutWidget',
    'w_fonts',
    'Font studio shortcut',
    Size(170, 170),
    '2 × 2',
    module: 'fonts',
  ),
  HubWidget(
    'WidgetLibraryShortcutWidget',
    'w_library',
    'Widget library shortcut',
    Size(170, 170),
    '2 × 2',
    module: 'widgets',
  ),
];

const widgetModuleLabels = {
  'all': 'All',
  'coach': 'Coach',
  'jobs': 'Jobs',
  'xiaomi': 'Theme Stats',
  'home': 'Overview',
  'googleadmob': 'AdMob',
  'googleplay': 'Play Console',
  'threads': 'Threads',
  'telegram': 'Telegram',
  'pinterest': 'Pinterest',
  'funnel': 'Funnel',
  'fonts': 'Fonts',
  'widgets': 'Widgets',
};

final _widgetTheme = buildTheme(Brightness.dark);

Widget _frame(Widget child, {EdgeInsets padding = const EdgeInsets.all(14)}) =>
    MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: _widgetTheme,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );

/// The widget faces, also used as previews in the Widgets module.
abstract final class WidgetFaces {
  static Widget snapshot(
    HubWidget widget, {
    String? value,
    String? detail,
    List<double> series = const [],
  }) {
    final ink = widget.image ? AppColors.text : AppColors.darkText;
    final tone = !widget.image
        ? AppColors.darkCard
        : switch (widget.module) {
            'googleadmob' => AppColors.coral,
            'googleplay' || 'telegram' => AppColors.sky,
            'pinterest' => const Color(0xFFF7C6D9),
            'threads' => const Color(0xFFE1D8ED),
            'fonts' => const Color(0xFFFFE7A3),
            'funnel' => const Color(0xFFB9EBD9),
            _ => AppColors.lime,
          };
    final icon = switch (widget.module) {
      'googleadmob' || 'home' => Icons.account_balance_wallet_rounded,
      'googleplay' => Icons.shopping_bag_rounded,
      'threads' => Icons.alternate_email_rounded,
      'telegram' => Icons.send_rounded,
      'pinterest' => Icons.push_pin_rounded,
      'fonts' => Icons.font_download_rounded,
      'funnel' => Icons.filter_alt_rounded,
      'xiaomi' => Icons.download_rounded,
      'jobs' => Icons.work_rounded,
      'coach' => Icons.task_alt_rounded,
      _ => Icons.widgets_rounded,
    };
    final shortcut = const {
      'pinterest',
      'funnel',
      'fonts',
      'widgets',
    }.contains(widget.module);
    final wide = widget.size.aspectRatio > 1.5;
    final face = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 24, color: ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.image
                    ? widgetModuleLabels[widget.module] ?? widget.title
                    : widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            if (wide)
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: ink.withValues(alpha: .6),
              ),
          ],
        ),
        const Spacer(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value ??
                          (shortcut
                              ? (widget.module == 'fonts' ? 'Aa' : 'Explore')
                              : '—'),
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail ??
                        (shortcut
                            ? switch (widget.module) {
                                'pinterest' => 'Pins & saves',
                                'funnel' => 'Paywall & conversions',
                                'fonts' => 'Daily uploads',
                                _ => 'Your widget collection',
                              }
                            : 'No saved data yet'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.25,
                      color: ink.withValues(alpha: .7),
                    ),
                  ),
                ],
              ),
            ),
            if (wide && series.length >= 2) ...[
              const SizedBox(width: 12),
              Sparkline(
                series,
                color: widget.image ? AppColors.accent : AppColors.darkAccent,
                width: 100,
                height: 42,
              ),
            ] else if (!wide)
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: ink.withValues(alpha: .6),
              ),
          ],
        ),
      ],
    );
    return MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: _widgetTheme,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tone,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(24),
                  topRight: const Radius.circular(24),
                  bottomLeft: const Radius.circular(24),
                  bottomRight: Radius.circular(shortcut ? 8 : 24),
                ),
              ),
              child: face,
            ),
          ),
        ),
      ),
    );
  }

  static Widget coachWeek(CoachData d) =>
      _frame(DayStampMatrix(d: d, dense: true));

  static Widget coachToday(CoachData d) {
    final pending = d.habits
        .where((h) => dayState(d, h, d.today) != 2)
        .toList();
    final done = d.habits.length - pending.length;
    return _frame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$done/${d.habits.length} today',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          for (final h in pending.take(3))
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: habitColor(h['id'] as String),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.circle_outlined,
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${h['name']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (pending.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'All done ✅',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
      padding: const EdgeInsets.all(12),
    );
  }

  static Widget coachHeat(CoachData d) {
    final checkins = d.days.keys.fold<int>(
      0,
      (n, k) => n + d.habits.where((h) => dayState(d, h, k) == 2).length,
    );
    return _frame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coach',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          Text(
            '$checkins check-ins',
            style: const TextStyle(color: Colors.white60, fontSize: 11.5),
          ),
          const Spacer(),
          FittedBox(
            child: HeatGrid(
              d: d,
              weeks: 12,
              cell: 10,
              dark: true,
              color: AppColors.darkAccent,
            ),
          ),
        ],
      ),
    );
  }

  static Widget jobs(List<FeedJob> jobs) {
    int n(Set<String> s) => jobs.where((j) => s.contains(j.status)).length;
    final cells = [
      ('New', n({'new'}), const Color(0xFF0A66C2)),
      (
        'Applied',
        n({'applied', 'screening', 'interview', 'offer', 'rejected'}),
        const Color(0xFF2E90FA),
      ),
      ('Interview', n({'interview'}), const Color(0xFFF79009)),
      ('Offer', n({'offer'}), const Color(0xFF12B76A)),
      ('Rejected', n({'rejected'}), const Color(0xFFF04438)),
    ];
    return _frame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Job Hunt',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              for (final (l, v, c) in cells)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$v',
                        style: TextStyle(
                          color: c,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

abstract final class HubWidgets {
  static Future<void> renderWidget(HubWidget widget, Widget face) async {
    if (widget.image)
      await HomeWidget.renderFlutterWidget(
        face,
        key: widget.key,
        logicalSize: widget.size,
      );
    await HomeWidget.updateWidget(androidName: widget.provider);
  }

  static Future<void> _render(
    String key,
    String provider,
    Widget w,
    Size size,
  ) async {
    try {
      await HomeWidget.renderFlutterWidget(w, key: key, logicalSize: size);
      await HomeWidget.updateWidget(androidName: provider);
    } catch (_) {
      // Widgets are best-effort; never break the app.
    }
  }

  static Future<void> renderCoach(CoachData d) async {
    await _render(
      'w_coach_week',
      'CoachWeekWidget',
      WidgetFaces.coachWeek(d),
      hubWidgets[0].size,
    );
    await _render(
      'w_coach_today',
      'CoachTodayWidget',
      WidgetFaces.coachToday(d),
      hubWidgets[1].size,
    );
    await _render(
      'w_coach_heat',
      'CoachHeatWidget',
      WidgetFaces.coachHeat(d),
      hubWidgets[2].size,
    );
  }

  static Future<void> renderJobs(List<FeedJob> jobs) => _render(
    'w_jobs',
    'JobsPipelineWidget',
    WidgetFaces.jobs(jobs),
    hubWidgets[3].size,
  );
}
