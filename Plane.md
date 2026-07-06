## خطة تحويل تطبيق iOS (Swift) «منهو / TrueCallerClone» إلى تطبيق Flutter — خطة تنفيذية من 7 خطوات

مخرَج هذا الملف: خطة عمل تنفيذية ومُنظَّمة باللغة العربية تم إعدادها بناءً على تحليل مصدر مشروع iOS الموجود في `TrueCaller-Swift/TrueCallerClone`.

ملاحظات سريعة
- نوع العمل: تحويل (Port) تطبيق كاشف أرقام مكتوب بـ Swift/SwiftUI إلى Flutter مع المحافظة على الهوية والميزات الأصلية (شاشات، Call Directory extension، مزامنة جهات الاتصال، إشعارات، ومزود بيانات). 
- مبدأ التقسيم: 60% هيكل وواجهات وملفات Placeholder قابلة للربط، و40% ربط الخدمات والاختبارات الجاهزة للنشر.

---

1) تحليل مشروع Swift — ملخص مستخرج
- اسم التطبيق وBundle ID: "منهو" — `com.youssefelbedwehy.manho` (انظر `GoogleService-Info.plist`).
- الهوية البصرية:
  - اللون الأساسي الظاهر: استخدام System `green` كـ `accentColor`/`tint` (مذكور في `App/ContentView.swift`).
  - لون الشاشة الافتتاحية: `systemGray6` كخلفية لشاشة الـ Launch (`Modules/SplashScreen/Launch Screen.storyboard`).
  - ملاحظة: لا يوجد HEX صريح للأخضر في الشيفرة → **TODO: استخراج اللون الدقيق من ملفات التصميم أو من المصمم**.
- الخطوط: لا توجد خطوط مضمّنة مخصصة؛ يستخدم المشروع أنماط SwiftUI القياسية (`.headline`, `.body`).
- الأصول (Assets): `Resources/Assets.xcassets` يحتوي على `homeBranding`, `spamBanner`, `emptyState`, و`AppIcon`. شاشة الإقلاع تعرض `homeBranding`.
- ملفات التكوين وخدمات الطرف الثالث:
  - `GoogleService-Info.plist` يتضمن `API_KEY`, `CLIENT_ID`, `GOOGLE_APP_ID`, `PROJECT_ID`, `STORAGE_BUCKET`.
  - المراجع تُشير إلى استخدام Firebase (Analytics/Auth/Firestore/ Messaging) ووجود `Supabase` في `Core/SupabaseDownloadManager.swift`.
- ميزات نظامية وخصوصية:
  - CallKit + Call Directory extension موجودان (`TrueCallerCloneBlocker/`) لإضافة تعريفات وحظر محلي. يتطلب هذا تعامل native عند النقل.
  - يتم طلب صلاحيات جهات الاتصال وشرح رفع جهات الاتصال (نص واضح في `Info.plist`) — مطلوب consent flow واضح في Flutter.

نقاط تحتاج مراجعة (TODOs):
- تدوير أو إزالة أي مفاتيح حساسة الموجودة في `GoogleService-Info.plist` قبل النقل إلى repo عمومي.
- تزويد القيم الدقيقة للون الرئيسي (HEX) والخط العربي المرغوب (Tajawal/Cairo) إن كان موجودًا.
- توفير مفاتيح Supabase (`SUPABASE_URL` و`SUPABASE_KEY`) إن كانت مطلوبة.

---

2) الخطوة 1 — إعداد هيكلية Flutter المقترحة (Core / Features / Shared)
- مقترح شجرة المجلدات داخل `lib/`:
  - `lib/core/` — config, env, di, exceptions, service-interfaces, router bootstrap.
  - `lib/features/` — لكل ميزة مجلد مستقل: `auth/`, `splash/`, `home/`, `search/`, `contacts/`, `profile/`, `spam/`, `call_directory/`.
    - داخل كل ميزة: `data/`, `domain/`, `presentation/` (صفحات، widgets، viewmodels/providers).
  - `lib/shared/` — widgets عامة، `theme/`, `utils/`, `assets/`, `localization/`.
  - `lib/main.dart` و`lib/app.dart` لبدء التطبيق وربط DI + Router.
- ملاحظات تقنية:
  - احتفظ بامتداد CallDirectory داخل `ios/` كـ native extension. تواصل مع الـ App عبر App Group أو API لنقل البيانات.
  - استخدم `flutter_dotenv` أو CI secrets لإدارة المفاتيح ولا تحفظها في repo.

---

3) الخطوة 2 — تحويل الهوية البصرية (Theme & Styles)
- خطوات تنفيذية:
  1. تجميع الأصول (`homeBranding`, `spamBanner`, ...) ونقلها إلى `assets/images/` في Flutter.
  2. إنشاء `lib/shared/theme/app_theme.dart` يتضمن:
     - `AppColors` (primary, accent, background, surface, error) — مبدئياً `primary = Colors.green` مع تعليق `// TODO: استبدال بالقيمة HEX الحقيقية`.
     - `AppTextStyles` مع أنماط `headline`, `subtitle`, `body`, `caption`؛ دعم خطوط عربية عبر إضافة ملفات خط في `assets/fonts/` وتحديث `pubspec.yaml` عند تزويد الخط.
  3. دعم Light/Dark عن طريق `ThemeData.light()` و`ThemeData.dark()` وربطها بـ ThemeManager (محاكاة `themeManager` الموجود في Swift).
  4. تأكيد RTL: ضبط `MaterialApp` على دعم العربية و`Directionality` عبر `locale` و`localizationsDelegates`.

---

4) الخطوة 3 — بناء طبقة الخدمات كـ Placeholders (Caller ID, Auth, Firebase, Supabase, API)
- تصميم واجهات الخدمات (abstractions) فقط، أمثلة:
  - `IAuthService` — login, logout, currentUser stream.
  - `ICallerIdService` — lookup(number), syncLocalDB(), updateBlockList().
  - `IRemoteApi` — generic GET/POST wrapper.
  - `IFirebaseService` و`ISupabaseService` — init(), signIn(), storage helpers (placeholders).
- تنفيذات Mock أو Dummy ستستخدم Futures/Streams محاكاة للربط المستقبلي.
- config/env: `lib/core/config/env.dart` يحتوي على مفاتيح كمتحولات بيئية:
  - `ENV_FIREBASE_API_KEY // TODO`، `ENV_SUPABASE_URL // TODO`.
- ملاحظة خاصة بالـ Call Directory:
  - البنية الأساسية: Flutter يدير واجهات البحث/عرض النتائج، أما إضافة الأرقام للحظر/التعريف تظل في native extension؛ وفر واجهة مزامنة عبر App Group أو REST endpoint.

---

5) الخطوة 4 — حصر شاشات MVP وإنشاء UI باستخدام Dummy Data
- قائمة الشاشات الأساسية (MVP):
  1. Splash (عرض `homeBranding` على خلفية systemGray6).
  2. Auth (Google Sign-In button + placeholders للـ phone/email).
  3. Home / Search (SearchBar + نتائج Card تحتوي اسم، رقم، وتاغ Spam).
  4. Contacts (عرض جهات الاتصال المحلية، مع زر مشاركة/رفع).
  5. Contact Detail / UnknownContact (تفاصيل المتصل، زر حظر/إبلاغ).
  6. Spam / Reports (قوائم التقارير وفلترة).
  7. Profile / Settings (أذونات، تفعيل Call Directory، إدارة الحساب).
- تعليمات التنفيذ UI-only:
  - ابدأ بصفحات Stateless/Stateful تستخدم data mocks (JSON محلي أو Providers تُعيد dummy lists).
  - أنشئ مكونات عامة: `ContactCard`, `SearchBar`, `EmptyStateWidget`, `SpamBadge`.
  - اتّبع Theme المركزي لضمان تطابق بصري.

---

6) الخطوة 5 — إعداد نظام التنقل (Routing)
- توصية: استخدام `go_router` للوضوح ودعم nested routes.
- مسارات مقترحة:
  - `/splash`, `/auth`, `/home`, `/search`, `/contacts`, `/contact/:id`, `/profile`, `/settings`.
  - استعمال ShellRoute أو nested router لتمكين `BottomNavigationBar` (Home/Keypad/Spam/Profile).
- ملاحظات: modal routes للـ consent screen وfull-screen لتدفقات تثبيت الأذونات.

---

7) الخطوة 6 — خطة ربط المنطق (Logic), State Management, DI
- توصية تقنية:
  - State Management: `Riverpod` (مقترح) أو `Provider` إن رغبت بالبساطة.
  - DI: `get_it` أو Riverpod providers لحقن `IAuthService`, `ICallerIdService`, `IRepository`.
- خطوات ربط عملية (الـ 40% المتبقية):
  1. تهيئة Firebase وSupabase في `main()` عبر مفاتيح بيئية.
  2. تنفيذ Auth flows (Google Sign-In) باستخدام الحزم المناسبة وربطها بخدمة Auth.
  3. تنفيذ Caller ID lookup وrepository يتصل بـ Supabase/Firestore أو REST API.
  4. تنفيذ مزامنة Call Directory: تهيئة تبادل بيانات مع native extension (App Group أو API).
  5. إعداد Firebase Messaging وbackground fetch على iOS (capabilities + entitlements).
  6. إدارة الأسرار عبر CI/Secrets و`flutter_dotenv` محلياً.

---

8) الخطوة 7 — اختبار، مطابقة 100%، والجاهزية للنشر
- اختبار وتقنية ضمان الجودة:
  - Unit tests: تغطية الـ repositories وusecases.
  - Widget tests: لكل شاشة MVP وcomponents.
  - Golden tests: لمطابقة الواجهات مع صور مرجعية للشاشات في النسخة الأصلية.
  - Integration tests: تدفقات تسجيل الدخول، بحث الأرقام، فتح تفاصيل المتصل.
- مطابقة native features:
  - اختبار Call Directory extension على جهاز iOS حقيقي: تأكد من قدرة الـ extension على تحميل القوائم وتحديثها وفق حدود Apple.
  - اختبار الأذونات وConsent flow فعلياً.
- خطوات نشر iOS:
  - إعداد entitlements: Call Directory, Push Notifications, Background Modes.
  - تدوير/إخفاء المفاتيح قبل رفع repo، استخدام CI secrets.
  - تقديم Privacy Policy وشرح رفع جهات الاتصال في واجهة التسجيل.

---

ملاحق قصيرة (TODOs واحتياطات أمنية)
- دور مفاتيح Firebase: المفتاح الظاهر في `GoogleService-Info.plist` يجب تدويره وعدم الاحتفاظ به في repo.
- TODO: الحصول على اللون الأخضر الدقيق (HEX) وخيارات الخط العربي من المصمم.
- TODO: تحديد آلية مزامنة Call Directory (App Group vs Server) وتوثيقها في `ios/README_CALL_DIRECTORY.md` عند تنفيذ Native.

نهاية الخطة — الخطوة التالية العملية
- بعد الموافقة على الخطة، أعد تشكيل الـ TODOs التالية: إنشاء مشروع Flutter skeleton (مجلدات فقط)، نقل الأصول، وكتابة ملفات الـ placeholders (interfaces + mocks). هذه الأعمال ستكون مهام تنفيذية واضحة وقابلة للقياس.
