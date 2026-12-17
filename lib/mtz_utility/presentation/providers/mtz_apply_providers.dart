import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme_editor/core/constants/app_constants.dart';
import '../../../theme_editor/core/services/adb/adb_locator.dart';
import '../../../theme_editor/core/services/adb/adb_models.dart';
import '../../../theme_editor/core/services/adb/adb_service.dart';
import '../../../theme_editor/presentation/providers/service_providers.dart';

enum MtzStepStatus { pending, running, done, failed }

const mtzApplySteps = [
  AdbStep.locate,
  AdbStep.detect,
  AdbStep.push,
  AdbStep.launch,
];

const _unset = Object();

class MtzApplyState {
  const MtzApplyState({
    this.steps = const {},
    this.isRunning = false,
    this.isBusy = false,
    this.devices = const [],
    this.selectedSerial,
    this.error,
    this.errorStep,
    this.info,
    this.wirelessEpoch = 0,
  });

  final Map<AdbStep, MtzStepStatus> steps;
  final bool isRunning;
  final bool isBusy;
  final List<AdbDevice> devices;
  final String? selectedSerial;
  final String? error;
  final AdbStep? errorStep;
  final String? info;

  /// Bumped to make the wireless text fields re-read their prefilled values.
  final int wirelessEpoch;

  MtzStepStatus statusOf(AdbStep step) => steps[step] ?? MtzStepStatus.pending;

  MtzApplyState copyWith({
    Map<AdbStep, MtzStepStatus>? steps,
    bool? isRunning,
    bool? isBusy,
    List<AdbDevice>? devices,
    Object? selectedSerial = _unset,
    Object? error = _unset,
    Object? errorStep = _unset,
    Object? info = _unset,
    int? wirelessEpoch,
  }) => MtzApplyState(
    steps: steps ?? this.steps,
    isRunning: isRunning ?? this.isRunning,
    isBusy: isBusy ?? this.isBusy,
    devices: devices ?? this.devices,
    selectedSerial: selectedSerial == _unset
        ? this.selectedSerial
        : selectedSerial as String?,
    error: error == _unset ? this.error : error as String?,
    errorStep: errorStep == _unset ? this.errorStep : errorStep as AdbStep?,
    info: info == _unset ? this.info : info as String?,
    wirelessEpoch: wirelessEpoch ?? this.wirelessEpoch,
  );
}

class MtzDestinationNotifier extends Notifier<AdbThemeDestination> {
  static const _prefsKey = 'mtz_util_adb_destination';

  // Newer Themes apps can't read the file from Downloads (EACCES), so default
  // to the Themes app's own data folder.
  @override
  AdbThemeDestination build() {
    final stored = ref.read(sharedPrefsProvider).getString(_prefsKey);
    return AdbThemeDestination.values
            .where((d) => d.path == stored)
            .firstOrNull ??
        AdbThemeDestination.themeManager;
  }

  Future<void> select(AdbThemeDestination destination) async {
    await ref.read(sharedPrefsProvider).setString(_prefsKey, destination.path);
    state = destination;
  }
}

final mtzDestinationProvider =
    NotifierProvider<MtzDestinationNotifier, AdbThemeDestination>(
      MtzDestinationNotifier.new,
    );

final mtzAdbServiceProvider = Provider<AdbService>(
  (ref) => AdbService(
    AdbLocator(),
    destinationPath: ref.watch(mtzDestinationProvider).path,
  ),
);

class MtzApplyNotifier extends Notifier<MtzApplyState> {
  AdbService get _adb => ref.read(mtzAdbServiceProvider);

  // Text-field values; kept off the state so typing doesn't rebuild.
  String ip = '';
  String port = '${AdbService.defaultTcpPort}';
  String pairPort = '';
  String pairCode = '';

  @override
  MtzApplyState build() {
    _prefillWireless();
    return MtzApplyState(
      selectedSerial: ref
          .read(sharedPrefsProvider)
          .getString(AppConstants.prefsAdbLastSerial),
    );
  }

  void _prefillWireless() {
    final (lastIp, lastPort) = AdbService.parseTarget(_lastWireless ?? '');
    if (lastIp == null) return;
    ip = lastIp;
    port = '$lastPort';
  }

  int _portOf(String raw, int fallback) => int.tryParse(raw.trim()) ?? fallback;

  String get _userAdbPath =>
      ref.read(sharedPrefsProvider).getString(AppConstants.prefsAdbPath) ?? '';

  String? get _lastWireless {
    final v = ref
        .read(sharedPrefsProvider)
        .getString(AppConstants.prefsAdbLastWireless);
    return v == null || v.isEmpty ? null : v;
  }

  Map<String, String> get _activityCache {
    final raw = ref
        .read(sharedPrefsProvider)
        .getString(AppConstants.prefsAdbActivityCache);
    if (raw == null || raw.isEmpty) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v.toString()),
      );
    } on FormatException {
      return {};
    }
  }

  Future<void> refreshDevices() async {
    state = state.copyWith(isBusy: true, error: null, errorStep: null);
    final located = await _adb.locateAdb(userPath: _userAdbPath);
    if (!located.ok) {
      state = state.copyWith(
        isBusy: false,
        error: located.message,
        errorStep: located.step,
      );
      return;
    }
    final r = await _adb.listDevices();
    if (!r.ok) {
      state = state.copyWith(
        isBusy: false,
        error: r.message,
        errorStep: r.step,
      );
      return;
    }
    final devices = r.value!;
    final ready = devices.where((d) => d.isReady).toList();
    var selected = state.selectedSerial;
    if (!ready.any((d) => d.serial == selected)) {
      selected = ready.length == 1 ? ready.single.serial : null;
    }
    state = state.copyWith(
      isBusy: false,
      devices: devices,
      selectedSerial: selected,
      error: ready.isEmpty ? AdbService.describeDeviceProblem(devices) : null,
      errorStep: ready.isEmpty ? AdbStep.detect : null,
    );
  }

  Future<void> connectWireless() => _busy(() async {
    final target = ip.trim();
    if (target.isEmpty) return _fail('Enter the phone IP first.');
    final p = _portOf(port, AdbService.defaultTcpPort);
    final r = await _adb.connectWireless(target, p);
    if (!r.ok) return _failResult(r);
    await ref
        .read(sharedPrefsProvider)
        .setString(AppConstants.prefsAdbLastWireless, '$target:$p');
    state = state.copyWith(info: 'Connected to $target:$p');
    await refreshDevices();
  });

  Future<void> pair() => _busy(() async {
    final target = ip.trim();
    if (target.isEmpty) return _fail('Enter the phone IP first.');
    final r = await _adb.pair(target, _portOf(pairPort, 0), pairCode.trim());
    if (!r.ok) return _failResult(r);
    state = state.copyWith(
      info:
          'Paired. Now connect using the IP:port shown on the Wireless '
          'debugging screen (not the pairing port).',
    );
  });

  Future<void> switchToWireless() => _busy(() async {
    final serial = state.selectedSerial;
    if (serial == null) return;
    final r = await _adb.switchToWireless(serial);
    if (!r.ok) return _failResult(r);
    final target = r.value!;
    await ref
        .read(sharedPrefsProvider)
        .setString(AppConstants.prefsAdbLastWireless, target);
    _prefillWireless();
    await selectDevice(target);
    state = state.copyWith(
      info: 'Wireless ready at $target. You can unplug the cable.',
      wirelessEpoch: state.wirelessEpoch + 1,
    );
    await refreshDevices();
  });

  Future<void> _busy(Future<void> Function() action) async {
    state = state.copyWith(isBusy: true, error: null, info: null);
    try {
      await action();
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  void _fail(String message) =>
      state = state.copyWith(error: message, errorStep: null);

  void _failResult(AdbResult<Object?> r) =>
      state = state.copyWith(error: r.message, errorStep: r.step);

  Future<void> selectDevice(String? serial) async {
    state = state.copyWith(selectedSerial: serial);
    if (serial != null) {
      await ref
          .read(sharedPrefsProvider)
          .setString(AppConstants.prefsAdbLastSerial, serial);
    }
  }

  Future<void> apply(String mtzPath) async {
    state = state.copyWith(
      isRunning: true,
      steps: const {},
      error: null,
      errorStep: null,
      info: null,
    );

    AdbStep? current;
    final r = await _adb.applyToDevice(
      localMtzPath: mtzPath,
      userAdbPath: _userAdbPath,
      preferredSerial: state.selectedSerial,
      lastWirelessTarget: _lastWireless,
      cachedActivities: _activityCache,
      onStep: (step) {
        final steps = Map.of(state.steps);
        if (current != null) steps[current!] = MtzStepStatus.done;
        steps[step] = MtzStepStatus.running;
        current = step;
        state = state.copyWith(steps: steps);
      },
    );

    final steps = Map.of(state.steps);
    if (!r.ok) {
      if (current != null) steps[current!] = MtzStepStatus.failed;
      state = state.copyWith(
        steps: steps,
        isRunning: false,
        error: r.message,
        errorStep: r.step,
      );
      return;
    }

    for (final s in mtzApplySteps) {
      steps[s] = MtzStepStatus.done;
    }
    final outcome = r.value!;
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(
      AppConstants.prefsAdbActivityCache,
      jsonEncode(_activityCache..[outcome.serial] = outcome.activity),
    );
    await selectDevice(outcome.serial);
    state = state.copyWith(
      steps: steps,
      isRunning: false,
      info: outcome.isFallback
          ? 'Theme pushed to ${_adb.destinationPath}. Themes app opened on '
                '${outcome.serial}; apply it from there.'
          : 'Apply request sent to ${outcome.serial}.',
    );
  }
}

final mtzApplyProvider = NotifierProvider<MtzApplyNotifier, MtzApplyState>(
  MtzApplyNotifier.new,
);
