import 'package:flutter/material.dart';

import '../hub_ui.dart';
import 'api.dart';
import 'visuals.dart';

/// Stats: at-a-glance tiles, DayStamp week matrix, 26-week heatmap, highlights, best weekday.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key, required this.d, required this.onLog, required this.onRefresh});
  final CoachData d;
  final Future<void> Function(Map<String, dynamic>) onLog;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final today = DateTime.parse(d.today);
    final keys = [for (var i = 0; i < 30; i++) dayKey(today.subtract(Duration(days: i)))];
    final checkins = d.days.values.fold<int>(0, (n, day) {
      final vals = ((day as Map)['values'] as Map?) ?? {};
      return n + d.habits.where((h) => vals.containsKey(h['id']) && CoachData.done(h, vals[h['id']] as num?)).length;
    });
    final perfect = d.days.keys.where((k) => d.habits.every((h) => dayState(d, h, k) == 2)).length;
    final topStreak = d.habits.fold<int>(0, (m, h) => ((d.streaks[h['id']] as num?)?.toInt() ?? 0) > m ? (d.streaks[h['id']] as num).toInt() : m);
    double rate(Map<String, dynamic> h) => keys.where((k) => dayState(d, h, k) == 2).length / keys.length;
    final ranked = [...d.habits]..sort((a, b) => rate(a).compareTo(rate(b)));
    final weakest = ranked.isEmpty ? null : ranked.first;
    final longest = d.habits.isEmpty ? null : (d.habits.toList()..sort((a, b) => bestStreak(d, b).compareTo(bestStreak(d, a)))).first;
    final byWeekday = List<double>.generate(7, (wd) {
      final days = d.days.keys.map(DateTime.parse).where((x) => x.weekday % 7 == wd).toList();
      if (days.isEmpty || d.habits.isEmpty) return 0;
      final s = days.map((x) => d.habits.where((h) => dayState(d, h, dayKey(x)) == 2).length / d.habits.length).reduce((a, b) => a + b);
      return s / days.length;
    });
    final bestWd = byWeekday.indexOf(byWeekday.reduce((a, b) => a > b ? a : b));
    final overall = d.habits.isEmpty ? 0 : (d.habits.map(rate).reduce((a, b) => a + b) / d.habits.length * 100).round();

    Widget tile(IconData icon, Color c, String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.withValues(alpha: .35))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(radius: 15, backgroundColor: c, child: Icon(icon, size: 16, color: Colors.white)),
              const SizedBox(height: 10),
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: text)),
              Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
            ]),
          ),
        );

    return HubPage(
      title: 'Statistics',
      subtitle: '$overall% of habits done in the last 30 days',
      onRefresh: onRefresh,
      actions: [HeaderButton(icon: Icons.tune_rounded, tooltip: 'Targets & penalties', onTap: () => _edit(context))],
      children: [
        Row(children: [tile(Icons.local_fire_department_rounded, const Color(0xFFF79009), '$topStreak', 'day streak'), const SizedBox(width: 10), tile(Icons.verified_rounded, const Color(0xFF2E90FA), '$perfect', 'perfect days')]),
        const SizedBox(height: 10),
        Row(children: [tile(Icons.check_rounded, const Color(0xFFF04438), '$checkins', 'check-ins'), const SizedBox(width: 10), tile(Icons.gavel_rounded, const Color(0xFF7A5AF8), '${d.owed.length}', 'penalties owed')]),
        const SectionTitle('This week'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF1C1C1E), borderRadius: BorderRadius.circular(22)),
          child: DayStampMatrix(d: d),
        ),
        const SectionTitle('26 weeks', subtitle: 'Brighter = more habits done that day'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF1C1C1E), borderRadius: BorderRadius.circular(22)),
          child: FittedBox(child: HeatGrid(d: d, dark: true, cell: 11)),
        ),
        const SectionTitle('Highlights'),
        if (longest != null)
          _Highlight(
            color: const Color(0xFFF79009),
            label: 'LONGEST STREAK',
            habit: '${longest['name']}',
            value: '${(d.streaks[longest['id']] as num?)?.toInt() ?? 0} days',
            progress: bestStreak(d, longest) == 0 ? 0 : ((d.streaks[longest['id']] as num?) ?? 0) / bestStreak(d, longest),
            foot: 'Best: ${bestStreak(d, longest)} days',
          ),
        const SizedBox(height: 10),
        if (weakest != null)
          _Highlight(
            color: const Color(0xFFF04438),
            label: 'NEEDS ATTENTION',
            habit: '${weakest['name']}',
            value: '${(rate(weakest) * 100).round()}%',
            progress: rate(weakest),
            foot: rate(weakest) >= .8 ? 'Great — keep it above 80%' : '${(80 - rate(weakest) * 100).round()} pts to the 80% mark',
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF7A5AF8).withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('BEST DAY', style: TextStyle(color: Color(0xFF7A5AF8), fontWeight: FontWeight.w700, fontSize: 12)),
                Text('${const ['Sundays', 'Mondays', 'Tuesdays', 'Wednesdays', 'Thursdays', 'Fridays', 'Saturdays'][bestWd]}',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: text)),
                Caption('You complete ${(byWeekday[bestWd] * 100).round()}% of your habits'),
              ]),
            ),
            for (var i = 0; i < 7; i++)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 10, height: 8 + 50 * byWeekday[i], decoration: BoxDecoration(color: const Color(0xFF7A5AF8).withValues(alpha: i == bestWd ? 1 : .45), borderRadius: BorderRadius.circular(3))),
                  Text('SMTWTFS'[i], style: TextStyle(fontSize: 10, color: AppColors.mutedOf(context))),
                ]),
              ),
          ]),
        ),
        const SectionTitle('Per habit'),
        for (final h in d.habits) ...[
          Panel(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(habitIcon(h['id'] as String), size: 18, color: habitColor(h['id'] as String)),
                const SizedBox(width: 8),
                Expanded(child: Text('${h['name']}', style: TextStyle(fontWeight: FontWeight.w600, color: text))),
                Caption('🔥 ${d.streaks[h['id']] ?? 0} · best ${bestStreak(d, h)} · ${(rate(h) * 100).round()}%'),
              ]),
              const SizedBox(height: 10),
              FittedBox(child: HeatGrid(d: d, habit: h, weeks: 26, cell: 9, color: habitColor(h['id'] as String))),
            ]),
          ),
          const SizedBox(height: 8),
        ],
        const SectionTitle('Penalty list', subtitle: 'Given at 9:30 PM for missed habits'),
        Panel(child: Text([for (final p in d.penaltyList) '• $p'].join('\n'), style: TextStyle(height: 1.5, color: text))),
      ],
    );
  }

  Future<void> _edit(BuildContext context) async {
    final targets = {for (final h in d.habits) h['id'] as String: TextEditingController(text: '${h['target']}')};
    final pens = TextEditingController(text: d.penaltyList.join('\n'));
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cardOf(context),
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(c).bottom + 16),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final h in d.habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: targets[h['id']],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: '${h['name']} — ${h['max'] == true ? 'max' : 'target'} (${h['unit']})', border: const OutlineInputBorder()),
                ),
              ),
            TextField(controller: pens, minLines: 4, maxLines: 10, decoration: const InputDecoration(labelText: 'Penalties (one per line)', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
          ]),
        ),
      ),
    );
    if (ok != true) return;
    await onLog({
      'config': {
        'habits': [for (final h in d.habits) {...h, 'target': num.tryParse(targets[h['id']]!.text) ?? h['target']}],
        'penalties': pens.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      },
    });
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({required this.color, required this.label, required this.habit, required this.value, required this.progress, required this.foot});
  final Color color;
  final String label, habit, value, foot;
  final double progress;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: .3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            const Spacer(),
            Flexible(child: Text(habit, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.textOf(context), fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textOf(context))),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(value: progress.clamp(0, 1).toDouble(), minHeight: 8, backgroundColor: Colors.black26, valueColor: AlwaysStoppedAnimation(color)),
          ),
          const SizedBox(height: 6),
          Caption(foot),
        ]),
      );
}
