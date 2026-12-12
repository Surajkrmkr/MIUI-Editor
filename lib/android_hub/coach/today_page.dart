import 'package:flutter/material.dart';

import '../hub_ui.dart';
import '../purchase_alerts.dart';
import 'api.dart';
import 'visuals.dart';

/// Today: progress ring, penalties, habit cards with a week strip (tap today's circle to check in).
class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.d, required this.onLog, required this.onRefresh});
  final CoachData d;
  final Future<void> Function(Map<String, dynamic>) onLog;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final done = d.habits.where((h) => dayState(d, h, d.today) == 2).length;
    final total = d.habits.length;
    final dg = d.digest;
    final hour = DateTime.now().hour;
    final skill = dg?['skill'] as Map<String, dynamic>?;
    return HubPage(
      title: 'Today',
      subtitle: '${_weekday(DateTime.parse(d.today))} · $done of $total done',
      onRefresh: onRefresh,
      actions: [HeaderButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', onTap: onRefresh)],
      children: [
        const _NotifySwitch(),
        Panel(
          child: Row(children: [
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.pillBgOf(context),
                    valueColor: AlwaysStoppedAnimation(done == total ? AppColors.up : const Color(0xFFF04438)),
                  ),
                ),
                Text('$done/$total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: text)),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(hour < 12 ? 'Good morning, Piyush' : hour < 17 ? 'Keep going, Piyush' : 'Finish strong, Piyush',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text)),
                if (dg?['headline'] != null) ...[const SizedBox(height: 4), Text('${dg!['headline']}', style: TextStyle(color: AppColors.mutedOf(context), height: 1.35))],
              ]),
            ),
          ]),
        ),
        if (d.owed.isNotEmpty) ...[
          const SectionTitle('Penalties to clear', subtitle: 'You missed habits. Pay these first.'),
          for (final p in d.owed) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.down.withValues(alpha: .12), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.down.withValues(alpha: .4))),
              child: Row(children: [
                const Icon(Icons.gavel_rounded, color: AppColors.down),
                const SizedBox(width: 10),
                Expanded(child: Text('${p['text']}', style: TextStyle(fontWeight: FontWeight.w600, color: text))),
                FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.down), onPressed: () => onLog({'date': p['date'], 'penaltyIndex': p['index']}), child: const Text('Paid')),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SectionTitle('Habits'),
        for (final h in d.habits) ...[
          _HabitCard(d: d, habit: h, onSet: (v) => onLog({'habit': h['id'], 'value': v})),
          const SizedBox(height: 10),
        ],
        if (skill != null) ...[
          const SectionTitle('Skill of the day'),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${skill['name']}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text)),
              const SizedBox(height: 4),
              Caption('${skill['why']}'),
              const SizedBox(height: 8),
              Text(skill['how'] is List ? [for (final (i, s) in (skill['how'] as List).indexed) '${i + 1}. $s'].join('\n') : '${skill['how']}', style: TextStyle(height: 1.45, color: text)),
            ]),
          ),
        ],
        if (dg?['quote'] != null) ...[
          const SizedBox(height: 16),
          Center(child: Text('"${dg!['quote']}"', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.mutedOf(context)))),
        ],
      ],
    );
  }
}

String _weekday(DateTime d) => const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d.weekday - 1];

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.d, required this.habit, required this.onSet});
  final CoachData d;
  final Map<String, dynamic> habit;
  final ValueChanged<num> onSet;

  @override
  Widget build(BuildContext context) {
    final id = habit['id'] as String;
    final c = habitColor(id);
    final target = habit['target'] as num;
    final isMax = habit['max'] == true;
    final unit = '${habit['unit']}';
    final v = d.value(d.today, id);
    final ok = dayState(d, habit, d.today) == 2;
    final streak = (d.streaks[id] as num?)?.toInt() ?? 0;
    final step = unit == 'min' ? 15 : 1;
    final counter = !isMax && target > 1;
    final text = AppColors.textOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    void tapToday() {
      if (isMax) {
        onSet(v == null ? 0 : (v as num) + 1); // first tap = clean check-in; next taps = log an intake
      } else if (!counter) {
        onSet(ok ? 0 : target);
      } else {
        onSet((v ?? 0) + step);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(c.withValues(alpha: dark ? .10 : .07), AppColors.cardOf(context)),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.withValues(alpha: .18)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(children: [
        Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 2)),
            child: Icon(habitIcon(id), size: 19, color: c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${habit['name']}', style: TextStyle(fontWeight: FontWeight.w700, color: text)),
              Text(
                isMax
                    ? (v == null ? 'Tap today to check in clean' : v == 0 ? 'Clean today ✓' : '$v $unit today')
                    : counter
                        ? '${v ?? 0} / $target $unit${habit['auto'] == true ? ' · auto' : ''}'
                        : (ok ? 'Done' : 'Not yet'),
                style: TextStyle(fontSize: 12.5, color: AppColors.mutedOf(context)),
              ),
            ]),
          ),
          Text('$streak', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: text)),
          const Icon(Icons.bolt_rounded, size: 18, color: Color(0xFFF79009)),
          if (counter || isMax) ...[
            const SizedBox(width: 4),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.remove_circle_outline_rounded, color: AppColors.mutedOf(context)),
              onPressed: (v ?? 0) <= 0 ? null : () => onSet((v! - step) < 0 ? 0 : v - step),
            ),
          ],
        ]),
        if (counter) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: ((v ?? 0) / target).clamp(0, 1).toDouble(), minHeight: 6, backgroundColor: c.withValues(alpha: .15), valueColor: AlwaysStoppedAnimation(c)),
          ),
        ],
        const SizedBox(height: 12),
        WeekStrip(d: d, habit: habit, onToday: tapToday),
      ]),
    );
  }
}

/// Opt-in: coach, follow-up and job notifications reach only phones that turn this on.
class _NotifySwitch extends StatefulWidget {
  const _NotifySwitch();
  @override
  State<_NotifySwitch> createState() => _NotifySwitchState();
}

class _NotifySwitchState extends State<_NotifySwitch> {
  bool? _on;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    PurchaseAlerts.jobsEnabled().then((v) => mounted ? setState(() => _on = v) : null);
  }

  Future<void> _set(bool v) async {
    setState(() => _busy = true);
    final err = await PurchaseAlerts.setJobs(v);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err == null) _on = v;
    });
    if (err != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  @override
  Widget build(BuildContext context) {
    if (_on == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
        child: Row(children: [
          Icon(_on! ? Icons.notifications_active_rounded : Icons.notifications_off_outlined, color: _on! ? AppColors.up : AppColors.warn),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_on! ? 'Coach & job alerts on for this phone' : 'Turn on coach & job alerts for this phone',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
          ),
          _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Switch(value: _on!, onChanged: _set),
        ]),
      ),
    );
  }
}
