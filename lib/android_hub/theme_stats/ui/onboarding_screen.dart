import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../state/providers.dart';
import 'login_screen.dart';
import 'widgets.dart';

/// First-run setup: sign in every designer account, then do the first sync.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final sync = ref.watch(syncProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(gradient: AppColors.brand, borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.insights_rounded, color: Colors.white, size: 34),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Theme Stats',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -1)),
            const SizedBox(height: 8),
            const Text(
              'All your Xiaomi theme downloads in one place — every designer account, '
              'with history kept beyond 90 days and backed up to your Google Drive.',
              style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 28),
            for (final p in profiles)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Panel(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Avatar(p.name, url: p.avatar, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                      const Icon(Icons.check_circle_rounded, color: AppColors.up),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppColors.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<String>(builder: (_) => const LoginScreen())),
              icon: const Icon(Icons.add_rounded),
              label: Text(profiles.isEmpty ? 'Sign in with a designer account' : 'Add another account'),
            ),
            const SizedBox(height: 12),
            if (profiles.isNotEmpty)
              DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.brand, borderRadius: BorderRadius.circular(16)),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: sync.running
                      ? null
                      : () => ref.read(syncProvider.notifier).run(force: true),
                  child: sync.running
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(sync.message ?? 'Fetching 90 days of stats…',
                                  overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
                            ),
                          ],
                        )
                      : const Text('Continue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                ),
              ),
            if (sync.message != null && !sync.running)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(sync.message!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
              ),
          ],
        ),
      ),
    );
  }
}
