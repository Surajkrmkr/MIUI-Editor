import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/app_theme.dart';
import '../core/dates.dart';
import '../data/api/xiaomi_api.dart';
import '../data/api/models.dart';
import '../data/stats_db.dart';
import '../state/providers.dart';
import 'widgets.dart';

class _Detail {
  const _Detail(this.theme, this.range, this.series, this.total, this.tracked, this.regions);
  final ThemeStat? theme;
  final Range? range;
  final List<(int, int)> series;
  final int total;
  final int tracked;
  final List<RegionRow> regions;
}

final _detailProvider = FutureProvider.family<_Detail, (String, String)>((ref, key) async {
  ref.watch(dataVersionProvider);
  final (profileId, productId) = key;
  final db = ref.watch(dbProvider);
  final range = await rangeFor(db, [profileId], ref.watch(periodProvider));
  if (range == null) return const _Detail(null, null, [], 0, 0, []);
  var stats = await db.themeStats([profileId], range.from, range.to, range.prevFrom, range.prevTo);
  var theme = stats.where((t) => t.productId == productId).firstOrNull;
  var raw = await db.themeSeries(profileId, productId, range.from, range.to);
  var regions = await db.regions(profileId, productId);
  if (raw.isEmpty || regions.isEmpty) {
    try {
      final sessions = ref.read(sessionsProvider);
      final api = XiaomiApi(sessions.jar(profileId));
      final d = await api.themeDetail(productId, 90);
      await db.saveThemeDetail(profileId, range.to, d, productId);
      raw = await db.themeSeries(profileId, productId, range.from, range.to);
      regions = await db.regions(profileId, productId);
      if (theme?.cover == null || theme!.cover!.isEmpty) {
        final url = await api.coverUrl(productId);
        if (url != null) await db.saveCover(profileId, productId, url);
      }
      stats = await db.themeStats([profileId], range.from, range.to, range.prevFrom, range.prevTo);
      theme = stats.where((t) => t.productId == productId).firstOrNull;
    } catch (_) {}
  }
  final series = <(int, int)>[
    for (var d = range.from; d <= range.to; d = Ymd.addDays(d, 1)) (d, raw[d] ?? 0),
  ];
  return _Detail(
    theme,
    range,
    series,
    series.fold(0, (s, e) => s + e.$2),
    await db.themeTotal(profileId, productId),
    regions,
  );
});

class ThemeDetailScreen extends ConsumerWidget {
  const ThemeDetailScreen({super.key, required this.profileId, required this.productId});
  final String profileId;
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_detailProvider((profileId, productId)));
    final period = ref.watch(periodProvider);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      appBar: AppBar(backgroundColor: AppColors.bgOf(context)),
      body: AnimatedSwitcher(
        duration: Motion.medium,
        child: async.when(
          loading: () => const Padding(padding: EdgeInsets.all(16), child: LoadingSkeleton()),
          error: (e, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load theme', subtitle: '$e'),
          data: (d) {
            final t = d.theme;
            final r = d.range;
            final values = [for (final p in d.series) p.$2];
            final avg = values.isEmpty ? 0.0 : values.fold<int>(0, (a, b) => a + b) / values.length;
            final regionTotal = d.regions.fold<int>(0, (s, x) => s + x.downloads);
            final regionMax = d.regions.fold<int>(0, (m, x) => x.downloads > m ? x.downloads : m);
            final published = t?.createdAt == null ? null : DateTime.fromMillisecondsSinceEpoch(t!.createdAt!);
            return ListView(
              key: ValueKey(period),
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
              children: staggered([
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Hero(
                      tag: 'cover-$productId',
                      child: DecoratedBox(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: AppColors.shadowOf(context)),
                        child: ThemeCover(t?.cover, width: 96, height: 132, radius: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t?.name ?? 'Theme',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: AppColors.textOf(context)),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (t?.version.isNotEmpty ?? false) StatusPill(t!.version, color: AppColors.accentOf(context)),
                              if (t != null) StatusPill(Fmt.price(t.priceInCent), color: t.priceInCent > 0 ? AppColors.up : AppColors.mutedOf(context)),
                            ],
                          ),
                          if (published != null) ...[
                            const SizedBox(height: 8),
                            Caption('Live since ${DateFormat('d MMM yyyy').format(published)}'),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PeriodChips(value: period, onChanged: ref.read(periodProvider.notifier).select),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 22, 4, 4),
                  child: HeroStat(
                    label: r == null ? 'Downloads' : 'Downloads · last ${r.days} days',
                    value: Fmt.count(d.total),
                    numericValue: d.total,
                    change: t?.change,
                    changeLabel: r == null ? null : 'vs previous ${r.days} days',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: MetricGrid([
                    StatCard(label: 'Daily average', value: Fmt.decimal(avg), numericValue: avg, format: Fmt.decimal),
                    StatCard(label: 'Tracked on this phone', value: Fmt.compact(d.tracked), numericValue: d.tracked),
                    if (t != null && t.priceInCent > 0)
                      StatCard(
                        label: 'Est. gross',
                        value: Fmt.money(d.total * t.priceInCent / 100),
                        numericValue: d.total * t.priceInCent / 100,
                        format: Fmt.money,
                        caption: 'This period, list price',
                      ),
                  ]),
                ),
                const SectionTitle('Daily downloads'),
                Panel(padding: const EdgeInsets.fromLTRB(8, 18, 6, 8), child: AreaTrendChart(d.series, height: 210)),
                const SectionTitle('Top regions', subtitle: 'Latest 90 days'),
                if (d.regions.isEmpty)
                  const Panel(child: Caption('No region data yet'))
                else
                  Panel(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                    child: Column(
                      children: [
                        for (final x in d.regions.take(8))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(regionName(x.code),
                                          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: AppColors.textOf(context))),
                                    ),
                                    Text(Fmt.compact(x.downloads),
                                        style: AppFonts.number(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                                    SizedBox(
                                      width: 54,
                                      child: Text(
                                        regionTotal == 0 ? '' : '${(x.downloads / regionTotal * 100).toStringAsFixed(1)}%',
                                        textAlign: TextAlign.right,
                                        style: AppFonts.number(fontSize: 12, color: AppColors.mutedOf(context), fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                _Bar(regionMax == 0 ? 0 : x.downloads / regionMax),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Caption('ID $productId', align: TextAlign.center),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.fraction);
  final double fraction;

  @override
  Widget build(BuildContext context) => Container(
        height: 4,
        decoration: BoxDecoration(color: AppColors.cardHiOf(context), borderRadius: BorderRadius.circular(2)),
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction.clamp(0.015, 1.0)),
          duration: const Duration(milliseconds: 900),
          curve: Motion.emphasized,
          builder: (_, f, _) => FractionallySizedBox(
            widthFactor: f,
            child: Container(decoration: BoxDecoration(color: AppColors.accentOf(context), borderRadius: BorderRadius.circular(2))),
          ),
        ),
      );
}
