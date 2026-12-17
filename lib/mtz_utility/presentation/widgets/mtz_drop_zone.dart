import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../providers/mtz_utility_providers.dart';

class MtzDropZone extends ConsumerWidget {
  const MtzDropZone({super.key, required this.folder});

  final String folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final hovering = ref.watch(mtzDropHoverProvider);
    final hover = ref.read(mtzDropHoverProvider.notifier);

    return DropTarget(
      onDragEntered: (_) => hover.set(true),
      onDragExited: (_) => hover.set(false),
      onDragDone: (d) {
        hover.set(false);
        ref.read(mtzUtilityProvider.notifier).addDropped([
          for (final f in d.files) f.path,
        ]);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: hovering ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            color: Color.lerp(colors.surface, colors.primary.withAlpha(30), t),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withAlpha((80 * t).round()),
                blurRadius: 36 * t,
                spreadRadius: 2 * t,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: Color.lerp(colors.border, colors.primary, t)!,
              width: 1.5 + t,
              radius: AppRadius.xl,
              phase: t * 28,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Content(hovering: hovering, folder: folder),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.hovering, required this.folder});

  final bool hovering;
  final String folder;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = hovering ? 'Release to add to "$folder"' : 'Drop files here';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedScale(
          scale: hovering ? 1.18 : 1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          child: AnimatedSlide(
            offset: hovering ? const Offset(0, -0.12) : Offset.zero,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary,
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withAlpha(hovering ? 130 : 70),
                    blurRadius: hovering ? 30 : 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                hovering
                    ? Icons.file_download_rounded
                    : Icons.cloud_upload_rounded,
                size: 38,
                color: colors.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            title,
            key: ValueKey(title),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: hovering ? colors.primary : colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Folders, files, or a whole .mtz — copied to "$folder"',
          style: TextStyle(color: colors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final label in const ['Folders', 'Files', '.mtz'])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withAlpha(hovering ? 40 : 22),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.width,
    required this.radius,
    required this.phase,
  });

  final Color color;
  final double width;
  final double radius;
  final double phase;

  static const _dash = 9.0;
  static const _gap = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(width / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = -(phase % (_dash + _gap));
      while (d < metric.length) {
        final start = d < 0 ? 0.0 : d;
        final end = (d + _dash).clamp(0.0, metric.length);
        if (end > start) canvas.drawPath(metric.extractPath(start, end), paint);
        d += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.width != width ||
      old.radius != radius ||
      old.phase != phase;
}
