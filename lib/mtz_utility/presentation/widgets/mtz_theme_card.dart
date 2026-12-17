import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../core/services/staging_service.dart';
import '../providers/mtz_utility_providers.dart';

class MtzThemeCard extends ConsumerWidget {
  const MtzThemeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mtzUtilityProvider);
    final notifier = ref.read(mtzUtilityProvider.notifier);
    final colors = context.appColors;

    final total = s.entries.fold<int>(0, (sum, e) => sum + e.bytes);
    final mtzFile = File(s.mtzPath);
    final mtzReady = mtzFile.existsSync();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: ValueKey('name${s.nameEpoch}'),
            initialValue: s.name,
            onChanged: notifier.setName,
            decoration: InputDecoration(
              labelText: 'Theme name (optional)',
              hintText: 'temp',
              prefixIcon: const Icon(Icons.palette_rounded),
              suffixIcon: PopupMenuButton<String>(
                tooltip: 'Choose an existing theme',
                icon: const Icon(Icons.arrow_drop_down_rounded),
                onSelected: notifier.selectTheme,
                itemBuilder: (_) => [
                  for (final name in notifier.availableThemes())
                    PopupMenuItem(
                      value: name,
                      child: Row(
                        children: [
                          Icon(
                            name == s.folderName
                                ? Icons.check_rounded
                                : Icons.folder_rounded,
                            size: 18,
                            color: name == s.folderName
                                ? colors.primary
                                : colors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(name),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _InfoChip(
                icon: Icons.folder_open_rounded,
                label: s.stagingDir,
                color: colors.textSecondary,
                onTap: notifier.reveal,
              ),
              _InfoChip(
                icon: Icons.layers_rounded,
                label:
                    '${s.entries.length} items · ${StagingService.formatBytes(total)}',
                color: colors.primary,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(scale: anim, child: child),
                ),
                child: _InfoChip(
                  key: ValueKey(mtzReady),
                  icon: mtzReady
                      ? Icons.check_circle_rounded
                      : Icons.hourglass_empty_rounded,
                  label: mtzReady
                      ? 'MTZ ready · ${StagingService.formatBytes(mtzFile.lengthSync())}'
                      : 'Not packed yet',
                  color: mtzReady ? colors.success : colors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withAlpha(26),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
