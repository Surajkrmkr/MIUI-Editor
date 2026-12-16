import 'package:path/path.dart' as p;
import 'package:theme_core/theme_core.dart';

import 'wallpaper_analysis.dart';

/// One digit is about 17 canvas units tall per 1.0 of `scale`, and a pair of
/// digits about as wide as one is tall.
double _digitHeight(LockElementSpec e) => 17 * e.scale;

const _widgetFamilies = {
  ElementType.gaugeSet: 'gaugeSet',
  ElementType.dayStrip: 'dayStrip',
  ElementType.countdownTicker: 'countdownTicker',
  ElementType.calendarGrid: 'calendarGrid',
  ElementType.notification: 'notification',
  ElementType.musicBg: 'music',
  ElementType.weatherTemp: 'weather',
  ElementType.shortcutSet: 'shortcutSet',
};

/// Layout warnings that need no rendering: digits that touch or leave the
/// screen, a heap of widget families, and widgets on the depth subject.
List<SpecIssue> compositionIssues(ThemeSpec spec, {String? baseDir}) {
  final issues = <SpecIssue>[];
  void warn(String code, String path, String message, String hint) =>
      issues.add(
        SpecIssue(
          code: code,
          path: path,
          message: message,
          hint: hint,
          severity: IssueSeverity.warning,
        ),
      );

  final els = spec.lockscreen.elements;
  int? hour, minute;
  final families = <String>{};
  for (var i = 0; i < els.length; i++) {
    final e = els[i];
    if (!e.isVisible) continue;
    if (e.type == ElementType.hourClock) hour ??= i;
    if (e.type == ElementType.minClock) minute ??= i;
    final family =
        _widgetFamilies[e.type] ?? (e.type.isContainer ? 'containerBG' : null);
    if (family != null) families.add(family);
  }

  if (hour != null && minute != null) {
    final a = els[hour], b = els[minute];
    final h = (_digitHeight(a) + _digitHeight(b)) / 2;
    final dx = (a.dx - b.dx).abs(), dy = (a.dy - b.dy).abs();
    final sideBySide = dx >= dy;
    if ((sideBySide && dy < .5 * h && dx < .95 * h) ||
        (!sideBySide && dx < .5 * h && dy < .95 * h)) {
      warn(
        'layout.clock_touch',
        '/lockscreen/elements/$minute',
        'Hour and minute are closer than one digit width, so they may touch '
            'or overlap.',
        sideBySide
            ? 'Move them at least ${(.95 * h).ceil()} units apart in dx, or '
                  'lower the scale.'
            : 'Move them at least ${(.95 * h).ceil()} units apart in dy, or '
                  'lower the scale.',
      );
    }
    for (final i in [hour, minute]) {
      final e = els[i];
      final reach = e.dx.abs() + .5 * _digitHeight(e);
      if (reach > 140) {
        warn(
          'layout.digits_off_screen',
          '/lockscreen/elements/$i',
          'The digits reach ${reach.round()} units from the centre; the '
              'screen ends at 138.',
          'Lower the scale or move them toward the centre.',
        );
      }
    }
  }

  if (families.length > 3) {
    warn(
      'layout.widget_heap',
      '/lockscreen/elements',
      '${families.length} widget families (${families.join(', ')}) make a '
          'heap, not one lockup with the clock.',
      'Keep one widget family beside the clock and leave the rest empty.',
    );
  }

  final assets = spec.lockscreen.assetsDir;
  if (assets != null && assets.isNotEmpty) {
    final dir = p.isAbsolute(assets)
        ? assets
        : baseDir == null
        ? null
        : p.normalize(p.join(baseDir, assets));
    final box = dir == null
        ? null
        : subjectBoxOfPath(p.join(dir, 'depth', 'depthLayer.png'));
    if (box != null) {
      for (var i = 0; i < els.length; i++) {
        final e = els[i];
        final t = e.type;
        final candidate =
            e.isVisible &&
            !t.isClock &&
            (_widgetFamilies.containsKey(t) ||
                t.isIcon ||
                t.isDateTime ||
                t == ElementType.batteryText);
        if (candidate && box.covers(e.dx, e.dy)) {
          warn(
            'layout.on_subject',
            '/lockscreen/elements/$i',
            '"${e.name}" sits on the depth subject.',
            'Move it into a calm band; only the digits may go behind the '
                'subject.',
          );
        }
      }
    }
  }
  return issues;
}
