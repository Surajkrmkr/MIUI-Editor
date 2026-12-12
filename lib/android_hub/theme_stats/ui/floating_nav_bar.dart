import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

class FloatingPillNavItem {
  const FloatingPillNavItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// Frosted floating tab bar; a soft pill slides behind the selected tab.
class FloatingPillNavBar extends StatelessWidget {
  const FloatingPillNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.height = 64.0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingPillNavItem> items;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glass = AppColors.cardOf(context).withValues(alpha: .94);
    final scaledHeight =
        height +
        (MediaQuery.textScalerOf(context).scale(11) - 11).clamp(0.0, 20.0);
    final radius = BorderRadius.circular(scaledHeight / 2);

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? .4 : .10),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    height: scaledHeight,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: glass,
                      borderRadius: radius,
                      border: Border.all(
                        color: AppColors.lineOf(
                          context,
                        ).withValues(alpha: isDark ? 1 : .7),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final w = c.maxWidth / items.length;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : Motion.medium,
                              curve: Motion.emphasized,
                              left: w * currentIndex,
                              top: 0,
                              bottom: 0,
                              width: w,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    (height - 10) / 2,
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < items.length; i++)
                                  Expanded(
                                    child: _NavBarItem(
                                      item: items[i],
                                      isSelected: currentIndex == i,
                                      onTap: () {
                                        if (currentIndex != i) {
                                          HapticFeedback.selectionClick();
                                          onTap(i);
                                        }
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FloatingPillNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
      ? Theme.of(context).colorScheme.onPrimaryContainer
      : AppColors.mutedOf(context);
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.08 : 1,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : Motion.medium,
                curve: Motion.emphasized,
                child: Icon(
                  (isSelected ? item.selectedIcon : null) ?? item.icon,
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : Motion.fast,
                style: DefaultTextStyle.of(context).style.copyWith(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
