import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../coach/api.dart';
import '../home/home_data.dart';
import '../hub_cache.dart';
import '../hub_ui.dart';
import '../hub_widgets.dart';
import '../jobs/data.dart';
import '../revenue/play_data.dart';
import '../threads/api.dart' show readAdminKey;
import 'render.dart';

const widgetsColor = Color(0xFF344054);

/// Widgets: previews of every home-screen widget across modules, with one-tap pinning.
class WidgetsModule extends StatefulWidget {
  const WidgetsModule({super.key});
  @override
  State<WidgetsModule> createState() => _WidgetsModuleState();
}

class _WidgetsModuleState extends State<WidgetsModule> {
  CoachData? _coach;
  List<FeedJob>? _jobs;
  String? _error;
  bool _busy = false;
  String _category = 'all';
  String? _pinning;
  HomeGlance? _glance;
  PlayData? _play;
  final Map<String, String?> _native = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool updateWidgets = false}) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    final errors = <String>[];
    try {
      final raw =
          await HubCache.read('glance2') ?? await HubCache.read('glance');
      if (raw != null)
        _glance = HomeGlance.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _play = await cachedPlayData();
      await Future.wait([
        for (final name in const [
          'day',
          'label',
          'dash_downloads',
          'dash_revenue',
          'dash_accounts',
          'earn_total',
          'earn_period',
          'earned_value',
          'earned_split',
        ])
          HomeWidget.getWidgetData<String>(name).then<void>((value) {
            _native[name] = value;
          }),
      ]);
      if (mounted) setState(() {});
      final key = await readAdminKey();
      if (key != null && key.isNotEmpty) {
        await Future.wait([
          fetchCoach(key)
              .then<void>((data) {
                _coach = data;
              })
              .catchError((Object error) {
                errors.add('Coach: $error');
              }),
          fetchFeed(key)
              .then<void>((data) {
                _jobs = data;
              })
              .catchError((Object error) {
                errors.add('Jobs: $error');
              }),
        ]);
      }
      if (updateWidgets) {
        for (final widget in hubWidgets) {
          if (!_available(widget)) continue;
          try {
            await HubWidgets.renderWidget(widget, _face(widget));
          } catch (error) {
            errors.add('${widget.title}: $error');
          }
        }
      }
    } catch (e) {
      errors.add('$e'.replaceFirst('Exception: ', ''));
    }
    if (mounted)
      setState(() {
        _error = errors.isEmpty ? null : errors.join('\n');
        _busy = false;
      });
  }

  bool _available(HubWidget widget) => switch (widget.module) {
    'coach' => _coach != null,
    'jobs' => _jobs != null,
    _ => true,
  };

  Widget _face(HubWidget widget) {
    if (_coach != null) {
      switch (widget.key) {
        case 'w_coach_week':
          return WidgetFaces.coachWeek(_coach!);
        case 'w_coach_today':
          return WidgetFaces.coachToday(_coach!);
        case 'w_coach_heat':
          return WidgetFaces.coachHeat(_coach!);
      }
    }
    if (widget.key == 'w_jobs' && _jobs != null)
      return WidgetFaces.jobs(_jobs!);
    final glance = _glance;
    final value = switch (widget.key) {
      'w_admob' =>
        glance?.admobToday == null
            ? null
            : money(glance!.admobToday!, glance.admobCurrency),
      'w_play' =>
        glance?.playToday == null ? null : money(glance!.playToday!, 'USD'),
      'w_threads' => glance?.threads?.toString(),
      'w_telegram' => glance?.telegram?.toString(),
      'native_stats' => _native['day'],
      'native_dashboard' => _native['dash_downloads'],
      'native_earnings' => _native['earn_total'],
      'native_total' => _native['earned_value'],
      _ => null,
    };
    final detail = switch (widget.key) {
      'w_admob' || 'w_play' =>
        value == null
            ? null
            : (widget.key == 'w_play' && _play != null
                  ? 'Saved earnings · ${_play!.txs.length} report events'
                  : 'Latest saved earnings'),
      'w_threads' ||
      'w_telegram' => value == null ? null : (widget.key == 'w_threads' ? 'Views · last saved 7-day report' : 'Saved subscribers'),
      'native_stats' => _native['label'],
      'native_dashboard' =>
        _native['dash_revenue'] == null
            ? null
            : 'Revenue ${_native['dash_revenue']}',
      'native_earnings' => _native['earn_period'],
      'native_total' => _native['earned_split'],
      _ => null,
    };
    return WidgetFaces.snapshot(
      widget,
      value: value,
      detail: detail,
      series: switch (widget.key) {
        'w_admob' => glance?.admobWeek ?? const [],
        'w_play' => glance?.playWeek ?? const [],
        _ => const [],
      },
    );
  }

  Future<void> _pin(HubWidget widget) async {
    if (_pinning != null || _busy || !_available(widget)) return;
    setState(() => _pinning = widget.key);
    try {
      await HubWidgets.renderWidget(widget, _face(widget));
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName:
            'com.example.miui_icon_generator.${widget.provider}',
      );
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not add widget: $error')));
    } finally {
      if (mounted) setState(() => _pinning = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = hubWidgets.reversed
        .where((widget) => _category == 'all' || widget.module == _category)
        .toList();
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _load(updateWidgets: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            PageHeader(
              title: 'Widgets',
              subtitle: '${hubWidgets.length} home-screen widgets',
              actions: [
                HeaderButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Update widgets',
                  busy: _busy,
                  onTap: _pinning == null
                      ? () => _load(updateWidgets: true)
                      : null,
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              sliver: SliverToBoxAdapter(
                child: ChipRow<String>(
                  values: [
                    'all',
                    ...hubWidgets.map((widget) => widget.module).toSet(),
                  ],
                  value: _category,
                  label: (module) => widgetModuleLabels[module] ?? module,
                  onChanged: (module) => setState(() => _category = module),
                ),
              ),
            ),
            if (_error != null)
              SliverToBoxAdapter(
                child: HubStatus(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not update',
                  subtitle: _error,
                  actionLabel: 'Retry',
                  onAction: () => _load(updateWidgets: true),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final widget = visible[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.cells,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: AppColors.mutedOf(context)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: widget.size.width.clamp(0.0, 320.0),
                            ),
                            child: AspectRatio(
                              aspectRatio: widget.size.aspectRatio,
                              child: RepaintBoundary(
                                child: FittedBox(
                                  child: SizedBox(
                                    width: widget.size.width,
                                    height: widget.size.height,
                                    child: _face(widget),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonalIcon(
                            icon: _pinning == widget.key
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add_to_home_screen_rounded,
                                    size: 20,
                                  ),
                            label: const Text('Add widget'),
                            onPressed:
                                _busy || _pinning != null || !_available(widget)
                                ? null
                                : () => _pin(widget),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
