import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../core/config/mtz_settings.dart';
import '../providers/mtz_utility_providers.dart';

class MtzSettingsDialog extends ConsumerWidget {
  const MtzSettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final root = ref.watch(mtzUtilityProvider.select((s) => s.root));
    final notifier = ref.read(mtzUtilityProvider.notifier);

    Future<void> browse() async {
      final path = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Select MTZ working folder',
      );
      if (path != null) notifier.setRoot(path);
    }

    return AlertDialog(
      title: const Text('MTZ Utility settings'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: ValueKey(root),
              initialValue: root,
              onChanged: notifier.setRoot,
              decoration: InputDecoration(
                labelText: 'Working folder',
                helperText:
                    'Dropped items are copied to <folder>/<name>/ and the '
                    '.mtz is written to <folder>/<name>.mtz',
                suffixIcon: IconButton(
                  tooltip: 'Browse',
                  onPressed: browse,
                  icon: const Icon(Icons.folder_open_rounded),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => notifier.setRoot(MtzSettings.defaultRoot()),
                child: const Text('Reset to default'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
