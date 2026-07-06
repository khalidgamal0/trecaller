# TrueCaller (Manho) — مشروع فلاتر

هذا المشروع هو هيكل عمل Flutter مُؤسس بناءً على مشروع iOS الموجود في `TrueCaller-Swift`.

الغرض:
- استخراج الهوية البصرية والمفاتيح الأساسية من تطبيق iOS.
- إنشاء بنية Flutter احترافية (MVP UI + خدمات placeholders) قابلة للتوسع.

ما تم تنفيذه الآن:
- بنية مجلدية منسقة: `lib/core`, `lib/features`, `lib/services`, `lib/models`, `lib/routes`.
- ملفات ثيم: `lib/core/theme/colors.dart`, `lib/core/theme/theme.dart`, `lib/core/theme/text_styles.dart`.
- ملف إعدادات مع المفاتيح المستخرجة: `lib/core/config/app_config.dart` (TODO: نقل المفاتيح لأماكن آمنة).
- خدمات placeholders: `lib/services/firebase_service.dart`, `lib/services/api_service.dart`, `lib/services/auth_service.dart`, `lib/services/contacts_service.dart`.
- شاشات MVP UI: Splash, Login, Home, Contacts, Profile, Settings (بدون منطق متقدم).
- إعداد routing باستخدام `go_router` في `lib/routes/app_router.dart`.

تشغيل المشروع:
1. تأكد من تثبيت Flutter SDK.
2. من مجلد المشروع شغّل:
```bash
flutter pub get
flutter run
```

- إعداد أيقونة التطبيق:
	1. ملف أيقونة المصدر موجود في `assets/images/` (مثالًا `Screenshot_2025-10-27_at_12.15.40_AM-removebg-preview.png`).
	2. لتوليد أيقونات Android وiOS تلقائيًا، شغّل:
```bash
flutter pub run flutter_launcher_icons:main
```
	3. تحقق من `android/app/src/main/res/` وملفات الأيقونة في المشروع iOS.


ملاحظات تقنية:
- المفاتيح المستخرجة (Firebase API_KEY و client IDs) موجودة في `lib/core/config/app_config.dart`. يجب نقلها إلى مخزن أسرار (CI secrets) أو ملفات إعدادات آمنة قبل النشر.
- الأصول الأصلية موجودة في `TrueCaller-Swift/TrueCallerClone/Resources/Assets.xcassets`، انسخ الأيقونات والصور إلى `truecaller_android/assets/` وضعها في `pubspec.yaml` عند الحاجة.
- الاتصالات مع جهات الاتصال وCall Directory غير مفعلة — تحتاج إعداد permissions وPlatform-specific code.

ما سيتم تنفيذه لاحقًا (اقتراح):
- ربط Firebase (Analytics, Auth, Firestore) وتخزين المفاتيح امنياً.
- تنفيذ Google Sign-In و Auth flows.
- مزامنة صور الأصول وملفات الأيقونات.
- تنفيذ منطق Caller ID، مزامنة جهات الاتصال، واستخدام CallKit / Android CallScreen integration.
ملفات رئيسية:
- `lib/main.dart` — نقطة الدخول
- `lib/core/theme/*` — الثيم
- `lib/core/config/app_config.dart` — إعدادات مستخرجة
- `lib/routes/app_router.dart` — الراوتر
