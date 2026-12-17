import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../providers/mtz_utility_providers.dart';

class MtzWallpaperCard extends ConsumerWidget {
  const MtzWallpaperCard({
    super.key,
    required this.path,
    required this.epoch,
    required this.folder,
  });

  final String path;
  final int epoch;
  final String folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final hovering = ref.watch(mtzWallpaperHoverProvider);
    final hover = ref.read(mtzWallpaperHoverProvider.notifier);
    final hasImage = File(path).existsSync();

    return DropTarget(
      onDragEntered: (_) => hover.set(true),
      onDragExited: (_) => hover.set(false),
      onDragDone: (d) {
        hover.set(false);
        if (d.files.isEmpty) return;
        ref.read(mtzUtilityProvider.notifier).setWallpaper(d.files.first.path);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: hovering ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Container(
          height: 160,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            color: Color.lerp(colors.surface, colors.primary.withAlpha(28), t),
            border: Border.all(
              color: Color.lerp(colors.border, colors.primary, t)!,
              width: 1 + t,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withAlpha((70 * t).round()),
                blurRadius: 24 * t,
              ),
            ],
          ),
          child: Row(
            children: [
              AspectRatio(
                aspectRatio: 9 / 16,
                child: Transform.scale(
                  scale: 1 + 0.04 * t,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: colors.bg.withAlpha(120),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            child: hasImage
                                ? Image.file(
                                    File(path),
                                    key: ValueKey('wall$epoch'),
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                  )
                                : ColoredBox(
                                    key: const ValueKey('empty'),
                                    color: colors.surfaceElevated,
                                    child: Icon(
                                      Icons.wallpaper_rounded,
                                      color: colors.textDisabled,
                                    ),
                                  ),
                          ),
                          Opacity(
                            opacity: t,
                            child: ColoredBox(
                              color: colors.bg.withAlpha(150),
                              child: Icon(
                                Icons.swap_horiz_rounded,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hovering ? 'Release to replace' : 'Wallpaper',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: hovering ? colors.primary : colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Drop an image to replace the home and lock wallpaper in "$folder/wallpaper".',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
