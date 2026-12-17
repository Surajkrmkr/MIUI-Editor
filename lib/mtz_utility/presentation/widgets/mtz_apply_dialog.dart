import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../theme_editor/core/services/adb/adb_models.dart';
import '../providers/mtz_apply_providers.dart';

/// Call `mtzApplyProvider.notifier.refreshDevices()` when opening.
class MtzApplyDialog extends ConsumerWidget {
  const MtzApplyDialog({super.key, required this.mtzPath});

  final String mtzPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mtzApplyProvider);
    final notifier = ref.read(mtzApplyProvider.notifier);
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final locked = s.isRunning || s.isBusy;
    final selected = s.devices
        .where((d) => d.serial == s.selectedSerial)
        .firstOrNull;

    return AlertDialog(
      title: const Text('Apply to device'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.folder_zip_rounded, color: colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      mtzPath,
                      style: text.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<AdbThemeDestination>(
                initialValue: ref.watch(mtzDestinationProvider),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Theme push path',
                  prefixIcon: Icon(Icons.folder_rounded),
                ),
                items: [
                  for (final option in AdbThemeDestination.values)
                    DropdownMenuItem(value: option, child: Text(option.label)),
                ],
                onChanged: locked
                    ? null
                    : (v) {
                        if (v != null) {
                          ref.read(mtzDestinationProvider.notifier).select(v);
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selected?.serial,
                      decoration: const InputDecoration(
                        labelText: 'Device',
                        prefixIcon: Icon(Icons.phone_android_rounded),
                      ),
                      items: [
                        for (final d in s.devices)
                          DropdownMenuItem(
                            value: d.serial,
                            enabled: d.isReady,
                            child: Text(
                              d.displayName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: locked ? null : notifier.selectDevice,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh devices',
                    onPressed: locked ? null : notifier.refreshDevices,
                    icon: s.isBusy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              if (selected != null && selected.isReady && !selected.isWireless)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: locked ? null : notifier.switchToWireless,
                    icon: const Icon(Icons.wifi_rounded, size: 16),
                    label: const Text('Switch to wireless mode'),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              _WirelessSection(locked: locked),
              const SizedBox(height: AppSpacing.lg),
              for (final step in mtzApplySteps)
                _StepRow(label: step.label, status: s.statusOf(step)),
              if (s.error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  s.errorStep == null
                      ? s.error!
                      : '${s.errorStep!.label}: ${s.error}',
                  style: text.bodySmall?.copyWith(color: colors.error),
                ),
              ],
              if (s.info != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  s.info!,
                  style: text.bodySmall?.copyWith(color: colors.success),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: s.isRunning ? null : () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          onPressed: locked ? null : () => notifier.apply(mtzPath),
          icon: s.isRunning
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_to_mobile_rounded, size: 18),
          label: const Text('Apply'),
        ),
      ],
    );
  }
}

class _WirelessSection extends ConsumerWidget {
  const _WirelessSection({required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(mtzApplyProvider.notifier);
    final epoch = ref.watch(mtzApplyProvider.select((s) => s.wirelessEpoch));
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.wifi_rounded, size: 18, color: colors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Wireless connection',
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                key: ValueKey('ip$epoch'),
                initialValue: notifier.ip,
                onChanged: (v) => notifier.ip = v,
                decoration: const InputDecoration(
                  labelText: 'Phone IP',
                  hintText: '192.168.1.20',
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: TextFormField(
                key: ValueKey('port$epoch'),
                initialValue: notifier.port,
                onChanged: (v) => notifier.port = v,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Port',
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonalIcon(
              onPressed: locked ? null : notifier.connectWireless,
              icon: const Icon(Icons.link_rounded, size: 16),
              label: const Text('Connect'),
            ),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            'Pair (Android 11+ wireless debugging)',
            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w500),
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: notifier.pairPort,
                    onChanged: (v) => notifier.pairPort = v,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pairing port',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextFormField(
                    initialValue: notifier.pairCode,
                    onChanged: (v) => notifier.pairCode = v,
                    decoration: const InputDecoration(
                      labelText: 'Pairing code (6 digits)',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.tonal(
                  onPressed: locked ? null : notifier.pair,
                  child: const Text('Pair'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.status});

  final String label;
  final MtzStepStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (icon, color) = switch (status) {
      MtzStepStatus.pending => (Icons.circle_outlined, colors.textDisabled),
      MtzStepStatus.running => (Icons.autorenew_rounded, colors.primary),
      MtzStepStatus.done => (Icons.check_circle_rounded, colors.success),
      MtzStepStatus.failed => (Icons.cancel_rounded, colors.error),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(label),
        ],
      ),
    );
  }
}
