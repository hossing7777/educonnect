# EduConnect — اپلیکیشن آموزشی کامل

اتصال چنددانش‌آموزی میان معلم، دانش‌آموز، والد و مدرسه؛ شامل تکلیف، نمره، حضور و غیاب، اطلاعیه، چت خصوصی و گروهی والدین–معلم–مدرسه، تقویم، منابع و اعلان.

## اجرای سریع

```bash
flutter create . --org ir.educonnect --project-name educonnect
flutter pub get
flutter run
```

## فعال‌سازی Firebase

1. در Firebase Console یک پروژه بسازید.
2. دستور زیر را اجرا کنید:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

3. فایل تولیدشدهٔ `lib/firebase_options.dart` را جایگزین فایل فعلی کنید.
4. در کنسول Firebase، Authentication و Firestore و Cloud Messaging را فعال کنید.
5. برای اندروید، فایل `google-services.json` را در `android/app/` قرار دهید.
6. برای iOS، فایل `GoogleService-Info.plist` را به پروژهٔ Xcode اضافه کنید.

## حساب‌های نمایشی

- معلم: `teacher@edu.ir`
- دانش‌آموز: `student@edu.ir`
- والد: `parent@edu.ir`
- دانش‌آموز دوم: `student2@edu.ir`
- مدرسه: `school@edu.ir`
- رمز عبور: `123456`

## ساختار

- `lib/data/` مدل‌ها و وضعیت اپ
- `lib/services/` Firebase، Firestore و اعلان‌ها
- `lib/presentation/screens/` صفحات معلم، دانش‌آموز، والد و صفحات مشترک
- `lib/presentation/widgets/` اجزای رابط کاربری
