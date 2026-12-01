#!/data/data/com.termux/files/usr/bin/bash
set -e
export PATH="$HOME/flutter/bin:$PATH"
cd "$(dirname "$0")/.."
flutter pub get
flutter build apk --release
echo "APK:"
echo "build/app/outputs/flutter-apk/app-release.apk"
