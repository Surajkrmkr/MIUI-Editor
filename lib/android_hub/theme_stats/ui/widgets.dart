import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/dates.dart';
import '../data/stats_db.dart';
import '../state/providers.dart';

// ───────────────────────────── Motion ─────────────────────────────

/// Fades and lifts its child in once, after [delay].
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offset = const Offset(0, 0.06),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<Offset> _slide =
      Tween(begin: widget.offset, end: Offset.zero).animate(CurvedAnimation(parent: _c, curve: Motion.emphasized));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () => mounted ? _c.forward() : null);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _timer?.cancel();
      _c.stop();
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? widget.child : FadeTransition(opacity: _fade, child: SlideTransition(position: _slide, child: widget.child));
}

/// Wraps [children] in [FadeSlideIn] with a small cascading delay.
List<Widget> staggered(List<Widget> children, {int stepMs = 55, int startMs = 0}) => [
      for (final (i, c) in children.indexed)
        FadeSlideIn(delay: Duration(milliseconds: startMs + i * stepMs), child: c),
    ];

/// Shrinks slightly while pressed; the tactile feel for every tappable card.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap, this.scale = .97});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> with SingleTickerProviderStateMixin {
  bool _down = false;
  late final AnimationController _scale = AnimationController.unbounded(vsync: this, value: 1);

  void _set(bool v) {
    if (widget.onTap == null || _down == v) return;
    _down = v;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.stop();
      _scale.value = 1;
    } else {
      _scale.animateWith(SpringSimulation(
        SpringDescription.withDampingRatio(mass: 1, stiffness: 700, ratio: .8),
        _scale.value, v ? widget.scale : 1, _scale.velocity,
      ));
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: ScaleTransition(
          scale: MediaQuery.disableAnimationsOf(context) ? const AlwaysStoppedAnimation(1.0) : _scale,
          child: widget.child,
        ),
      );
}

/// Counts from the previously shown value to [value] instead of restarting at 0.
class AnimatedNumber extends StatefulWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    required this.style,
    this.duration = Motion.slow,
  });

  final double value;
  final String Function(double) format;
  final TextStyle style;
  final Duration duration;

  @override
  State<AnimatedNumber> createState() => _AnimatedNumberState();
}

class _AnimatedNumberState extends State<AnimatedNumber> {
  double _from = 0;

  @override
  void didUpdateWidget(AnimatedNumber old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _from = old.value;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: ValueKey(widget.value),
        tween: Tween(begin: _from, end: widget.value),
        duration: widget.duration,
        curve: Motion.emphasized,
        builder: (_, v, _) => Text(widget.format(v), style: widget.style, maxLines: 1),
      );
}

/// Integer version kept for older call sites.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({super.key, required this.value, this.formatter, required this.style});
  final int value;
  final String Function(int)? formatter;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedNumber(
        value: value.toDouble(),
        format: (v) => (formatter ?? Fmt.count)(v.round()),
        style: style,
      );
}

/// Grey placeholder with a moving sheen, shown while data loads.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 16, this.width, this.radius = 10});
  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.cardHiOf(context);
    final hi = Color.lerp(base, AppColors.cardOf(context), .7)!;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(-1.5 + 3 * _c.value, 0),
            end: Alignment(-0.5 + 3 * _c.value, 0),
            colors: [base, hi, base],
          ),
        ),
      ),
    );
  }
}

/// Generic loading layout: a hero line, two tiles and a chart block.
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SizedBox(height: 12),
          Skeleton(width: 120, height: 12),
          SizedBox(height: 12),
          Skeleton(width: 200, height: 40),
          SizedBox(height: 22),
          Row(children: [
            Expanded(child: Skeleton(height: 92, radius: 22)),
            SizedBox(width: 12),
            Expanded(child: Skeleton(height: 92, radius: 22)),
          ]),
          SizedBox(height: 12),
          Skeleton(height: 220, radius: 22),
        ],
      );
}

// ───────────────────────────── Surfaces ─────────────────────────────

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.color});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: isDark ? BorderSide(color: AppColors.lineOf(context)) : BorderSide.none,
    );
    final card = Material(
      color: color ?? AppColors.cardOf(context),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(shape: shape, shadows: AppColors.shadowOf(context)),
      child: onTap == null ? card : PressScale(onTap: onTap, child: card),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.subtitle});
  final String text;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 28, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                      color: AppColors.accentOf(context),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: TextStyle(fontSize: 12.5, color: AppColors.mutedOf(context))),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      );
}

/// Muted caption text used for trailing labels.
class Caption extends StatelessWidget {
  const Caption(this.text, {super.key, this.align});
  final String text;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: align,
        style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12.5, height: 1.35),
      );
}

/// Large page title with optional actions, collapsing into a compact bar.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.hubButton});
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Show the "back to hub" grid button instead of a back arrow. Defaults to
  /// on for a module's first page (a nested navigator that cannot pop).
  final bool? hubButton;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    final root = Navigator.of(context, rootNavigator: true);
    final hub = hubButton ?? (!identical(nav, root) && !nav.canPop());
    final actions = [
      if (hub) HeaderButton(icon: Icons.apps_rounded, tooltip: 'Hub', onTap: root.maybePop),
      ...this.actions,
    ];
    return SliverAppBar(
        pinned: true,
        automaticallyImplyLeading: !hub,
        expandedHeight: subtitle == null ? 96 : 112,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        actions: [...actions, const SizedBox(width: 8)],
        flexibleSpace: LayoutBuilder(builder: (context, c) {
          final top = MediaQuery.paddingOf(context).top;
          final t = ((c.maxHeight - top - kToolbarHeight) / ((subtitle == null ? 96 : 112) - kToolbarHeight)).clamp(0.0, 1.0);
          return Padding(
            padding: EdgeInsets.fromLTRB(20, top, 20 + (1 - t) * actions.length * 52, 10 + 4 * t),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18 + 12 * t,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  if (subtitle != null && t > .05)
                    Opacity(
                      opacity: t,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      );
  }
}

/// Round icon button used in page headers.
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.icon, this.onTap, this.tooltip, this.badge = 0, this.busy = false});
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int badge;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final btn = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: AppColors.cardHiOf(context), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: busy
          ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOf(context)))
          : Icon(icon, size: 20, color: AppColors.textOf(context)),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Tooltip(
        message: tooltip ?? '',
        child: PressScale(
          onTap: busy ? null : onTap,
          scale: .9,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              btn,
              if (badge > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.down,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.bgOf(context), width: 2),
                    ),
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Controls ─────────────────────────────

/// iOS-style segmented control with a sliding thumb.
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.values, required this.value, required this.label, required this.onChanged});
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final index = math.max(0, values.indexOf(value));
    return Container(
      height: 48 + (MediaQuery.textScalerOf(context).scale(13) - 13).clamp(0.0, 26.0),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.pillBgOf(context), borderRadius: BorderRadius.circular(24)),
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth / values.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium,
              curve: Motion.emphasized,
              left: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 6, offset: const Offset(0, 2)),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (final v in values)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (v == value) return;
                        HapticFeedback.selectionClick();
                        onChanged(v);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.fast,
                          style: DefaultTextStyle.of(context).style.copyWith(
                            fontSize: 13,
                            fontWeight: v == value ? FontWeight.w800 : FontWeight.w500,
                            color: v == value ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSecondaryContainer,
                            letterSpacing: 0,
                          ),
                          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text(label(v), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class PeriodChips extends StatelessWidget {
  const PeriodChips({super.key, required this.value, required this.onChanged});
  final Period value;
  final ValueChanged<Period> onChanged;

  @override
  Widget build(BuildContext context) =>
      Segmented<Period>(values: Period.values, value: value, label: (p) => p.label, onChanged: onChanged);
}

/// Scrollable row of filter chips.
class ChipRow<T> extends StatelessWidget {
  const ChipRow({super.key, required this.values, required this.value, required this.label, required this.onChanged, this.padding = EdgeInsets.zero});
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: padding,
          children: [
            for (final v in values)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: PressScale(
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: Motion.medium,
                    curve: Motion.emphasized,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? AppColors.textOf(context) : AppColors.cardOf(context),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: v == value ? Colors.transparent : AppColors.lineOf(context)),
                    ),
                    child: Text(
                      label(v),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: v == value ? AppColors.bgOf(context) : AppColors.textOf(context),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

class PriceChips extends StatelessWidget {
  const PriceChips({super.key, required this.value, required this.onChanged});
  final PriceFilter value;
  final ValueChanged<PriceFilter> onChanged;

  @override
  Widget build(BuildContext context) =>
      ChipRow<PriceFilter>(values: PriceFilter.values, value: value, label: (f) => f.label, onChanged: onChanged);
}

class ProfileSwitcher extends StatelessWidget {
  const ProfileSwitcher({super.key, required this.profiles, required this.selected, required this.onSelect});
  final List<Profile> profiles;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    if (profiles.length < 2) return const SizedBox.shrink();
    Widget chip(String? id, String label, Widget avatar, {bool warn = false}) {
      final on = id == selected;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: PressScale(
          onTap: () => onSelect(id),
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.emphasized,
            padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
            decoration: BoxDecoration(
              color: on ? AppColors.textOf(context) : AppColors.cardOf(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: on ? Colors.transparent : AppColors.lineOf(context)),
            ),
            child: Row(
              children: [
                avatar,
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: on ? AppColors.bgOf(context) : AppColors.textOf(context),
                  ),
                ),
                if (warn) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.error_rounded, size: 14, color: AppColors.down),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          chip(null, 'All accounts', const Avatar('', all: true, size: 30)),
          for (final p in profiles) chip(p.id, p.name, Avatar(p.name, url: p.avatar, size: 30), warn: p.needsLogin),
        ],
      ),
    );
  }
}

// ───────────────────────────── Numbers ─────────────────────────────

/// Change vs the previous period: arrow + signed percentage on a soft tint.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge(this.change, {super.key, this.small = false, this.suffix});
  final double? change;
  final bool small;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final c = change;
    final color = c == null || c.abs() < .05 ? AppColors.mutedOf(context) : (c > 0 ? AppColors.up : AppColors.down);
    final icon = c == null || c.abs() < .05
        ? Icons.remove_rounded
        : (c > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded);
    return AnimatedContainer(
      duration: Motion.medium,
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 8, vertical: small ? 2.5 : 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 11 : 13, color: color),
          const SizedBox(width: 2),
          Text(
            '${Fmt.signedPct(c).replaceFirst('+', '').replaceFirst('−', '')}${suffix ?? ''}',
            style: AppFonts.number(fontSize: small ? 11 : 12.5, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

/// Big number with label, caption and change; the first thing on a page.
class HeroStat extends StatelessWidget {
  const HeroStat({
    super.key,
    required this.label,
    required this.value,
    this.numericValue,
    this.format,
    this.caption,
    this.change,
    this.changeLabel,
  });

  final String label;
  final String value;
  final num? numericValue;
  final String Function(double)? format;
  final String? caption;
  final double? change;
  final String? changeLabel;

  @override
  Widget build(BuildContext context) {
    final style = AppFonts.number(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.accentOf(context), height: 1.1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.mutedOf(context))),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: numericValue != null
              ? AnimatedNumber(
                  value: numericValue!.toDouble(),
                  format: format ?? (v) => Fmt.count(v.round()),
                  style: style,
                )
              : Text(value, style: style),
        ),
        if (caption != null || change != null) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (change != null) ChangeBadge(change),
              if (changeLabel != null && change != null) Caption(changeLabel!),
              if (caption != null) Caption(caption!),
            ],
          ),
        ],
      ],
    );
  }
}

/// Compact metric: label, value and optional change.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.numericValue,
    this.format,
    this.change,
    this.caption,
    this.gradient,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final num? numericValue;
  final String Function(double)? format;
  final double? change;
  final String? caption;
  final Gradient? gradient;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppFonts.number(fontSize: 24, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.textOf(context));
    return Panel(
      onTap: onTap,
      color: Theme.of(context).colorScheme.secondaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.accentOf(context)),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: numericValue != null
                ? AnimatedNumber(value: numericValue!.toDouble(), format: format ?? (v) => Fmt.compact(v), style: style)
                : Text(value, style: style),
          ),
          if (change != null || caption != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (change != null) ...[ChangeBadge(change, small: true), const SizedBox(width: 6)],
                if (caption != null)
                  Expanded(
                    child: Text(
                      caption!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.mutedOf(context), fontSize: 11.5),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Two-column grid of [StatCard]s with equal heights per row.
class MetricGrid extends StatelessWidget {
  const MetricGrid(this.cards, {super.key});
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < cards.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            if (i + 1 == cards.length)
              cards[i]
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[i]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[i + 1]),
                  ],
                ),
              ),
          ],
        ],
      );
}

/// A label/value line inside a panel, value right-aligned with optional change.
class StatLine extends StatelessWidget {
  const StatLine({super.key, required this.label, required this.value, this.change, this.hint, this.dot});
  final String label;
  final String value;
  final double? change;
  final String? hint;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            if (dot != null) ...[
              Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textOf(context))),
                  if (hint != null) Text(hint!, style: TextStyle(fontSize: 11.5, color: AppColors.mutedOf(context))),
                ],
              ),
            ),
            Text(value, style: AppFonts.number(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
            if (change != null) ...[const SizedBox(width: 8), ChangeBadge(change, small: true)],
          ],
        ),
      );
}

// ───────────────────────────── Charts ─────────────────────────────

/// Plays a 0→1 progress once when first built; charts grow into place with it.
class _GrowIn extends StatelessWidget {
  const _GrowIn({required this.builder});
  final Widget Function(double t) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Motion.emphasized,
        builder: (_, t, _) => builder(t),
      );
}

String _axisLabel(double v) => Fmt.compact(v);

/// Smooth area chart for a daily series; touch shows date and value.
class AreaTrendChart extends StatelessWidget {
  const AreaTrendChart(this.points, {super.key, this.height = 200, this.color, this.format, this.showAverage = true});
  final List<(int, int)> points;
  final double height;
  final Color? color;
  final String Function(num)? format;
  final bool showAverage;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(height: height, child: const Center(child: Caption('No data yet')));
    }
    final c = color ?? AppColors.accentOf(context);
    final muted = AppColors.mutedOf(context);
    final maxV = points.fold<int>(0, (m, p) => math.max(m, p.$2)).toDouble();
    final top = maxV == 0 ? 10.0 : maxV * 1.18;
    final avg = points.fold<int>(0, (s, p) => s + p.$2) / points.length;
    final n = points.length;
    final labelEvery = math.max(1, (n / 5).ceil());
    final fmt = format ?? (num v) => Fmt.count(v.round());

    return SizedBox(
      height: height,
      child: _GrowIn(
        builder: (t) => LineChart(
          duration: Motion.medium,
          curve: Motion.curve,
          LineChartData(
            minX: 0,
            maxX: (n - 1).toDouble().clamp(1, double.infinity),
            minY: 0,
            maxY: top,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: top / 3,
              getDrawingHorizontalLine: (_) => FlLine(color: AppColors.lineOf(context), strokeWidth: 1, dashArray: const [3, 4]),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(horizontalLines: [
              if (showAverage && avg > 0)
                HorizontalLine(
                  y: avg * t,
                  color: muted.withValues(alpha: .5),
                  strokeWidth: 1,
                  dashArray: const [2, 3],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topLeft,
                    style: TextStyle(fontSize: 10, color: muted, fontWeight: FontWeight.w500),
                    labelResolver: (_) => 'avg ${format != null ? format!(avg) : Fmt.compact(avg)}',
                  ),
                ),
            ]),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 38,
                  interval: top / 3,
                  getTitlesWidget: (v, meta) => v == meta.max || v == 0
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          child: Text(format != null ? format!(v) : _axisLabel(v), style: TextStyle(color: muted, fontSize: 10)),
                        ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 1,
                  getTitlesWidget: (v, meta) {
                    final i = v.round();
                    if (i <= 0 || i >= n || v != i) return const SizedBox.shrink();
                    if ((i - labelEvery ~/ 2) % labelEvery != 0 && i != n - 1) return const SizedBox.shrink();
                    if (i != n - 1 && n - 1 - i < labelEvery * .6) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(Ymd.short(points[i].$1), style: TextStyle(color: muted, fontSize: 10)),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              getTouchedSpotIndicator: (bar, idx) => [
                for (final _ in idx)
                  TouchedSpotIndicatorData(
                    FlLine(color: c.withValues(alpha: .35), strokeWidth: 1.5),
                    FlDotData(
                      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                        radius: 5,
                        color: AppColors.cardOf(context),
                        strokeWidth: 3,
                        strokeColor: c,
                      ),
                    ),
                  ),
              ],
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.textOf(context),
                tooltipBorderRadius: BorderRadius.circular(12),
                tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItems: (spots) => [
                  for (final s in spots)
                    LineTooltipItem(
                      '${Ymd.short(points[s.x.round()].$1)}\n',
                      TextStyle(color: AppColors.bgOf(context).withValues(alpha: .7), fontSize: 11),
                      children: [
                        TextSpan(
                          text: fmt(points[s.x.round()].$2),
                          style: AppFonts.number(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.bgOf(context)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [for (var i = 0; i < n; i++) FlSpot(i.toDouble(), points[i].$2 * t)],
                isCurved: true,
                curveSmoothness: .28,
                preventCurveOverShooting: true,
                color: c,
                barWidth: 2.4,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  checkToShowDot: (s, _) => s.x == n - 1,
                  getDotPainter: (_, _, _, _) =>
                      FlDotCirclePainter(radius: 4, color: c, strokeWidth: 2.5, strokeColor: AppColors.cardOf(context)),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.withValues(alpha: .22), c.withValues(alpha: 0)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept name: daily charts now render as an area trend.
class TrendChart extends StatelessWidget {
  const TrendChart(this.points, {super.key, this.height = 200, this.color});
  final List<(int, int)> points;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) => AreaTrendChart(points, height: height, color: color);
}

class MinimalBarChart extends StatelessWidget {
  const MinimalBarChart(this.points, {super.key, this.height = 190});
  final List<(int, int)> points;
  final double height;

  @override
  Widget build(BuildContext context) => AreaTrendChart(points, height: height);
}

/// One bar group per bucket; up to three series side by side.
class BarSeries {
  const BarSeries(this.label, this.values, this.color);
  final String label;
  final List<double> values;
  final Color color;
}

class BucketBarChart extends StatelessWidget {
  const BucketBarChart({
    super.key,
    required this.labels,
    required this.series,
    this.height = 210,
    this.highlightLast = true,
    this.format,
    this.tooltipTitles,
  });

  final List<String> labels;
  final List<BarSeries> series;
  final double height;
  final bool highlightLast;
  final String Function(double)? format;
  final List<String>? tooltipTitles;

  @override
  Widget build(BuildContext context) {
    final n = labels.length;
    if (n == 0) return SizedBox(height: height, child: const Center(child: Caption('No data yet')));
    final muted = AppColors.mutedOf(context);
    final maxV = series.expand((s) => s.values).fold<double>(0, math.max);
    final top = maxV == 0 ? 10.0 : maxV * 1.15;
    final groupW = math.min(36.0, 280 / n);
    final rodW = math.max(3.0, (groupW - 2 * (series.length - 1)) / series.length);
    final fmt = format ?? (double v) => Fmt.compact(v);
    final labelEvery = math.max(1, (n / 6).ceil());

    return SizedBox(
      height: height,
      child: _GrowIn(
        builder: (t) => BarChart(
          duration: Motion.medium,
          curve: Motion.curve,
          BarChartData(
            minY: 0,
            maxY: top,
            alignment: BarChartAlignment.spaceAround,
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: top / 3,
              getDrawingHorizontalLine: (_) => FlLine(color: AppColors.lineOf(context), strokeWidth: 1, dashArray: const [3, 4]),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 38,
                  interval: top / 3,
                  getTitlesWidget: (v, meta) => v == meta.max || v == 0
                      ? const SizedBox.shrink()
                      : SideTitleWidget(meta: meta, child: Text(_axisLabel(v), style: TextStyle(color: muted, fontSize: 10))),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (v, meta) {
                    final i = v.toInt();
                    if (i < 0 || i >= n) return const SizedBox.shrink();
                    if (i % labelEvery != 0 && i != n - 1) return const SizedBox.shrink();
                    if (i != n - 1 && n - 1 - i < labelEvery * .6) return const SizedBox.shrink();
                    return SideTitleWidget(meta: meta, child: Text(labels[i], style: TextStyle(color: muted, fontSize: 10)));
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.textOf(context),
                tooltipBorderRadius: BorderRadius.circular(12),
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                getTooltipItem: (group, _, _, rodIndex) {
                  if (rodIndex != 0) return null;
                  final i = group.x;
                  return BarTooltipItem(
                    '${(tooltipTitles ?? labels)[i]}\n',
                    TextStyle(color: AppColors.bgOf(context).withValues(alpha: .7), fontSize: 11),
                    textAlign: TextAlign.left,
                    children: [
                      for (final (k, s) in series.indexed)
                        TextSpan(
                          text: '${k > 0 ? '\n' : ''}${series.length > 1 ? '${s.label}  ' : ''}${fmt(s.values[i])}',
                          style: AppFonts.number(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.bgOf(context)),
                        ),
                    ],
                  );
                },
              ),
            ),
            barGroups: [
              for (var i = 0; i < n; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: 2,
                  barRods: [
                    for (final s in series)
                      BarChartRodData(
                        toY: s.values[i] * t,
                        width: rodW,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(math.min(6, rodW / 2))),
                        color: highlightLast && i != n - 1 ? s.color.withValues(alpha: s.color.a * .45) : s.color,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiny trend line without axes.
class Sparkline extends StatelessWidget {
  const Sparkline(this.values, {super.key, this.color, this.height = 36, this.width = 88});
  final List<num> values;
  final Color? color;
  final double height, width;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(height: height, width: width);
    final c = color ?? AppColors.accentOf(context);
    return SizedBox(
      height: height,
      width: width,
      child: _GrowIn(
        builder: (t) => LineChart(
          LineChartData(
            minY: 0,
            lineTouchData: const LineTouchData(enabled: false),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: [for (final (i, v) in values.indexed) FlSpot(i.toDouble(), v.toDouble() * t)],
                isCurved: true,
                preventCurveOverShooting: true,
                color: c,
                barWidth: 2,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.withValues(alpha: .18), c.withValues(alpha: 0)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal bar split into parts, with a legend underneath.
class ShareBar extends StatelessWidget {
  const ShareBar({super.key, required this.parts, this.format});
  final List<(String, num, Color)> parts;
  final String Function(num)? format;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<num>(0, (s, p) => s + p.$2);
    final fmt = format ?? (num v) => Fmt.compact(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 10,
            child: _GrowIn(
              builder: (t) => Row(
                children: [
                  for (final (i, p) in parts.indexed)
                    if (p.$2 > 0)
                      Flexible(
                        flex: math.max(1, (p.$2 / (total == 0 ? 1 : total) * 1000 * t).round()),
                        child: Container(
                          margin: EdgeInsets.only(right: i == parts.length - 1 ? 0 : 2),
                          color: p.$3,
                        ),
                      ),
                  if (t < 1) Flexible(flex: math.max(1, ((1 - t) * 1000).round()), child: const SizedBox()),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final p in parts)
          StatLine(
            dot: p.$3,
            label: p.$1,
            value: fmt(p.$2),
            hint: total == 0 ? null : '${(p.$2 / total * 100).toStringAsFixed(1)}% of total',
          ),
      ],
    );
  }
}

// ───────────────────────────── Media & rows ─────────────────────────────

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.url = '', this.size = 28, this.all = false});
  final String name;
  final String url;
  final double size;
  final bool all;

  @override
  Widget build(BuildContext context) {
    final initial = all ? '∑' : (name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase());
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: all ? null : AppColors.brand,
        color: all ? AppColors.cardHiOf(context) : null,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: size * .42,
          color: all ? AppColors.textOf(context) : Colors.white,
        ),
      ),
    );
    if (url.isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        fadeInDuration: Motion.fast,
        errorWidget: (_, _, _) => fallback,
        placeholder: (_, _) => fallback,
      ),
    );
  }
}

class ThemeCover extends StatelessWidget {
  const ThemeCover(this.url, {super.key, this.width = 44, this.height = 60, this.radius = 10});
  final String? url;
  final double width, height, radius;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: AppColors.cardHiOf(context), borderRadius: BorderRadius.circular(radius)),
      child: Icon(Icons.palette_outlined, color: AppColors.mutedOf(context), size: math.min(20, width * .4)),
    );
    if (url == null || url!.isEmpty) return box;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        fadeInDuration: Motion.medium,
        placeholder: (_, _) => box,
        errorWidget: (_, _, _) => box,
      ),
    );
  }
}

/// Small coloured label, e.g. a review status.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(7)),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      );
}

/// Ranked theme row: cover, name, meta line, value, share bar.
class RankedThemeTile extends StatelessWidget {
  const RankedThemeTile({
    super.key,
    required this.name,
    required this.value,
    this.rank,
    this.cover,
    this.meta,
    this.fraction,
    this.change,
    this.onTap,
  });

  final int? rank;
  final String name;
  final String value;
  final String? cover;
  final String? meta;
  final double? fraction;
  final double? change;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        scale: .985,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (rank != null)
                SizedBox(
                  width: 26,
                  child: Text(
                    '$rank',
                    style: AppFonts.number(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: rank! <= 3 ? AppColors.textOf(context) : AppColors.mutedOf(context),
                    ),
                  ),
                ),
              ThemeCover(cover, width: 38, height: 52, radius: 9),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.textOf(context)),
                    ),
                    if (meta != null) ...[
                      const SizedBox(height: 2),
                      Text(meta!, maxLines: 1, style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
                    ],
                    if (fraction != null) ...[
                      const SizedBox(height: 8),
                      _Progress(fraction!),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: AppFonts.number(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textOf(context))),
                  if (change != null) ...[const SizedBox(height: 4), ChangeBadge(change, small: true)],
                ],
              ),
            ],
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress(this.fraction);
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
            child: Container(
              decoration: BoxDecoration(color: AppColors.accentOf(context), borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ),
      );
}

/// Kept name for older call sites.
class ThemeProgressBarItem extends StatelessWidget {
  const ThemeProgressBarItem({
    super.key,
    required this.rank,
    required this.name,
    required this.downloads,
    required this.fraction,
    this.priceFormatted,
    this.onTap,
  });

  final int rank;
  final String name;
  final int downloads;
  final double fraction;
  final String? priceFormatted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RankedThemeTile(
        rank: rank,
        name: name,
        value: Fmt.compact(downloads),
        meta: priceFormatted,
        fraction: fraction,
        onTap: onTap,
      );
}

/// Poster card for the top-themes carousel.
class ThemePreviewCard extends StatelessWidget {
  const ThemePreviewCard({super.key, required this.theme, required this.rank, required this.onTap});
  final ThemeStat theme;
  final int rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        child: Container(
          width: 128,
          margin: const EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: AppColors.shadowOf(context)),
                    child: ThemeCover(theme.cover, width: 128, height: 176, radius: 18),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: _Glass(text: '#$rank'),
                  ),
                  if (theme.priceInCent > 0) Positioned(right: 8, top: 8, child: _Glass(text: Fmt.price(theme.priceInCent))),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                theme.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textOf(context)),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    Fmt.compact(theme.downloads),
                    style: AppFonts.number(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.mutedOf(context)),
                  ),
                  const SizedBox(width: 6),
                  if (theme.change != null)
                    Text(
                      Fmt.signedPct(theme.change),
                      style: AppFonts.number(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.change! >= 0 ? AppColors.up : AppColors.down,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Glass extends StatelessWidget {
  const _Glass({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .55), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: AppFonts.number(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white)),
      );
}

class WeeklyTopDesignerCard extends StatelessWidget {
  const WeeklyTopDesignerCard({super.key, required this.designer});
  final TopDesigner designer;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Avatar(designer.profile.name, url: designer.profile.avatar, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    designer.profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                  ),
                  const SizedBox(height: 2),
                  Caption(designer.topThemeTitle == null ? 'Top account this week' : 'Top theme · ${designer.topThemeTitle}'),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Fmt.compact(designer.weeklyDownloads),
                  style: AppFonts.number(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                ),
                Caption('${designer.sharePercent.toStringAsFixed(0)}% share'),
              ],
            ),
          ],
        ),
      );
}

// ───────────────────────────── States ─────────────────────────────

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle, this.action});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: AppColors.cardHiOf(context), borderRadius: BorderRadius.circular(20)),
              child: Icon(icon, size: 28, color: AppColors.mutedOf(context)),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textOf(context)),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Caption(subtitle!, align: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      );
}

/// One-line notice with an icon tint; tappable when [onTap] is set.
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.icon, required this.color, required this.title, this.subtitle, this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.textOf(context))),
                  if (subtitle != null) ...[const SizedBox(height: 1), Caption(subtitle!)],
                ],
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right_rounded, color: AppColors.mutedOf(context), size: 20),
          ],
        ),
      );
}
