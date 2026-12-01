# راه‌اندازی پروژه در GitHub و Termux

## ۱. آپلود در GitHub

پس از استخراج `educonnect_project.zip`:

```bash
cd educonnect
git init
git add .
git commit -m "EduConnect initial release"
git branch -M main
git remote add origin https://github.com/USERNAME/educonnect.git
git push -u origin main
```

سپس در GitHub وارد **Actions** شوید و روی **Build Android APK → Run workflow** بزنید. پس از اتمام، از **Artifacts** فایل `educonnect-apk` را دانلود کنید.

## ۲. ساخت مستقیم در Termux

در Termux این دستورها را اجرا کنید:

```bash
pkg update -y
pkg install -y git curl unzip
git clone https://github.com/USERNAME/educonnect.git
cd educonnect
chmod +x scripts/*.sh
./scripts/setup_termux.sh
```

پس از نصب اولیه، برای ساخت‌های بعدی:

```bash
./scripts/build_termux.sh
```

APK در این مسیر ساخته می‌شود:

```bash
build/app/outputs/flutter-apk/app-release.apk
```

## ۳. نصب روی گوشی

فایل APK را با File Manager باز کنید. اگر پیام «منابع ناشناس» آمد، اجازهٔ نصب را فعال کنید.

## ۴. Firebase اختیاری

برای اعلان‌های واقعی، Firebase را پیکربندی کنید:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

سپس `google-services.json` را در `android/app/` قرار دهید.
