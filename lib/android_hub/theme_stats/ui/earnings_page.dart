import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../state/providers.dart';
import 'widgets.dart';

class EarningsPage extends ConsumerWidget {
  const EarningsPage({super.key});

  static const _periods = [('CURRENT_MONTH', 'This month'), ('YESTERDAY', 'Yesterday'), ('ALL', 'All time')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(visibleProfilesProvider).value ?? const [];
    final period = ref.watch(earningsPeriodProvider);
    final async = ref.watch(earningsProvider);

    return RefreshIndicator(
      color: AppColors.accentOf(context),
      backgroundColor: AppColors.cardOf(context),
      edgeOffset: 100,
      onRefresh: () async => ref.read(dataVersionProvider.notifier).bump(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          const PageHeader(title: 'Earnings'),
          SliverToBoxAdapter(
            child: ProfileSwitcher(
              profiles: profiles,
              selected: ref.watch(selectedProfileProvider),
              onSelect: ref.read(selectedProfileProvider.notifier).select,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            sliver: SliverList.list(
              children: [
                Segmented<String>(
                  values: [for (final p in _periods) p.$1],
                  value: period,
                  label: (k) => _periods.firstWhere((p) => p.$1 == k).$2,
                  onChanged: ref.read(earningsPeriodProvider.notifier).select,
                ),
                AnimatedSwitcher(
                  duration: Motion.medium,
                  child: async.when(
                    loading: () => const LoadingSkeleton(key: ValueKey('l')),
                    error: (e, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load earnings', subtitle: '$e'),
                    data: (d) => _Content(key: ValueKey(period), data: d),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({super.key, required this.data});
  final EarningsData data;

  @override
  Widget build(BuildContext context) {
    final s = data.stats;
    final label = switch (data.period) { 'ALL' => 'All-time turnover', 'YESTERDAY' => 'Yesterday', _ => 'This month' };
    final top = data.items.isEmpty ? 1.0 : data.items.map((t) => t.revenue).reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: staggered([
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
          child: HeroStat(label: label, value: Fmt.money(s.total), numericValue: s.total, format: Fmt.money),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: MetricGrid([
            StatCard(label: 'Paid themes', value: Fmt.money(s.paid), numericValue: s.paid, format: Fmt.money, caption: 'Direct sales'),
            StatCard(label: 'Ads & flow', value: Fmt.money(s.flow), numericValue: s.flow, format: Fmt.money, caption: 'Video & flow ads'),
            StatCard(
              label: 'Withdrawable',
              value: Fmt.money(data.remainder),
              numericValue: data.remainder,
              format: Fmt.money,
              valueColor: data.remainder > 0 ? AppColors.up : null,
              caption: 'Available balance',
            ),
            if (s.other > 0)
              StatCard(label: 'Other incentives', value: Fmt.money(s.other), numericValue: s.other, format: Fmt.money),
          ]),
        ),
        if (s.paid + s.flow > 0) ...[
          const SectionTitle('Revenue mix'),
          Panel(
            child: ShareBar(
              format: (v) => Fmt.money(v.toDouble()),
              parts: [
                ('Paid themes', s.paid, AppColors.accentOf(context)),
                ('Ads & flow', s.flow, AppColors.tierOf(context, 2)),
                if (s.other > 0) ('Other', s.other, AppColors.tierOf(context, 3)),
              ],
            ),
          ),
        ],
        SectionTitle('Sales by theme', trailing: data.items.isEmpty ? null : Caption('${data.items.length}')),
        if (data.items.isEmpty)
          const Panel(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No sales yet',
              subtitle: 'Paid theme orders show up here once someone buys a theme',
            ),
          )
        else
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (final (i, t) in data.items.indexed)
                  RankedThemeTile(
                    rank: i + 1,
                    name: t.name,
                    cover: t.cover,
                    meta: '${t.orderCount} orders${t.price > 0 ? ' · \$${t.price.toStringAsFixed(2)}' : ''}',
                    value: Fmt.money(t.revenue),
                    fraction: top == 0 ? 0 : t.revenue / top,
                  ),
              ],
            ),
          ),
      ]),
    );
  }
}
