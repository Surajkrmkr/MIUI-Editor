import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/app_theme.dart';
import '../core/dates.dart';
import '../data/api/models.dart';
import '../state/providers.dart';
import '../state/reports.dart';
import 'theme_detail_screen.dart';
import 'widgets.dart';

enum _Report { uploads, paid }

/// How many buckets the chart and table show per grain.
int _visible(Grain g) => switch (g) { Grain.day => 30, Grain.week => 12, Grain.month => 12, Grain.quarter => 8 };

/// What a bucket expands into.
Grain? _childGrain(Grain g) => switch (g) { Grain.day => null, Grain.week || Grain.month => Grain.day, Grain.quarter => Grain.month };

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  _Report _report = _Report.uploads;

  @override
  Widget build(BuildContext context) {
    final grain = ref.watch(grainProvider);
    final profiles = ref.watch(visibleProfilesProvider).value ?? const [];
    return RefreshIndicator(
      color: AppColors.accentOf(context),
      backgroundColor: AppColors.cardOf(context),
      edgeOffset: 100,
      onRefresh: () async => ref.read(dataVersionProvider.notifier).bump(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          const PageHeader(title: 'Reports', subtitle: 'Uploads, approvals & paid downloads'),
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
                Segmented<_Report>(
                  values: _Report.values,
                  value: _report,
                  label: (r) => r == _Report.uploads ? 'Uploads' : 'Paid downloads',
                  onChanged: (r) => setState(() => _report = r),
                ),
                const SizedBox(height: 10),
                ChipRow<Grain>(
                  values: Grain.values,
                  value: grain,
                  label: (g) => g.label,
                  onChanged: ref.read(grainProvider.notifier).select,
                ),
                AnimatedSwitcher(
                  duration: Motion.medium,
                  switchInCurve: Motion.curve,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(a),
                      child: child,
                    ),
                  ),
                  child: _report == _Report.uploads
                      ? _UploadsView(key: ValueKey('u$grain'), grain: grain)
                      : _PaidView(key: ValueKey('p$grain'), grain: grain),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Uploads ─────────────────────────────

class _UploadsView extends ConsumerWidget {
  const _UploadsView({super.key, required this.grain});
  final Grain grain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(uploadsReportProvider);
    return async.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load submissions', subtitle: '$e'),
      data: (rep) {
        if (rep.isEmpty) {
          return const EmptyState(
            icon: Icons.upload_file_rounded,
            title: 'No submissions yet',
            subtitle: 'Uploads appear here after the next sync',
          );
        }
        final all = rep.buckets(grain);
        final shown = all.take(_visible(grain)).toList();
        // A period that has only just started (and is still empty) says little; lead with the last full one.
        final focus = shown.length > 1 && shown.first.bucket.isEarly && shown.first.isEmpty ? 1 : 0;
        final cur = shown[focus];
        final prev = shown.length > focus + 1 ? shown[focus + 1] : null;
        final today = todayYmd;
        final name = cur.bucket.relativeName(today);
        final complete = shown.skip(1).toList();
        final avgUp = complete.isEmpty ? null : complete.fold<int>(0, (s, b) => s + b.uploaded) / complete.length;
        final avgOk = complete.isEmpty ? null : complete.fold<int>(0, (s, b) => s + b.approved) / complete.length;
        final chrono = shown.reversed.toList();
        final accent = AppColors.accentOf(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: staggered([
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
              child: HeroStat(
                label: 'Uploaded · $name',
                value: '${cur.uploaded}',
                numericValue: cur.uploaded,
                change: cur.uploadChange,
                changeLabel: prev == null ? null : 'per day vs ${_vsName(prev.bucket, today)}',
                caption: grain == Grain.day ? null : '${Fmt.decimal(cur.uploadsPerDay)} per day',
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: MetricGrid([
                StatCard(
                  label: 'Approved',
                  value: '${cur.approved}',
                  numericValue: cur.approved,
                  change: cur.approvedChange,
                  valueColor: AppColors.up,
                ),
                StatCard(
                  label: 'Rejected',
                  value: '${cur.rejected}',
                  numericValue: cur.rejected,
                  valueColor: cur.rejected > 0 ? AppColors.down : null,
                  caption: prev == null ? null : '${prev.rejected} the ${grain.name} before',
                ),
                StatCard(
                  label: 'Approval rate',
                  value: cur.approvalRate == null ? '–' : '${cur.approvalRate!.toStringAsFixed(0)}%',
                  caption: prev?.approvalRate == null ? null : 'was ${prev!.approvalRate!.toStringAsFixed(0)}%',
                ),
                StatCard(
                  label: 'In review now',
                  value: '${rep.pending.length}',
                  numericValue: rep.pending.length,
                  valueColor: rep.pending.isEmpty ? null : AppColors.warn,
                  caption: 'Review + screenshot test',
                ),
              ]),
            ),
            SectionTitle('By ${grain.name}', trailing: const _Legend([('Uploaded', null), ('Approved', AppColors.up)])),
            Panel(
              padding: const EdgeInsets.fromLTRB(8, 18, 6, 8),
              child: BucketBarChart(
                labels: [for (final b in chrono) b.bucket.label],
                tooltipTitles: [for (final b in chrono) b.bucket.longLabel],
                format: (v) => v.round().toString(),
                series: [
                  BarSeries('Uploaded', [for (final b in chrono) b.uploaded.toDouble()], accent),
                  BarSeries('Approved', [for (final b in chrono) b.approved.toDouble()], AppColors.up),
                ],
              ),
            ),
            const SectionTitle('Versions & averages'),
            Panel(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: Column(
                children: [
                  StatLine(label: 'V17 uploaded', value: '${cur.v17Up}', hint: '${cur.v17Ok} approved', dot: accent),
                  StatLine(label: 'V15 uploaded', value: '${cur.v15Up}', hint: '${cur.v15Ok} approved', dot: AppColors.tierOf(context, 2)),
                  const Divider(height: 12),
                  if (avgUp != null)
                    StatLine(label: 'Avg uploads per ${grain.name}', value: Fmt.decimal(avgUp), hint: 'Over the previous ${complete.length}'),
                  if (avgOk != null) StatLine(label: 'Avg approvals per ${grain.name}', value: Fmt.decimal(avgOk)),
                  StatLine(
                    label: 'All time',
                    value: '${rep.approvedAllTime} live',
                    hint: '${rep.rejectedAllTime} rejected · ${rep.pending.length} pending',
                  ),
                ],
              ),
            ),
            SectionTitle('Breakdown', subtitle: _childGrain(grain) == null ? null : 'Tap a ${grain.name} to see its ${_childGrain(grain)!.name}s'),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                children: [
                  const _BreakdownHeader(cols: ['Up', 'OK', 'Rej']),
                  for (final b in shown)
                    _BreakdownRow(
                      title: _rowTitle(b.bucket),
                      cells: ['${b.uploaded}', '${b.approved}', '${b.rejected}'],
                      change: b.uploadChange,
                      muted: b.isEmpty,
                      children: _childGrain(grain) == null
                          ? null
                          : () => [
                                for (final c in rep.buckets(_childGrain(grain)!, from: b.bucket.start, to: b.bucket.end))
                                  _BreakdownRow(
                                    title: _rowTitle(c.bucket),
                                    sub: c.bucket.grain == Grain.day ? _weekday(c.bucket.start) : null,
                                    cells: ['${c.uploaded}', '${c.approved}', '${c.rejected}'],
                                    change: c.uploadChange,
                                    muted: c.isEmpty,
                                    dense: true,
                                  ),
                              ],
                    ),
                ],
              ),
            ),
            if (rep.pending.isNotEmpty) ...[
              SectionTitle('In the pipeline', trailing: Caption('${rep.pending.length}')),
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(children: [for (final a in rep.pending.take(8)) _PendingTile(a)]),
              ),
            ],
            const Padding(
              padding: EdgeInsets.only(top: 22),
              child: Caption(
                'Change compares per-day averages, so a month in progress is compared fairly. '
                'Approved themes count on their go-live day; Xiaomi doesn’t keep their upload date.',
                align: TextAlign.center,
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile(this.a);
  final AuditItem a;

  @override
  Widget build(BuildContext context) {
    final up = Ymd.parse(a.createTime);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ThemeCover(a.cover, width: 38, height: 52, radius: 9),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
                const SizedBox(height: 2),
                Caption([if (a.version.isNotEmpty) a.version, if (up != null) 'Uploaded ${Ymd.short(up)}', Fmt.price(a.priceInCent ?? 0)].join(' · ')),
              ],
            ),
          ),
          StatusPill(a.friendlyStatus, color: a.friendlyStatus == 'In review' ? AppColors.warn : AppColors.accentOf(context)),
        ],
      ),
    );
  }
}

// ───────────────────────────── Paid downloads ─────────────────────────────

class _PaidView extends ConsumerWidget {
  const _PaidView({super.key, required this.grain});
  final Grain grain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paidReportProvider);
    return async.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Couldn’t load downloads', subtitle: '$e'),
      data: (rep) {
        final shown = rep.buckets(grain).take(_visible(grain)).toList();
        if (rep.isEmpty || shown.isEmpty) {
          return const EmptyState(
            icon: Icons.sell_outlined,
            title: 'No paid downloads yet',
            subtitle: 'Themes priced \$0.50–\$2.00 show up here after a sync',
          );
        }
        final early = shown.first.coveredDays < Bucket.of(grain, shown.first.bucket.start).days * .25;
        final focus = shown.length > 1 && early ? 1 : 0;
        final cur = shown[focus];
        final prev = shown.length > focus + 1 ? shown[focus + 1] : null;
        final today = todayYmd;
        final name = cur.bucket.relativeName(today);
        final chrono = shown.reversed.toList();
        final accent = AppColors.accentOf(context);
        final tierParts = [
          for (var i = 0; i < 4; i++)
            if (cur.tiers[i] > 0 || rep.liveByTier[i] > 0)
              ('\$${(paidTiers[i] / 100).toStringAsFixed(2)} · ${rep.liveByTier[i]} live', cur.tiers[i], AppColors.tierOf(context, i)),
        ];
        final top = ref.watch(topPaidProvider((cur.bucket.start, cur.bucket.end))).value ?? const [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: staggered([
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
              child: HeroStat(
                label: 'Paid downloads · $name',
                value: Fmt.count(cur.paid),
                numericValue: cur.paid,
                change: cur.change,
                changeLabel: prev == null ? null : 'per day vs ${_vsName(prev.bucket, today)}',
                caption: '${cur.bucket.longLabel}${cur.coveredDays < cur.bucket.days ? ' · ${cur.coveredDays} days' : ''}',
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: MetricGrid([
                StatCard(label: 'Avg per day', value: Fmt.decimal(cur.perDay), numericValue: cur.perDay, format: Fmt.decimal,
                    caption: prev == null ? null : 'was ${Fmt.decimal(prev.perDay)}'),
                StatCard(
                  label: 'Share of all downloads',
                  value: cur.share == null ? '–' : '${cur.share!.toStringAsFixed(1)}%',
                  caption: prev?.share == null ? null : 'was ${prev!.share!.toStringAsFixed(1)}%',
                ),
                StatCard(label: 'Est. gross', value: Fmt.moneyCompact(cur.gross), numericValue: cur.gross, format: Fmt.moneyCompact,
                    caption: 'Downloads × list price'),
                StatCard(label: 'Paid themes live', value: '${rep.liveTotal}', numericValue: rep.liveTotal,
                    caption: cur.paid == 0 || rep.liveTotal == 0 ? null : '${Fmt.decimal(cur.paid / rep.liveTotal)} per theme'),
              ]),
            ),
            SectionTitle(grain == Grain.day ? 'Daily paid downloads' : 'By ${grain.name}'),
            Panel(
              padding: const EdgeInsets.fromLTRB(8, 18, 6, 8),
              child: grain == Grain.day
                  ? AreaTrendChart(rep.dailySeries(chrono.first.bucket.start, chrono.last.bucket.end), height: 210)
                  : BucketBarChart(
                      labels: [for (final b in chrono) b.bucket.label],
                      tooltipTitles: [for (final b in chrono) b.bucket.longLabel],
                      series: [BarSeries('Paid', [for (final b in chrono) b.paid.toDouble()], accent)],
                    ),
            ),
            SectionTitle('By price', trailing: Caption(name)),
            Panel(child: ShareBar(parts: tierParts)),
            SectionTitle('Breakdown', subtitle: _childGrain(grain) == null ? null : 'Tap a ${grain.name} to see its ${_childGrain(grain)!.name}s'),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                children: [
                  const _BreakdownHeader(cols: ['Paid', '/day', 'Share']),
                  for (final b in shown)
                    _BreakdownRow(
                      title: _rowTitle(b.bucket),
                      sub: b.coveredDays < b.bucket.days ? '${b.coveredDays} days' : null,
                      cells: [Fmt.compact(b.paid), Fmt.decimal(b.perDay), b.share == null ? '–' : '${b.share!.toStringAsFixed(0)}%'],
                      change: b.change,
                      muted: b.paid == 0,
                      children: _childGrain(grain) == null
                          ? null
                          : () => [
                                for (final c in rep.buckets(_childGrain(grain)!, from: b.bucket.start, to: b.bucket.end))
                                  _BreakdownRow(
                                    title: _rowTitle(c.bucket),
                                    sub: c.bucket.grain == Grain.day ? _weekday(c.bucket.start) : null,
                                    cells: [Fmt.compact(c.paid), Fmt.decimal(c.perDay), c.share == null ? '–' : '${c.share!.toStringAsFixed(0)}%'],
                                    change: c.change,
                                    muted: c.paid == 0,
                                    dense: true,
                                  ),
                              ],
                    ),
                ],
              ),
            ),
            if (top.isNotEmpty) ...[
              SectionTitle('Top paid themes', trailing: Caption(name)),
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    for (final (i, t) in top.take(8).indexed)
                      RankedThemeTile(
                        rank: i + 1,
                        name: t.name,
                        cover: t.cover,
                        meta: '${Fmt.price(t.priceInCent)} · ${Fmt.money(t.downloads * t.priceInCent / 100)} est.',
                        value: Fmt.compact(t.downloads),
                        fraction: t.downloads / math.max(1, top.first.downloads),
                        change: t.change,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => ThemeDetailScreen(profileId: t.profileId, productId: t.productId),
                        )),
                      ),
                  ],
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Caption(
                'History on this phone since ${Ymd.long(rep.first)}; Xiaomi serves 90 days, the app keeps the rest. '
                'Est. gross is before Xiaomi’s share, tax and refunds.',
                align: TextAlign.center,
              ),
            ),
          ]),
        );
      },
    );
  }
}

// ───────────────────────────── Breakdown table ─────────────────────────────

/// "last month" for relative names, "Sep 2026" style dates kept as written.
String _vsName(Bucket b, int today) {
  final n = b.relativeName(today);
  return n == b.longLabel ? n : n[0].toLowerCase() + n.substring(1);
}

String _weekday(int ymd) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][Ymd.toDate(ymd).weekday - 1];

const _cellW = 44.0;
const _changeW = 60.0;

/// Short period name for table rows.
String _rowTitle(Bucket b) => switch (b.grain) {
      Grain.day => Ymd.short(b.start),
      Grain.week => '${Ymd.short(b.start)} – ${Ymd.short(b.end)}',
      Grain.month => DateFormat('MMM yyyy').format(Ymd.toDate(b.start)),
      Grain.quarter => b.longLabel,
    };

class _BreakdownHeader extends StatelessWidget {
  const _BreakdownHeader({required this.cols});
  final List<String> cols;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.mutedOf(context), letterSpacing: .3);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 30, 6),
      child: Row(
        children: [
          Expanded(child: Text('PERIOD', style: style)),
          for (final c in cols) SizedBox(width: _cellW, child: Text(c.toUpperCase(), textAlign: TextAlign.right, style: style)),
          SizedBox(width: _changeW, child: Text('CHANGE', textAlign: TextAlign.right, style: style)),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatefulWidget {
  const _BreakdownRow({
    required this.title,
    required this.cells,
    this.sub,
    this.change,
    this.children,
    this.muted = false,
    this.dense = false,
  });

  final String title;
  final String? sub;
  final List<String> cells;
  final double? change;
  final List<Widget> Function()? children;
  final bool muted;
  final bool dense;

  @override
  State<_BreakdownRow> createState() => _BreakdownRowState();
}

class _BreakdownRowState extends State<_BreakdownRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.muted ? AppColors.mutedOf(context) : AppColors.textOf(context);
    final expandable = widget.children != null;
    final row = Padding(
      padding: EdgeInsets.fromLTRB(10, widget.dense ? 8 : 12, 10, widget.dense ? 8 : 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: widget.dense ? 13 : 14, fontWeight: widget.dense ? FontWeight.w500 : FontWeight.w600, color: text),
                ),
                if (widget.sub != null) Text(widget.sub!, style: TextStyle(fontSize: 11, color: AppColors.mutedOf(context))),
              ],
            ),
          ),
          for (final c in widget.cells)
            SizedBox(
              width: _cellW,
              child: Text(c, textAlign: TextAlign.right, style: AppFonts.number(fontSize: widget.dense ? 13 : 14, fontWeight: FontWeight.w600, color: text)),
            ),
          SizedBox(
            width: _changeW,
            child: Align(
              alignment: Alignment.centerRight,
              child: widget.change == null ? Caption('–') : ChangeBadge(widget.change, small: true),
            ),
          ),
          SizedBox(
            width: 20,
            child: expandable
                ? AnimatedRotation(
                    turns: _open ? .25 : 0,
                    duration: Motion.medium,
                    curve: Motion.emphasized,
                    child: Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.mutedOf(context)),
                  )
                : null,
          ),
        ],
      ),
    );

    return Column(
      children: [
        if (expandable)
          InkWell(borderRadius: BorderRadius.circular(14), onTap: () => setState(() => _open = !_open), child: row)
        else
          row,
        AnimatedSize(
          duration: Motion.medium,
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: _open && expandable
              ? Container(
                  margin: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  decoration: BoxDecoration(color: AppColors.cardHiOf(context), borderRadius: BorderRadius.circular(14)),
                  child: Column(children: widget.children!()),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (!widget.dense) Divider(height: 1, indent: 10, endIndent: 10, color: AppColors.lineOf(context).withValues(alpha: .6)),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.items);
  final List<(String, Color?)> items;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (label, color) in items) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color ?? AppColors.accentOf(context), borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
            const SizedBox(width: 10),
          ],
        ],
      );
}
