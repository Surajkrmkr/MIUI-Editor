import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hub_ui.dart';

const _prefKey = 'hub_app_lock';
final ValueNotifier<bool> appLockEnabled = ValueNotifier(true);

Future<void> loadAppLockSetting() async {
  try {
    appLockEnabled.value = (await SharedPreferences.getInstance()).getBool(_prefKey) ?? true;
  } catch (_) {}
}

Future<void> setAppLock(bool on) async {
  appLockEnabled.value = on;
  try {
    await (await SharedPreferences.getInstance()).setBool(_prefKey, on);
  } catch (_) {}
}

/// Covers the whole app with a lock screen until the phone's own fingerprint,
/// face, PIN or pattern is confirmed. Re-locks after 30 s in the background.
/// If the phone has no screen lock at all, it stays out of the way.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;
  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _auth = LocalAuthentication();
  bool _locked = true, _busy = false, _failed = false;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appLockEnabled.addListener(_changed);
    loadAppLockSetting().then((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appLockEnabled.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _leftAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      // The system sign-in sheet itself pauses the app, so don't count that.
      if (!_busy && left != null && DateTime.now().difference(left) > const Duration(seconds: 30) && appLockEnabled.value) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    if (!appLockEnabled.value) {
      if (mounted) setState(() => _locked = false);
      return;
    }
    _busy = true;
    try {
      if (!await _auth.isDeviceSupported()) {
        if (mounted) setState(() => _locked = false);
        return;
      }
      final ok = await _auth.authenticate(
        localizedReason: 'Unlock Team Shadow',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (mounted) {
        setState(() {
          _locked = !ok;
          _failed = !ok;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _locked && appLockEnabled.value;
    return Stack(children: [
      widget.child,
      if (locked)
        Positioned.fill(
          child: Material(
            color: AppColors.bgOf(context),
            child: SafeArea(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset('assets/hub_icons/app_logo.png', width: 96, height: 96),
                  const SizedBox(height: 22),
                  Text('Team Shadow', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textOf(context))),
                  const SizedBox(height: 6),
                  Caption(_failed ? 'Not unlocked. Try again.' : 'Locked'),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _unlock,
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: const Text('Unlock'),
                  ),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }
}
