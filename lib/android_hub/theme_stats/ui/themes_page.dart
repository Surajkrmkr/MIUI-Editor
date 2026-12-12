import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../core/dates.dart';
import '../data/api/models.dart';
import '../data/stats_db.dart';
import '../state/providers.dart';
import '../state/reports.dart';
import 'theme_detail_screen.dart';
import 'widgets.dart';

enum _Sort {
  downloads('Most downloads'),
  growth('Fastest growing'),
  newest('Newest'),
  name('Name');

  const _Sort(this.label);
  final String label;
}

enum _Tab { live, review, rejected }

class ThemesPage extends ConsumerStatefulWidget {
  const ThemesPage({super.key});

  @override
  ConsumerState<ThemesPage> createState() => _ThemesPageState();
}

class _ThemesPageState extends ConsumerState<ThemesPage> {
  String _query = '';
  _Sort _sort = _Sort.downloads;
  _Tab _tab = _Tab.live;

  List<ThemeStat> _apply(List<ThemeStat> all, PriceFilter price) {
    final q = _query.trim().toLowerCase();
    final rows = [
      for (final t in all)
        if ((q.isEmpty || t.name.toLowerCase().contains(q)) && price.matches(t.priceInCent)) t,
    ];
    switch (_sort) {
      case _Sort.downloads:
        rows.sort((a, b) => b.downloads.compareTo(a.downloads));
      case _Sort.growth:
        rows.sort((a, b) => (b.change ?? -1e9).compareTo(a.change ?? -1e9));
      case _Sort.newest:
        rows.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      case _Sort.name:
        rows.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(visibleProfilesProvider).value ?? const [];
    final names = {for (final p in profiles) p.id: p.name};
    final subs = ref.watch(submissionsProvider);
    final list = subs.value ?? const <AuditItem>[];
    final review = [for (final a in list) if (a.isPending) a];
    final rejected = [for (final a in list) if (a.isRejected) a];

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const PageHeader(title: 'Themes'),
        SliverToBoxAdapter(
          child: ProfileSwitcher(
            profiles: profiles,
            selected: ref.watch(selectedProfileProvider),
            onSelect: ref.read(selectedProfileProvider.notifier).select,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          sliver: SliverList.list(
            children: [
              Segmented<_Tab>(
                values: _Tab.values,
                value: _tab,
                label: (t) => switch (t) {
                  _Tab.live => 'Live',
                  _Tab.review => review.isEmpty ? 'In review' : 'In review · ${review.length}',
                  _Tab.rejected => rejected.isEmpty ? 'Rejected' : 'Rejected · ${rejected.length}',
                },
                onChanged: (t) => setState(() => _tab = t),
              ),
              if (_tab == _Tab.live) ...[
                const SizedBox(height: 10),
                PeriodChips(value: ref.watch(periodProvider), onChanged: ref.read(periodProvider.notifier).select),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        style: TextStyle(color: AppColors.textOf(context), fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search themes',
                          prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.mutedOf(context)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<_Sort>(
                      initialValue: _sort,
                      tooltip: 'Sort',
                      onSelected: (s) => setState(() => _sort = s),
                      itemBuilder: (_) => [for (final s in _Sort.values) PopupMenuItem(value: s, child: Text(s.label))],
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.cardOf(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.lineOf(context)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.textOf(context)),
                            const SizedBox(width: 6),
                            Text(_sort == _Sort.downloads ? 'Top' : _sort.label.split(' ').first,
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textOf(context))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PriceChips(value: ref.watch(priceFilterProvider), onChanged: ref.read(priceFilterProvider.notifier).select),
              ],
              const SizedBox(height: 6),
            ],
          ),
        ),
        ...switch (_tab) {
          _Tab.live => _live(names, profiles.length > 1),
          _Tab.review => _submissions(subs, review, rejected: false),
          _Tab.rejected => _submissions(subs, rejected, rejected: true),
        },
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  List<Widget> _live(Map<String, String> names, bool showOwner) {
    final themes = ref.watch(themesProvider);
    return themes.when(
      loading: () => const [SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(16), child: LoadingSkeleton()))],
      error: (e, _) => [SliverToBoxAdapter(child: EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load themes', subtitle: '$e'))],
      data: (all) {
        final rows = _apply(all, ref.watch(priceFilterProvider));
        if (rows.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No themes match',
                subtitle: _query.isEmpty ? 'Try another price filter' : 'Try a different search',
              ),
            ),
          ];
        }
        final max = all.fold<int>(0, (m, t) => t.downloads > m ? t.downloads : m);
        final total = all.fold<int>(0, (s, t) => s + t.downloads);
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                child: Caption('${rows.length} themes · ${Fmt.compact(rows.fold<int>(0, (s, t) => s + t.downloads))} downloads'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final t = rows[i];
                final share = total == 0 ? 0.0 : t.downloads / total * 100;
                final tile = Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: RankedThemeTile(
                    name: t.name,
                    cover: t.cover,
                    meta: [
                      if (t.version.isNotEmpty) t.version,
                      Fmt.price(t.priceInCent),
                      '${share.toStringAsFixed(1)}%',
                      if (showOwner) ?names[t.profileId],
                    ].join(' · '),
                    value: Fmt.compact(t.downloads),
                    fraction: max == 0 ? 0 : t.downloads / max,
                    change: t.change,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ThemeDetailScreen(profileId: t.profileId, productId: t.productId),
                    )),
                  ),
                );
                return i < 12 ? FadeSlideIn(delay: Duration(milliseconds: 30 * i), child: tile) : tile;
              },
            ),
          ),
        ];
      },
    );
  }

  List<Widget> _submissions(AsyncValue<List<AuditItem>> async, List<AuditItem> items, {required bool rejected}) {
    if (async.isLoading && items.isEmpty) {
      return const [SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(16), child: LoadingSkeleton()))];
    }
    if (items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: rejected ? Icons.verified_outlined : Icons.hourglass_empty_rounded,
            title: rejected ? 'No rejected submissions' : 'Nothing in review',
            subtitle: rejected ? 'Nice work.' : 'New uploads show up here while Xiaomi reviews them',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) => i < 12
              ? FadeSlideIn(delay: Duration(milliseconds: 30 * i), child: _SubmissionTile(items[i]))
              : _SubmissionTile(items[i]),
        ),
      ),
    ];
  }
}

class _SubmissionTile extends StatelessWidget {
  const _SubmissionTile(this.a);
  final AuditItem a;

  @override
  Widget build(BuildContext context) {
    final up = Ymd.parse(a.createTime);
    final changed = Ymd.parse(a.updateTime);
    final color = a.isRejected ? AppColors.down : (a.friendlyStatus == 'In review' ? AppColors.warn : AppColors.accentOf(context));
    return Panel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ThemeCover(a.cover, width: 42, height: 58, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                    const SizedBox(height: 3),
                    Caption([
                      if (a.version.isNotEmpty) a.version,
                      Fmt.price(a.priceInCent ?? 0),
                      if (a.qualityGrade != null) 'Grade ${a.qualityGrade}',
                    ].join(' · ')),
                    const SizedBox(height: 3),
                    Caption([
                      if (up != null) 'Uploaded ${Ymd.short(up)}',
                      if (a.isRejected && changed != null) 'rejected ${Ymd.short(changed)}',
                    ].join(' · ')),
                  ],
                ),
              ),
              StatusPill(a.friendlyStatus, color: color),
            ],
          ),
          if (a.rejectReason != null && a.rejectReason!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.down.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
              child: Text(a.rejectReason!, style: const TextStyle(fontSize: 12.5, color: AppColors.down, height: 1.35)),
            ),
          ],
        ],
      ),
    );
  }
}
