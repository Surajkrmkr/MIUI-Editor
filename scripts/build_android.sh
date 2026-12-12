#!/bin/zsh
# Builds the slim Android release of the Team Shadow hub.
#
# The desktop editor shares this project, and its packages (an AI engine, video
# players, window management…) and launcher artwork add ~40 MB the Android hub
# never uses. This script temporarily swaps in a pubspec that lists only what
# the hub imports, builds, then restores the real pubspec and lock file.
#
# Usage: scripts/build_android.sh        -> build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
set -e
cd "$(dirname "$0")/.."

cp pubspec.yaml /tmp/miui_pubspec.yaml.bak
cp pubspec.lock /tmp/miui_pubspec.lock.bak
restore() {
  cp /tmp/miui_pubspec.yaml.bak pubspec.yaml
  cp /tmp/miui_pubspec.lock.bak pubspec.lock
  flutter pub get >/dev/null 2>&1 || true
  echo "pubspec restored"
}
trap restore EXIT

python3 - <<'PY'
import re
need = ['cupertino_icons','archive','cached_network_image','cookie_jar','dio','dio_cookie_manager','fl_chart',
        'flutter_local_notifications','flutter_riverpod','flutter_secure_storage','flutter_svg','google_sign_in',
        'googleapis','googleapis_auth','home_widget','http','intl','local_auth','path','shared_preferences',
        'sqflite','url_launcher','webview_flutter','workmanager','firebase_core','firebase_messaging','file_picker']
src = open('pubspec.yaml').read()
version = re.search(r'^version:.*$', src, re.M).group(0)
deps = {}
block = src.split('\ndependencies:\n',1)[1].split('\ndev_dependencies:',1)[0]
for line in block.splitlines():
    m = re.match(r'^  ([a-z0-9_]+):\s*(\S.*)$', line)
    if m: deps[m.group(1)] = m.group(2)
lines = ''.join(f'  {n}: {deps[n]}\n' for n in need if n in deps)
open('pubspec.yaml','w').write(f"""name: miui_icon_generator
description: Team Shadow dashboards (Android)
publish_to: none
{version}

environment:
  sdk: ^3.8.0

dependencies:
  flutter:
    sdk: flutter
{lines}
flutter:
  uses-material-design: true
  assets:
    - assets/hub_fonts/
    - assets/hub_icons/
  fonts:
    - family: Manrope
      fonts:
        - asset: assets/hub_fonts/Manrope-Variable.ttf
    - family: DotMatrix
      fonts:
        - asset: assets/hub_fonts/Silkscreen-Regular.ttf
        - asset: assets/hub_fonts/Silkscreen-Bold.ttf
          weight: 700
    - family: DotGothic
      fonts:
        - asset: assets/hub_fonts/DotGothic16-Regular.ttf
""")
PY

flutter pub get
flutter build apk --release -t lib/main_android.dart --split-per-abi
ls -la build/app/outputs/flutter-apk/*release.apk
