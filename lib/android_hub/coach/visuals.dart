import 'package:flutter/material.dart';

import 'api.dart';

/// Per-habit colour and icon, shared by Coach screens and home-screen widgets.
Color habitColor(String id) => switch (id) {
      'jobs' => const Color(0xFF2E90FA),
      'learn' => const Color(0xFF7A5AF8),
      'english' => const Color(0xFFEE46BC),
      'themes' => const Color(0xFFF79009),
      'apps' => const Color(0xFF12B76A),
      'sugar' => const Color(0xFFF04438),
      _ => const Color(0xFF98A2B3),
    };

IconData habitIcon(String? id) => switch (id) {
      'work' || 'jobs' => Icons.work_outline_rounded,
      'school' || 'learn' => Icons.school_outlined,
      'mic' || 'english' => Icons.mic_none_rounded,
      'palette' || 'themes' => Icons.palette_outlined,
      'apps' => Icons.apps_rounded,
      'sugar' => Icons.icecream_outlined,
      'shield' => Icons.shield_outlined,
      _ => Icons.check_circle_outline_rounded,
    };

String dayKey(DateTime d) => d.toIso8601String().substring(0, 10);

List<DateTime> weekOf(DateTime today) {
  final start = today.subtract(Duration(days: today.weekday % 7)); // Sunday
  return [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
}

/// 0 = not logged, 1 = missed, 2 = done.
int dayState(CoachData d, Map<String, dynamic> h, String key) {
  final v = d.value(key, h['id'] as String);
  if (v == null) return 0;
  return CoachData.done(h, v) ? 2 : 1;
}

/// Best streak ever for a habit, from the loaded history.
int bestStreak(CoachData d, Map<String, dynamic> h) {
  final keys = d.days.keys.toList()..sort();
  var best = 0, run = 0;
  DateTime? prev;
  for (final k in keys) {
    final day = DateTime.parse(k);
    final ok = CoachData.done(h, d.value(k, h['id'] as String)) && d.value(k, h['id'] as String) != null;
    run = ok ? ((prev != null && day.difference(prev).inDays == 1) ? run + 1 : 1) : 0;
    if (ok) prev = day;
    if (run > best) best = run;
  }
  return best;
}

/// Sample-5 style: S M T W T F S with day numbers and check circles.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.d, required this.habit, this.onToday, this.dark = false});
  final CoachData d;
  final Map<String, dynamic> habit;
  final VoidCallback? onToday;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.parse(d.today);
    final c = habitColor(habit['id'] as String);
    final muted = dark ? Colors.white54 : Theme.of(context).colorScheme.onSurface.withValues(alpha: .55);
    return Row(children: [
      for (final day in weekOf(today))
        Expanded(
          child: GestureDetector(
            onTap: dayKey(day) == d.today ? onToday : null,
            child: Column(children: [
              Text('SMTWTFS'[day.weekday % 7], style: TextStyle(fontSize: 11, color: dayKey(day) == d.today ? c : muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              _DayDot(state: day.isAfter(today) ? -1 : dayState(d, habit, dayKey(day)), color: c, label: '${day.day}', isToday: dayKey(day) == d.today, dark: dark),
            ]),
          ),
        ),
    ]);
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.state, required this.color, required this.label, required this.isToday, required this.dark});
  final int state;
  final Color color;
  final String label;
  final bool isToday, dark;
  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : Theme.of(context).colorScheme.onSurface;
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == 2 ? color : state == 1 ? color.withValues(alpha: .12) : Colors.transparent,
        border: isToday && state != 2 ? Border.all(color: color, width: 2) : state == 1 ? Border.all(color: color.withValues(alpha: .5)) : null,
      ),
      child: state == 2
          ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
          : state == 1
              ? Icon(Icons.close_rounded, size: 16, color: color)
              : Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: state == -1 ? fg.withValues(alpha: .35) : fg)),
    );
  }
}

/// DayStamp style: habit rows × 7 day dots for this week.
class DayStampMatrix extends StatelessWidget {
  const DayStampMatrix({super.key, required this.d, this.accent = const Color(0xFFE5484D), this.dark = true, this.dense = false});
  final CoachData d;
  final Color accent;
  final bool dark, dense;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.parse(d.today);
    final week = weekOf(today);
    final fg = dark ? Colors.white : Theme.of(context).colorScheme.onSurface;
    final off = dark ? const Color(0xFF3A3A3C) : Theme.of(context).colorScheme.onSurface.withValues(alpha: .1);
    final dot = dense ? 13.0 : 16.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text('${_mon(week.first)} ${week.first.day} – ${week.last.day}', style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: dense ? 12 : 13.5))),
        for (final day in week)
          SizedBox(
            width: dot + 10,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(color: dayKey(day) == d.today ? off : null, borderRadius: BorderRadius.circular(4)),
                child: Text('SMTWTFS'[day.weekday % 7], style: TextStyle(color: fg, fontSize: dense ? 10.5 : 12)),
              ),
            ),
          ),
      ]),
      SizedBox(height: dense ? 6 : 10),
      for (final h in d.habits)
        Padding(
          padding: EdgeInsets.symmetric(vertical: dense ? 2.5 : 4),
          child: Row(children: [
            Icon(habitIcon(h['id'] as String), size: dense ? 13 : 15, color: fg),
            const SizedBox(width: 6),
            Expanded(child: Text('${h['name']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: dense ? 11.5 : 13))),
            for (final day in week)
              SizedBox(
                width: dot + 10,
                child: Center(
                  child: Container(
                    width: dot,
                    height: dot,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: !day.isAfter(today) && dayState(d, h, dayKey(day)) == 2 ? accent : off),
                  ),
                ),
              ),
          ]),
        ),
    ]);
  }
}

String _mon(DateTime d) => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1];

/// GitHub-style heatmap: columns = weeks, rows = weekdays. Intensity = share of habits done.
class HeatGrid extends StatelessWidget {
  const HeatGrid({super.key, required this.d, this.weeks = 26, this.habit, this.color = const Color(0xFF12B76A), this.cell = 10, this.dark = false});
  final CoachData d;
  final int weeks;
  final Map<String, dynamic>? habit;
  final Color color;
  final double cell;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.parse(d.today);
    final end = today.add(Duration(days: 6 - today.weekday % 7));
    final start = end.subtract(Duration(days: weeks * 7 - 1));
    final base = dark ? const Color(0xFF2C2C2E) : Theme.of(context).colorScheme.onSurface.withValues(alpha: .08);
    double level(DateTime day) {
      if (day.isAfter(today)) return -1;
      final hs = habit == null ? d.habits : [habit!];
      final done = hs.where((h) => dayState(d, h, dayKey(day)) == 2).length;
      return hs.isEmpty ? 0 : done / hs.length;
    }

    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var w = 0; w < weeks; w++)
        Padding(
          padding: EdgeInsets.only(right: cell * .25),
          child: Column(children: [
            for (var r = 0; r < 7; r++)
              Builder(builder: (_) {
                final day = start.add(Duration(days: w * 7 + r));
                final l = level(day);
                return Container(
                  width: cell,
                  height: cell,
                  margin: EdgeInsets.only(bottom: cell * .25),
                  decoration: BoxDecoration(
                    color: l < 0 ? Colors.transparent : l == 0 ? base : color.withValues(alpha: .25 + .75 * l),
                    borderRadius: BorderRadius.circular(cell * .25),
                    border: dayKey(day) == d.today ? Border.all(color: dark ? Colors.white : Colors.black54, width: 1.2) : null,
                  ),
                );
              }),
          ]),
        ),
    ]);
  }
}

