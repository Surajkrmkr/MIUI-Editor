import 'dart:io';

import 'package:path/path.dart' as p;

abstract final class MtzSettings {
  static const prefsRoot = 'mtz_util_root';
  static const prefsLastName = 'mtz_util_last_name';

  /// Top-level folders kept as plain folders inside the .mtz; all others are
  /// zipped into an extensionless nested archive.
  static const flatDirs = {'wallpaper', 'preview'};

  static String defaultRoot() {
    if (Platform.isMacOS) {
      return '/Users/surajkrmkr/Storage/Xiaomi Contract/MTZ/';
    }
    final home =
        Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    return p.join(home ?? '.', 'Xiaomi Contract', 'MTZ');
  }
}
