import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../theme_editor/presentation/providers/service_providers.dart';
import '../../core/config/mtz_settings.dart';
import '../../core/services/mtz_extract_service.dart';
import '../../core/services/mtz_pack_service.dart';
import '../../core/services/staging_service.dart';
import '../../core/services/wallpaper_service.dart';

const _unset = Object();

class MtzUtilityState {
  const MtzUtilityState({
    required this.root,
    this.name = '',
    this.entries = const [],
    this.isPacking = false,
    this.message,
    this.isError = false,
    this.nameEpoch = 0,
    this.wallpaperEpoch = 0,
  });

  final String root;
  final String name;
  final List<StagedEntry> entries;
  final bool isPacking;
  final String? message;
  final bool isError;

  /// Bumped when [name] is set from code so the text field re-reads it.
  final int nameEpoch;

  /// Bumped when the wallpaper is replaced so previews reload.
  final int wallpaperEpoch;

  String get wallpaperPath => WallpaperService.homeWallpaper(stagingDir);
  String get folderName => StagingService.sanitizeName(name);
  String get stagingDir => p.join(root, folderName);
  String get mtzPath => p.join(root, '$folderName.mtz');
  bool get hasMtz => File(mtzPath).existsSync();

  MtzUtilityState copyWith({
    String? root,
    String? name,
    List<StagedEntry>? entries,
    bool? isPacking,
    Object? message = _unset,
    bool? isError,
    int? nameEpoch,
    int? wallpaperEpoch,
  }) => MtzUtilityState(
    root: root ?? this.root,
    name: name ?? this.name,
    entries: entries ?? this.entries,
    isPacking: isPacking ?? this.isPacking,
    message: message == _unset ? this.message : message as String?,
    isError: isError ?? this.isError,
    nameEpoch: nameEpoch ?? this.nameEpoch,
    wallpaperEpoch: wallpaperEpoch ?? this.wallpaperEpoch,
  );
}

class MtzUtilityNotifier extends Notifier<MtzUtilityState> {
  static const _staging = StagingService();
  static const _packer = MtzPackService();
  static const _extractor = MtzExtractService();
  static const _wallpaper = WallpaperService();

  @override
  MtzUtilityState build() {
    final prefs = ref.read(sharedPrefsProvider);
    final initial = MtzUtilityState(
      root: prefs.getString(MtzSettings.prefsRoot) ?? MtzSettings.defaultRoot(),
      name: prefs.getString(MtzSettings.prefsLastName) ?? '',
    );
    return initial.copyWith(entries: _staging.list(initial.stagingDir));
  }

  void setName(String name) {
    ref.read(sharedPrefsProvider).setString(MtzSettings.prefsLastName, name);
    final next = state.copyWith(name: name, message: null);
    state = next.copyWith(entries: _staging.list(next.stagingDir));
  }

  /// Existing theme folders, read fresh each time the menu opens.
  List<String> availableThemes() => _staging.listThemes(state.root);

  void selectTheme(String name) {
    ref.read(sharedPrefsProvider).setString(MtzSettings.prefsLastName, name);
    final next = state.copyWith(
      name: name,
      message: null,
      nameEpoch: state.nameEpoch + 1,
    );
    state = next.copyWith(entries: _staging.list(next.stagingDir));
  }

  void setRoot(String root) {
    final trimmed = root.trim();
    final value = trimmed.isEmpty ? MtzSettings.defaultRoot() : trimmed;
    ref.read(sharedPrefsProvider).setString(MtzSettings.prefsRoot, value);
    final next = state.copyWith(root: value, message: null);
    state = next.copyWith(entries: _staging.list(next.stagingDir));
  }

  void refresh() =>
      state = state.copyWith(entries: _staging.list(state.stagingDir));

  Future<void> addDropped(List<String> paths) async {
    if (paths.isEmpty) return;
    final mtzs = [
      for (final f in paths)
        if (p.extension(f).toLowerCase() == '.mtz' &&
            FileSystemEntity.isFileSync(f))
          f,
    ];
    final others = [
      for (final f in paths)
        if (!mtzs.contains(f)) f,
    ];
    try {
      if (others.isNotEmpty) {
        final r = await _staging.copyInto(state.stagingDir, others);
        _report(
          'Copied ${r.copied} item(s) to ${state.folderName}'
          '${r.skipped > 0 ? ' (${r.skipped} skipped)' : ''}.',
        );
      }
      for (final mtz in mtzs) {
        await _importMtz(mtz);
      }
    } on FileSystemException catch (e) {
      _report('Copy failed: ${e.message} ${e.path ?? ''}', isError: true);
    } on MtzPackException catch (e) {
      _report(e.message, isError: true);
    }
  }

  /// Extracts [mtzPath] into a folder named after it and keeps a copy beside
  /// it as `<name>.mtz` so Apply works straight away.
  Future<void> _importMtz(String mtzPath) async {
    final name = StagingService.sanitizeName(
      p.basenameWithoutExtension(mtzPath),
    );
    state = state.copyWith(isPacking: true, message: null);
    try {
      await _extractor.extract(mtzPath, p.join(state.root, name));
      final target = p.join(state.root, '$name.mtz');
      if (!p.equals(mtzPath, target)) await File(mtzPath).copy(target);
    } finally {
      state = state.copyWith(isPacking: false);
    }
    ref.read(sharedPrefsProvider).setString(MtzSettings.prefsLastName, name);
    state = state.copyWith(name: name, nameEpoch: state.nameEpoch + 1);
    _report('Extracted $name.mtz into ${state.stagingDir}');
  }

  /// Replaces both wallpapers in `wallpaper/` with the dropped image.
  Future<void> setWallpaper(String imagePath) async {
    try {
      await _wallpaper.replace(state.stagingDir, imagePath);
      // clear() keeps images still on screen, so evict the file explicitly.
      await FileImage(File(state.wallpaperPath)).evict();
      state = state.copyWith(wallpaperEpoch: state.wallpaperEpoch + 1);
      _report('Wallpaper replaced in ${state.folderName}/wallpaper.');
    } on MtzPackException catch (e) {
      _report(e.message, isError: true);
    } on FileSystemException catch (e) {
      _report('Wallpaper failed: ${e.message}', isError: true);
    }
  }

  Future<void> removeEntry(String name) async {
    await _staging.remove(state.stagingDir, name);
    refresh();
  }

  Future<void> clear() async {
    await _staging.clear(state.stagingDir);
    _report('Cleared ${state.folderName}.');
  }

  Future<void> reveal() async {
    await Directory(state.stagingDir).create(recursive: true);
    final opener = Platform.isMacOS
        ? 'open'
        : Platform.isWindows
        ? 'explorer'
        : 'xdg-open';
    await Process.run(opener, [state.stagingDir]);
  }

  Future<bool> pack() async {
    state = state.copyWith(isPacking: true, message: null);
    try {
      final out = await _packer.pack(
        stagingDir: state.stagingDir,
        outputPath: state.mtzPath,
      );
      state = state.copyWith(isPacking: false);
      _report('Packed $out', isError: false);
      return true;
    } on MtzPackException catch (e) {
      state = state.copyWith(isPacking: false);
      _report(e.message, isError: true);
      return false;
    }
  }

  void _report(String message, {bool isError = false}) {
    state = state.copyWith(
      entries: _staging.list(state.stagingDir),
      message: message,
      isError: isError,
    );
  }
}

final mtzUtilityProvider =
    NotifierProvider<MtzUtilityNotifier, MtzUtilityState>(
      MtzUtilityNotifier.new,
    );

class MtzDropHoverNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool hovering) => state = hovering;
}

final mtzDropHoverProvider = NotifierProvider<MtzDropHoverNotifier, bool>(
  MtzDropHoverNotifier.new,
);

final mtzWallpaperHoverProvider = NotifierProvider<MtzDropHoverNotifier, bool>(
  MtzDropHoverNotifier.new,
);
