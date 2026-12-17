import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../providers/mtz_apply_providers.dart';
import '../providers/mtz_utility_providers.dart';

class MtzActionBar extends ConsumerWidget {
  const MtzActionBar({super.key, required this.onPackAndApply});

  final VoidCallback onPackAndApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final s = ref.watch(mtzUtilityProvider);
    final notifier = ref.read(mtzUtilityProvider.notifier);
    final apply = ref.watch(mtzApplyProvider);

    final busy = s.isPacking || apply.isRunning;
    final label = s.isPacking
        ? 'Packing…'
        : apply.isRunning
        ? 'Applying…'
        : 'Pack & Apply';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.bg.withAlpha(110),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: busy
                ? Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      child: const LinearProgressIndicator(minHeight: 3),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: notifier.reveal,
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: const Text('Reveal'),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: s.entries.isEmpty || busy ? null : notifier.clear,
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: const Text('Clear'),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: apply.isRunning
                      ? _Steps(key: const ValueKey('steps'), state: apply)
                      : const SizedBox(key: ValueKey('nosteps')),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _PrimaryButton(
                label: label,
                busy: busy,
                onPressed: s.entries.isEmpty || busy ? null : onPackAndApply,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({super.key, required this.state});

  final MtzApplyState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.md,
      runSpacing: 2,
      children: [
        for (final step in mtzApplySteps)
          _StepDot(
            label: step.label,
            status: state.statusOf(step),
            colors: colors,
          ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.label,
    required this.status,
    required this.colors,
  });

  final String label;
  final MtzStepStatus status;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      MtzStepStatus.pending => (Icons.circle_outlined, colors.textDisabled),
      MtzStepStatus.running => (Icons.autorenew_rounded, colors.primary),
      MtzStepStatus.done => (Icons.check_circle_rounded, colors.success),
      MtzStepStatus.failed => (Icons.cancel_rounded, colors.error),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Icon(icon, key: ValueKey(status), size: 14, color: color),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(AppRadius.md);

    return AnimatedOpacity(
      opacity: enabled || busy ? 1 : 0.45,
      duration: const Duration(milliseconds: 200),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: colors.primary,
          boxShadow: [
            if (enabled)
              BoxShadow(
                color: colors.primary.withAlpha(100),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: busy
                        ? SizedBox.square(
                            key: const ValueKey('spin'),
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : Icon(
                            Icons.rocket_launch_rounded,
                            key: const ValueKey('go'),
                            size: 18,
                            color: colors.onPrimary,
                          ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      label,
                      key: ValueKey(label),
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
