import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miui_icon_generator/core/theme/theme_extensions.dart';
import 'package:miui_icon_generator/widgets/app_icon_button.dart';
import '../../../domain/entities/user_profile.dart';
import '../../providers/user_profile_provider.dart';
import '../landing/landing_screen.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  UserProfileType? _selected;
  UserProfileType? _hovered;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeInOutCubic,
    ).drive(Tween<double>(begin: 1.0, end: 0.0));
    _scale = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    ).drive(Tween<double>(begin: 1.0, end: 1.15));

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LandingScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onSelect(UserProfileType type) {
    if (_selected != null) return;
    ref.read(userProfileProvider.notifier).select(type);
    setState(() => _selected = type);
    _ctrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.bg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
      ),
      body: Stack(
        children: [
          // Ambient soft glow in background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 0.95,
                  colors: [
                    colors.primary.withValues(alpha: isDark ? 0.08 : 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Profile Selection Area
          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, child) => Opacity(
                opacity: _fade.value.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: _selected != null ? _scale.value : 1.0,
                  child: child,
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 40,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title: clean & spacious
                    Text(
                      "Who's editing?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.8,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 60),

                    // Single Horizontal Row of Profiles
                    Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 24,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: kUserProfiles.entries.map((entry) {
                            final type = entry.key;
                            final profile = entry.value;
                            final isHovered = _hovered == type;
                            final isSelected = _selected == type;
                            final hasAnyHover = _hovered != null;
                            final isDimmed = hasAnyHover && !isHovered;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                onEnter: (_) => setState(() => _hovered = type),
                                onExit: (_) {
                                  if (_hovered == type) {
                                    setState(() => _hovered = null);
                                  }
                                },
                                child: GestureDetector(
                                  onTap: () => _onSelect(type),
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 200),
                                    opacity: isSelected
                                        ? 1.0
                                        : (isDimmed ? 0.45 : 0.95),
                                    child: SizedBox(
                                      width: 120,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Avatar Container with hover scale, golden ring, custom 3D frame & star badge
                                          AnimatedScale(
                                            scale: (isHovered || isSelected) ? 1.14 : 1.0,
                                            duration: const Duration(milliseconds: 220),
                                            curve: Curves.easeOutCubic,
                                            child: SizedBox(
                                              width: 110,
                                              height: 110,
                                              child: Stack(
                                                clipBehavior: Clip.none,
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 220,
                                                    ),
                                                    curve: Curves.easeOutCubic,
                                                    width: 110,
                                                    height: 110,
                                                    padding: EdgeInsets.all(
                                                      profile.isPaidThemeCreator ? 3.5 : 0,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(24),
                                                      gradient: profile.isPaidThemeCreator
                                                          ? const LinearGradient(
                                                              colors: [
                                                                Color(0xFFFFEA79),
                                                                Color(0xFFF59E0B),
                                                                Color(0xFFD97706),
                                                                Color(0xFFFFD54F),
                                                              ],
                                                              begin: Alignment.topLeft,
                                                              end: Alignment.bottomRight,
                                                            )
                                                          : null,
                                                      border: profile.isPaidThemeCreator
                                                          ? null
                                                          : Border.all(
                                                              color: isSelected
                                                                  ? colors.primary
                                                                  : (isHovered
                                                                      ? (isDark
                                                                          ? Colors.white
                                                                          : colors
                                                                              .textPrimary)
                                                                      : Colors.transparent),
                                                              width: (isHovered || isSelected)
                                                                  ? 3.5
                                                                  : 0,
                                                            ),
                                                      boxShadow: [
                                                        if (profile.isPaidThemeCreator) ...[
                                                          BoxShadow(
                                                            color: const Color(0xFFF59E0B)
                                                                .withValues(
                                                              alpha: (isHovered || isSelected)
                                                                  ? 0.65
                                                                  : 0.35,
                                                            ),
                                                            blurRadius: (isHovered || isSelected)
                                                                ? 32
                                                                : 18,
                                                            spreadRadius:
                                                                (isHovered || isSelected)
                                                                    ? 2
                                                                    : 1,
                                                            offset: const Offset(0, 6),
                                                          ),
                                                        ],
                                                        if (isHovered ||
                                                            isSelected) ...[
                                                          BoxShadow(
                                                            color: (profile.isPaidThemeCreator
                                                                    ? const Color(0xFFF59E0B)
                                                                    : colors.primary)
                                                                .withValues(
                                                                  alpha: 0.35,
                                                                ),
                                                            blurRadius: 28,
                                                            spreadRadius: 2,
                                                            offset: const Offset(0, 10),
                                                          ),
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withValues(
                                                                  alpha: 0.18,
                                                                ),
                                                            blurRadius: 16,
                                                            offset: const Offset(0, 6),
                                                          ),
                                                        ] else
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withValues(
                                                                  alpha: 0.08,
                                                                ),
                                                            blurRadius: 10,
                                                            offset: const Offset(0, 4),
                                                          ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        profile.isPaidThemeCreator
                                                            ? 20.5
                                                            : 24,
                                                      ),
                                                      child: Image.asset(
                                                        profile.avatarAsset,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                  // 3D Themed Profile Frame (Subhangi: 3D Food items / Annapurna: Japan Panda)
                                                  if (profile.frameAsset != null)
                                                    Positioned(
                                                      top: -24,
                                                      left: -24,
                                                      right: -24,
                                                      bottom: -24,
                                                      child: IgnorePointer(
                                                        child: Image.asset(
                                                          profile.frameAsset!,
                                                          fit: BoxFit.contain,
                                                          errorBuilder: (_, __, ___) =>
                                                              const SizedBox.shrink(),
                                                        ),
                                                      ),
                                                    ),
                                                  if (profile.isPaidThemeCreator)
                                                    Positioned(
                                                      top: -7,
                                                      right: -7,
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets.all(5),
                                                        decoration: BoxDecoration(
                                                          gradient:
                                                              const RadialGradient(
                                                            center: Alignment(
                                                              -0.2,
                                                              -0.3,
                                                            ),
                                                            colors: [
                                                              Color(0xFFFFF7C2),
                                                              Color(0xFFF59E0B),
                                                              Color(0xFFB45309),
                                                            ],
                                                          ),
                                                          shape: BoxShape.circle,
                                                          border: Border.all(
                                                            color: isDark
                                                                ? const Color(
                                                                    0xFF14151D,
                                                                  )
                                                                : Colors.white,
                                                            width: 2.2,
                                                          ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: const Color(
                                                                0xFFF59E0B,
                                                              ).withValues(
                                                                alpha: 0.7,
                                                              ),
                                                            blurRadius: 10,
                                                            spreadRadius: 1.5,
                                                            offset: const Offset(
                                                              0,
                                                              3,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      child: const Icon(
                                                        Icons.star_rounded,
                                                        size: 17,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                          const SizedBox(height: 18),

                                          // Display Name
                                          AnimatedDefaultTextStyle(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight:
                                                  (isHovered || isSelected)
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                              color: (isHovered || isSelected)
                                                  ? (isDark
                                                      ? Colors.white
                                                      : colors.textPrimary)
                                                  : colors.textSecondary,
                                              letterSpacing: -0.2,
                                            ),
                                            child: Text(
                                              profile.displayName,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (profile.isPaidThemeCreator) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF59E0B)
                                                    .withValues(alpha: 0.15),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color:
                                                      const Color(0xFFF59E0B)
                                                          .withValues(
                                                    alpha: 0.45,
                                                  ),
                                                  width: 1,
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.star_rounded,
                                                    size: 11,
                                                    color: Color(0xFFF59E0B),
                                                  ),
                                                  SizedBox(width: 3),
                                                  Text(
                                                    'Paid Themes',
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFFF59E0B),
                                                      letterSpacing: 0.2,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
