# منظومة التبديل الذكي والاحتياط — ثانوية الإسراء للبنات (Android & iPhone)

> **قسم الكيمياء والفيزياء — ثانوية الإسراء للبنات — منطقة العاصمة التعليمية — دولة الكويت**  
> **شعارنا:** *تعليم رائد… جيل واعد*

تطبيق موبايل أصلي (Native Cross-Platform) مبني بـ **Flutter (Dart)** وفق معمارية **Feature-First Clean Architecture**، مصمّم للتسليم النهائي والعمل بسلاسة على **iPhone (iOS)** و **Android** و **الويب (iPhone Safari Home Screen PWA)**، بالكامل **بدون إنترنت (Offline-First)**.

---

## أبرز المزايا

- **محرّك تبديل واحتياط ذكي بـ 4 أولويات:**
  1. تبديل حصص لنفس الفصل (`تبديل مثالي`)
  2. تبديل حصص لنفس المرحلة (`تبديل مرحلة`)
  3. احتياط داخلي مع اقتراح تلقائي لحصص التعويض (`احتياط داخلي`)
  4. احتياط عام من باقي أقسام المدرسة الـ 14 (97 معلمة) مع متابعة حصص الرد والتعويض (`احتياط عام`)
- **قواعد مدرسية مضمونة بالكامل:** استبعاد تلقائي للحصة السابعة، استبعاد المعلمات المرتبطات باجتماع القسم (`اجتماع`)، وفرز عادل حسب العبء اليومي والأسبوعي.
- **بوابة خصوصية القسم (PIN مشفّر بـ SHA-256) والوضع التجريبي (Demo Mode):** لوحة أرقام مدمجة متوافقة 100% مع iPhone Safari PWA بدون تخزين أي رمز صريح في الكود، مع دعم إعداد رمز خاص على الجهاز أو حقنه سرياً عبر GitHub Actions Secret (`SCHOOL_PIN`)، ووضع تجريبي فوري ببيانات افتراضية للمعاينة ومراجعة المتاجر.
- **الوضع النهاري والداكن (Light & Dark Mode):** تبديل فوري من زرار الشمس/القمر في الهيدر مع حفظ تلقائي وتشغيل من الإطار الأول (Zero Flash)، بينما تبقى معاينة النموذج الرسمي A4 بخلفية ورقية بيضاء مطابقة للطباعة.
- **هوية المدرسة الرسمية:** أيقونة رسمية بشعار ثانوية الإسراء (Android Adaptive Icons + iOS AppIcon + iPhone Apple Touch Icon) وشاشة بداية (Splash) متكاملة.
- **النموذج الرسمي المزدوج للطباعة (Dual A4 PDF):** معاينة حية + توليد ملف **PDF** عربي بخط **Cairo** وشعار المدرسة (نسختان: رئيسة القسم + الإدارة المدرسية مع خط قص) للطباعة عبر **AirPrint (iOS)** و **Android Print** أو المشاركة الفورية.
- **دليل القسم والتواصل السريع:** اتصال هاتفي مباشر، إرسال إشعارات جاهزة عبر **WhatsApp**، وسجل محفوظ محلياً قابل للتصدير إلى **Excel (CSV UTF-8 BOM)**.

---

## تحميل وتثبيت التطبيق (Android & iPhone)

يتم بناء وإصدار جميع النسخ تلقائياً عبر **GitHub Actions** في صفحة **Releases** الخاصة بالمستودع:

### 1) هواتف Android
- حمّل ملف **`al_israa_smart_swap_android.apk`** من قسم **Releases** ← افتحه على الهاتف ← اسمح بالتثبيت من مصادر غير معروفة ← تثبيت.
- كما يتوفر ملف **`al_israa_smart_swap_android.aab`** جاهزاً للرفع مباشرة على **Google Play Store**.

### 2) هواتف iPhone (iOS)
- **التثبيت الفوري (بدون كمبيوتر — PWA):** افتح رابط **GitHub Pages** الخاص بالمشروع من متصفح **Safari** ← اضغط زر المشاركة (**Share**) ← اختر **إضافة إلى الشاشة الرئيسية (Add to Home Screen)** ليعمل بشعار المدرسة وملء الشاشة كالتطبيق الأصلي.
- **تثبيت ملف `.ipa` الأصلي (مجاناً بدون Mac):**
  1. حمّل **`al_israa_smart_swap_ios_unsigned.ipa`** من قسم **Releases**.
  2. ثبته على الآيفون من Windows عبر **Sideloadly** أو **AltStore** باستخدام كابل USB وحساب Apple ID عادي (ثم فعّل الثقة من `الإعدادات ← عام ← VPN وإدارة الجهاز`).
- **للرفع على TestFlight / App Store:** استخدم ملف `codemagic.yaml` المرفق أو افتح مجلد `ios/` على macOS عبر **Xcode**.
- **دليل التوزيع المدرسي والترقية للمتاجر:** راجع [DISTRIBUTION_GUIDE.md](DISTRIBUTION_GUIDE.md) وروابط [سياسة الخصوصية](https://mohamedeltokhy437.github.io/al-israa-smart-swap/privacy-policy.html) و[الدعم الفني](https://mohamedeltokhy437.github.io/al-israa-smart-swap/support.html).

---

## المعمارية النظيفة (Clean Architecture)

```text
al_israa_smart_swap/
├── .github/workflows/build_mobile_apps.yml   # CI/CD: Test + Android APK/AAB + iOS IPA + Web PWA
├── codemagic.yaml                            # Cloud macOS build pipeline for App Store / TestFlight
├── assets/
│   ├── data/school_schedules.json            # Official 14-department / 97-teacher timetable
│   ├── fonts/Cairo-*.ttf                     # Bundled Arabic typography (offline)
│   └── images/                               # School crest & high-res launcher icons
├── lib/
│   ├── main.dart                             # Parallel offline bootstrap & Riverpod DI
│   ├── app.dart                              # Arabic RTL Material 3 + Cupertino setup
│   ├── core/                                 # Constants, Light/Dark AppPalette, utils, shared widgets
│   ├── shell/presentation/home_shell.dart    # 6-tab IndexedStack preserving scroll state
│   └── features/
│       ├── dashboard/                        # KPIs, weekly load chart, priority ladder, today's grid
│       ├── substitution_engine/              # Pure O(1) indexed engine, repo, candidate & confirm UI
│       ├── schedules/                        # 14-department / 97-teacher searchable timetable
│       ├── directory/                        # Chem/Phys contacts with WhatsApp, Call & quick swap
│       ├── records/                          # Local persistence, compensation tracking, CSV & fairness chart
│       └── official_form/                    # Live Dual A4 preview + offline Arabic Cairo PDF generator
└── test/                                     # 10 unit & widget tests (engine, RTL, Dark Mode, PDF)
```

---

## تحسينات الأداء (Performance Engineering)

- **فهرسة مسبقة $O(1)$:** يتم فهرسة جداول الـ 97 معلمة مرة واحدة عند الإقلاع لحساب جميع البدائل وفترات التعويض في **أقل من 1 مللي ثانية**.
- **قوائم افتراضية (`SliverList.separated`):** تمرير سلس بمعدل **60/120fps** عبر كل جداول المدرسة وقوائم المرشحات.
- **إعادة بناء دقيقة (`Riverpod .select`):** فصل كامل بين حالة الفلاتر ومحرك الحسابات.
- **تطبيق خفيف ومضغوط:** تفعيل `tree-shake-icons` (تقليص أيقونات Material بنسبة **99.7%**) وتضمين كامل الخطوط والبيانات محلياً.

---

## التشغيل والتطوير محلياً

```bash
flutter pub get
flutter analyze
flutter test -r expanded

# تشغيل على Android / iOS / Chrome
flutter run

# بناء نسخ الإنتاج
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build ios --release --no-codesign   # على macOS فقط
```
