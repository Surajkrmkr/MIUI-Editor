import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';

class MtzStatusBanner extends StatelessWidget {
  const MtzStatusBanner({
    super.key,
    required this.message,
    required this.isError,
  });

  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tone = isError ? colors.error : colors.success;

    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: message == null
            ? const SizedBox(key: ValueKey('none'), width: double.infinity)
            : Container(
                key: ValueKey('$isError$message'),
                width: double.infinity,
                margin: const EdgeInsets.only(top: AppSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: tone.withAlpha(24),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: tone.withAlpha(90)),
                ),
                child: Row(
                  children: [
                    Icon(
                      isError
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: tone,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SelectableText(
                        message!,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 12,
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
