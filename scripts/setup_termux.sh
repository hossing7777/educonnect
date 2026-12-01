#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "=== نصب پیش‌نیازهای Termux ==="
pkg update -y
pkg install -y git curl unzip openjdk-17 gradle

echo "=== نصب Flutter ==="
if [ ! -d "$HOME/flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable "$HOME/flutter" --depth 1
fi
export PATH="$HOME/flutter/bin:$PATH"

echo "=== فعال‌سازی Flutter در هر بار باز شدن Termux ==="
if ! grep -q 'flutter/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/flutter/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "=== بررسی نصب ==="
flutter --version
flutter doctor

echo "=== ساخت پروژه ==="
cd "$(dirname "$0")/.."
flutter create . --org ir.educonnect --project-name educonnect
flutter pub get

echo "=== ساخت APK ==="
flutter build apk --release

echo "APK آماده است:"
echo "build/app/outputs/flutter-apk/app-release.apk"
