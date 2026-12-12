import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miui_icon_generator/core/theme/theme_extensions.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../providers/user_profile_provider.dart';

class IconSetSelectionPanel extends ConsumerWidget {
  const IconSetSelectionPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedUser = ref.watch(userProfileProvider);
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: kUserProfiles.entries.map((e) {
          final isSelected = selectedUser == e.key;
          final isPaid = e.value.isPaidThemeCreator;
          return GestureDetector(
            onTap: () => ref.read(userProfileProvider.notifier).select(e.key),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colors.primary
                              : (isPaid
                                  ? const Color(0xFFF59E0B)
                                  : Colors.transparent),
                          width: isPaid ? 2.5 : 2,
                        ),
                        boxShadow: [
                          if (isPaid)
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                              blurRadius: 6,
                            ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundImage: AssetImage(e.value.avatarAsset),
                      ),
                    ),
                    if (isPaid)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF59E0B),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  e.value.displayName,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? colors.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
