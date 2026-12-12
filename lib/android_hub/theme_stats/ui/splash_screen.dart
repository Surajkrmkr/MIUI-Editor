import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../state/providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final Widget Function(BuildContext, bool hasAccounts) onFinished;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  int _statusIndex = 0;
  Timer? _timer;

  static const _statuses = [
    'CONNECTING ENGINE',
    'READING PROFILES',
    'CALCULATING STATS',
    'SYSTEM READY',
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
    _scale = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
    _opacity = CurvedAnimation(parent: _anim, curve: const Interval(0.0, 0.6, curve: Curves.easeIn));

    _timer = Timer.periodic(const Duration(milliseconds: 320), (t) {
      if (!mounted) return;
      setState(() {
        if (_statusIndex < _statuses.length - 1) {
          _statusIndex++;
        }
      });
    });

    Future.delayed(const Duration(milliseconds: 1600), () async {
      if (!mounted) return;
      var hasAccounts = false;
      try {
        final list = await ref.read(profilesProvider.future);
        hasAccounts = list.isNotEmpty;
      } catch (_) {
        hasAccounts = (ref.read(profilesProvider).value ?? []).isNotEmpty;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, anim, _) => FadeTransition(
            opacity: anim,
            child: widget.onFinished(context, hasAccounts),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.bg;
    final text = isDark ? AppColors.darkText : AppColors.text;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animated App Icon
              ScaleTransition(
                scale: _scale,
                child: FadeTransition(
                  opacity: _opacity,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: AppColors.brand,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: isDark ? .35 : .28),
                          blurRadius: 36,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.brush_rounded,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Dot matrix title
              FadeTransition(
                opacity: _opacity,
                child: Text(
                  'THEME STATS',
                  style: AppFonts.matrix(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: text,
                    letterSpacing: 3.0,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeTransition(
                opacity: _opacity,
                child: Text(
                  'XIAOMI DESIGNER STATION',
                  style: AppFonts.gothic(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              const Spacer(),
              // Dot Matrix Terminal / Status Ticker
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardOf(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.lineOf(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.up,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _statuses[_statusIndex],
                      style: AppFonts.matrix(
                        fontSize: 11,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
