import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../theme_editor/core/services/adb/adb_models.dart';
import '../providers/mtz_apply_providers.dart';
import '../providers/mtz_utility_providers.dart';
import '../widgets/mtz_action_bar.dart';
import '../widgets/mtz_apply_dialog.dart';
import '../widgets/mtz_drop_zone.dart';
import '../widgets/mtz_entry_list.dart';
import '../widgets/mtz_header.dart';
import '../widgets/mtz_reveal.dart';
import '../widgets/mtz_settings_dialog.dart';
import '../widgets/mtz_status_banner.dart';
import '../widgets/mtz_theme_card.dart';
import '../widgets/mtz_wallpaper_card.dart';

class MtzUtilityPage extends ConsumerWidget {
  const MtzUtilityPage({super.key});

  static const _wideBreakpoint = 860.0;

  /// Always repacks the staged folder first so the phone gets the latest edits.
  Future<void> _packAndApply(BuildContext context, WidgetRef ref) async {
    final packed = await ref.read(mtzUtilityProvider.notifier).pack();
    if (!packed || !context.mounted) return;
    await _apply(context, ref, ref.read(mtzUtilityProvider).mtzPath);
  }

  /// Applies straight away; opens the device dialog only when no usable
  /// device was found.
  Future<void> _apply(BuildContext context, WidgetRef ref, String path) async {
    final apply = ref.read(mtzApplyProvider.notifier);
    await apply.apply(path);
    if (!context.mounted) return;
    final a = ref.read(mtzApplyProvider);
    final needsDevice =
        a.error != null &&
        (a.errorStep == AdbStep.detect || a.errorStep == AdbStep.locate);
    if (needsDevice) {
      apply.refreshDevices();
      await showDialog<void>(
        context: context,
        builder: (_) => MtzApplyDialog(mtzPath: path),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(a.error ?? a.info ?? 'Apply request sent.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mtzUtilityProvider);
    final notifier = ref.read(mtzUtilityProvider.notifier);
    final colors = context.appColors;

    final header = MtzReveal(
      child: MtzHeader(
        onBack: () => Navigator.of(context, rootNavigator: true).pop(),
        onSettings: () => showDialog<void>(
          context: context,
          builder: (_) => const MtzSettingsDialog(),
        ),
      ),
    );
    const themeCard = MtzReveal(index: 1, child: MtzThemeCard());
    final wallpaper = MtzReveal(
      index: 3,
      child: MtzWallpaperCard(
        path: s.wallpaperPath,
        epoch: s.wallpaperEpoch,
        folder: s.folderName,
      ),
    );
    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MtzStatusBanner(message: s.message, isError: s.isError),
        const SizedBox(height: AppSpacing.md),
        MtzReveal(
          index: 5,
          child: MtzActionBar(
            onPackAndApply: () => _packAndApply(context, ref),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: colors.bg,
      body: DecoratedBox(
        decoration: BoxDecoration(color: colors.bg),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= _wideBreakpoint;
                return Column(
                  children: [
                    header,
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: wide
                          ? _WideBody(
                              themeCard: themeCard,
                              wallpaper: wallpaper,
                              drop: MtzReveal(
                                index: 2,
                                child: MtzDropZone(folder: s.folderName),
                              ),
                              entries: MtzReveal(
                                index: 4,
                                child: MtzEntryList(
                                  entries: s.entries,
                                  onRemove: notifier.removeEntry,
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              child: Column(
                                children: [
                                  themeCard,
                                  const SizedBox(height: AppSpacing.lg),
                                  SizedBox(
                                    height: 240,
                                    child: MtzReveal(
                                      index: 2,
                                      child: MtzDropZone(folder: s.folderName),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  wallpaper,
                                  const SizedBox(height: AppSpacing.lg),
                                  MtzEntryList(
                                    entries: s.entries,
                                    onRemove: notifier.removeEntry,
                                    scrollable: false,
                                  ),
                                ],
                              ),
                            ),
                    ),
                    footer,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody({
    required this.themeCard,
    required this.drop,
    required this.wallpaper,
    required this.entries,
  });

  final Widget themeCard;
  final Widget drop;
  final Widget wallpaper;
  final Widget entries;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              themeCard,
              const SizedBox(height: AppSpacing.lg),
              Expanded(child: drop),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              wallpaper,
              const SizedBox(height: AppSpacing.lg),
              Expanded(child: entries),
            ],
          ),
        ),
      ],
    );
  }
}
