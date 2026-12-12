import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../core/dates.dart';
import '../state/providers.dart';
import '../state/reports.dart';
import 'notices_sheet.dart';
import 'theme_detail_screen.dart';
import 'widgets.dart';

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allProfiles = ref.watch(profilesProvider).value ?? const [];
    final profiles = ref.watch(visibleProfilesProvider).value ?? const [];
    final period = ref.watch(periodProvider);
    final data = ref.watch(dashboardProvider);
    final sync = ref.watch(syncProvider);
    final unread = ref.watch(unreadNoticesCountProvider).value ?? 0;
    final needLogin = profiles.where((p) => p.needsLogin).toList();
    final lastSync = profiles.map((p) => p.lastSync ?? 0).fold<int>(0, math.max);

    return RefreshIndicator(
      color: AppColors.accentOf(context),
      backgroundColor: AppColors.cardOf(context),
      edgeOffset: 100,
      onRefresh: () => ref.read(syncProvider.notifier).run(interactive: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          PageHeader(
            title: 'Overview',
            subtitle: sync.running
                ? (sync.message ?? 'Syncing…')
                : (lastSync == 0 ? 'Pull down to sync' : 'Updated ${Fmt.ago(lastSync)}'),
            actions: [
              HeaderButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notices',
                badge: unread,
                onTap: () => NoticesSheet.show(context),
              ),
              HeaderButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Sync now',
                busy: sync.running,
                onTap: () => ref.read(syncProvider.notifier).run(force: true, interactive: true),
              ),
            ],
          ),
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
                PeriodChips(value: period, onChanged: ref.read(periodProvider.notifier).select),
                if (allProfiles.isNotEmpty && profiles.isEmpty) ...[
                  const SizedBox(height: 12),
                  const InfoBanner(
                    icon: Icons.visibility_off_rounded,
                    color: AppColors.warn,
                    title: 'All accounts are hidden',
                    subtitle: 'Turn one on in Settings to see data',
                  ),
                ],
                if (needLogin.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  InfoBanner(
                    icon: Icons.lock_clock_rounded,
                    color: AppColors.down,
                    title: '${needLogin.map((p) => p.name).join(', ')} signed out',
                    subtitle: 'Sign in again from Settings',
                  ),
                ],
                _PipelineBanner(),
                AnimatedSwitcher(
                  duration: Motion.medium,
                  switchInCurve: Motion.curve,
                  child: data.when(
                    loading: () => const LoadingSkeleton(key: ValueKey('loading')),
                    error: (e, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load stats', subtitle: '$e'),
                    data: (d) => d.empty
                        ? EmptyState(
                            key: const ValueKey('empty'),
                            icon: sync.running ? Icons.cloud_sync_rounded : Icons.query_stats_rounded,
                            title: sync.running ? 'Fetching your stats…' : 'No stats yet',
                            subtitle: sync.running ? null : 'Pull down to sync your accounts',
                          )
                        : _Content(key: ValueKey('${d.range?.from}-${d.ids.join()}'), d: d, period: period, accounts: profiles.length),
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

class _PipelineBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(submissionsProvider).value ?? const [];
    final pending = subs.where((a) => a.isPending).length;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch;
    final rejected = subs.where((a) => a.isRejected && (a.updateTime ?? a.createTime ?? 0) >= weekAgo).length;
    if (pending == 0 && rejected == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FadeSlideIn(
        child: InfoBanner(
          icon: rejected > 0 ? Icons.error_outline_rounded : Icons.hourglass_top_rounded,
          color: rejected > 0 ? AppColors.down : AppColors.warn,
          title: [
            if (pending > 0) '$pending in review',
            if (rejected > 0) '$rejected rejected this week',
          ].join(' · '),
          subtitle: 'Open Reports for uploads and approvals',
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({super.key, required this.d, required this.period, required this.accounts});
  final DashboardData d;
  final Period period;
  final int accounts;

  void _open(BuildContext context, String profileId, String productId) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ThemeDetailScreen(profileId: profileId, productId: productId)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = d.range!;
    final price = ref.watch(priceFilterProvider);
    final earnings = ref.watch(earningsProvider).value;
    final designer = accounts > 1 ? ref.watch(weeklyTopDesignerProvider).value : null;
    final paid = ref.watch(paidReportProvider).value;

    final values = [for (final p in d.series) p.$2];
    final avg = values.isEmpty ? 0.0 : values.fold<int>(0, (a, b) => a + b) / values.length;
    final best = d.series.isEmpty ? null : d.series.reduce((a, b) => b.$2 > a.$2 ? b : a);
    double? recentChange;
    if (values.length >= 14) {
      final last7 = values.sublist(values.length - 7).fold<int>(0, (a, b) => a + b);
      final prev7 = values.sublist(values.length - 14, values.length - 7).fold<int>(0, (a, b) => a + b);
      recentChange = changeOf(last7, prev7);
    }
    final paidSeries = paid?.dailySeries(r.from, r.to) ?? const [];
    final paidTotal = paidSeries.fold<int>(0, (s, p) => s + p.$2);
    final themes = [for (final t in d.allThemes) if (price.matches(t.priceInCent) && t.downloads > 0) t];
    final maxDl = themes.isEmpty ? 1 : themes.first.downloads;
    final rangeLabel = period == Period.all ? 'All time' : 'Last ${r.days} days';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: staggered([
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
          child: HeroStat(
            label: 'Downloads · $rangeLabel',
            value: Fmt.count(d.downloads),
            numericValue: d.downloads,
            change: d.change,
            changeLabel: 'vs previous ${r.days} days',
            caption: '${Ymd.short(r.from)} – ${Ymd.long(r.to)}',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: MetricGrid([
            StatCard(
              label: 'Latest day · ${Ymd.short(d.lastDay!)}',
              value: Fmt.compact(d.lastDayValue),
              numericValue: d.lastDayValue,
              change: d.lastDayChange,
              caption: 'vs day before',
            ),
            StatCard(
              label: 'Daily average',
              value: Fmt.decimal(avg),
              numericValue: avg,
              format: Fmt.decimal,
              change: recentChange,
              caption: recentChange == null ? null : '7 days vs prior 7',
            ),
            if (d.users != null)
              StatCard(
                label: 'Unique users',
                value: Fmt.compact(d.users!),
                numericValue: d.users,
                change: d.userChange,
              )
            else if (best != null)
              StatCard(label: 'Best day · ${Ymd.short(best.$1)}', value: Fmt.compact(best.$2), numericValue: best.$2),
            StatCard(
              label: 'Paid downloads',
              value: Fmt.compact(paidTotal),
              numericValue: paidTotal,
              caption: d.downloads == 0 ? null : '${(paidTotal / d.downloads * 100).toStringAsFixed(1)}% of total',
            ),
          ]),
        ),
        const SectionTitle('Daily downloads'),
        Panel(
          padding: const EdgeInsets.fromLTRB(8, 18, 6, 8),
          child: AreaTrendChart(d.series, height: 210),
        ),
        if (earnings != null && !earnings.empty) ...[
          const SectionTitle('Revenue this month'),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedNumber(
                  value: earnings.stats.total,
                  format: Fmt.money,
                  style: AppFonts.number(fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                ),
                const SizedBox(height: 12),
                ShareBar(
                  format: (v) => Fmt.money(v.toDouble()),
                  parts: [
                    ('Paid themes', earnings.stats.paid, AppColors.accentOf(context)),
                    ('Ads & flow', earnings.stats.flow, AppColors.tierOf(context, 2)),
                  ],
                ),
              ],
            ),
          ),
        ],
        SectionTitle('Top themes', trailing: Caption(rangeLabel)),
        PriceChips(value: price, onChanged: ref.read(priceFilterProvider.notifier).select),
        const SizedBox(height: 14),
        if (themes.isEmpty)
          Panel(child: Caption('No ${price.label.toLowerCase()} themes with downloads in this period', align: TextAlign.center))
        else ...[
          SizedBox(
            height: 236,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: math.min(6, themes.length),
              itemBuilder: (context, i) => FadeSlideIn(
                delay: Duration(milliseconds: 40 * i),
                offset: const Offset(.15, 0),
                child: ThemePreviewCard(
                  theme: themes[i],
                  rank: i + 1,
                  onTap: () => _open(context, themes[i].profileId, themes[i].productId),
                ),
              ),
            ),
          ),
          if (themes.length > 6) ...[
            const SizedBox(height: 8),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  for (final (i, t) in themes.skip(6).take(6).indexed)
                    RankedThemeTile(
                      rank: i + 7,
                      name: t.name,
                      cover: t.cover,
                      meta: Fmt.price(t.priceInCent),
                      value: Fmt.compact(t.downloads),
                      fraction: t.downloads / maxDl,
                      change: t.change,
                      onTap: () => _open(context, t.profileId, t.productId),
                    ),
                ],
              ),
            ),
          ],
        ],
        if (designer != null) ...[
          const SectionTitle('Top account this week'),
          WeeklyTopDesignerCard(designer: designer),
        ],
        if (d.trackingSince != null)
          Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Caption(
              'History on this phone since ${Ymd.long(d.trackingSince!)}${accounts > 1 ? ' · $accounts accounts' : ''}',
              align: TextAlign.center,
            ),
          ),
      ], startMs: 40),
    );
  }
}
