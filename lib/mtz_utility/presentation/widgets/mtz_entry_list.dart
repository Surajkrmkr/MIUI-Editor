import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../core/config/mtz_settings.dart';
import '../../core/services/staging_service.dart';

class MtzEntryList extends StatelessWidget {
  const MtzEntryList({
    super.key,
    required this.entries,
    required this.onRemove,
    this.scrollable = true,
  });

  final List<StagedEntry> entries;
  final void Function(String name) onRemove;

  /// False when the list sits inside another scroll view and sizes to content.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    Widget body;
    if (entries.isEmpty) {
      final empty = Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 34, color: colors.textDisabled),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nothing staged yet',
              style: TextStyle(color: colors.textSecondary),
            ),
          ],
        ),
      );
      body = scrollable ? Expanded(child: Center(child: empty)) : empty;
    } else if (scrollable) {
      body = Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          itemCount: entries.length,
          itemBuilder: (_, i) => _EntryRow(
            key: ValueKey(entries[i].name),
            entry: entries[i],
            index: i,
            onRemove: onRemove,
          ),
        ),
      );
    } else {
      body = Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            _EntryRow(
              key: ValueKey(entries[i].name),
              entry: entries[i],
              index: i,
              onRemove: onRemove,
            ),
        ],
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(Icons.folder_zip_rounded, size: 18, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Staged',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) =>
                      ScaleTransition(scale: a, child: c),
                  child: Container(
                    key: ValueKey(entries.length),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withAlpha(30),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      '${entries.length}',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.borderSubtle),
          body,
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    super.key,
    required this.entry,
    required this.index,
    required this.onRemove,
  });

  final StagedEntry entry;
  final int index;
  final void Function(String name) onRemove;

  static IconData _icon(StagedEntry e) {
    final name = e.name.toLowerCase();
    if (e.isDirectory) {
      return switch (name) {
        'wallpaper' => Icons.wallpaper_rounded,
        'lockscreen' => Icons.lock_rounded,
        'icons' => Icons.apps_rounded,
        'fonts' => Icons.text_fields_rounded,
        'preview' => Icons.image_rounded,
        'clock_2x4' => Icons.schedule_rounded,
        _ => Icons.folder_rounded,
      };
    }
    return switch (p.extension(name)) {
      '.xml' => Icons.code_rounded,
      '.jpg' || '.jpeg' || '.png' || '.webp' => Icons.image_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final zipped =
        entry.isDirectory && !MtzSettings.flatDirs.contains(entry.name);
    final kind = entry.isDirectory
        ? (zipped ? 'Module · zipped on pack' : 'Folder')
        : 'File';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + index.clamp(0, 10) * 45),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(16 * (1 - v), 0),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 2,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colors.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(_icon(entry), size: 18, color: colors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '$kind · ${StagingService.formatBytes(entry.bytes)}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove',
              visualDensity: VisualDensity.compact,
              onPressed: () => onRemove(entry.name),
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
