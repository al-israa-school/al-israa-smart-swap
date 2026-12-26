# دليل التوزيع المدرسي المجاني وخطة النشر على المتاجر

> **تطبيق منظومة التبديل الذكي والاحتياط — قسم الكيمياء والفيزياء، ثانوية الإسراء للبنات**

---

## 1) التوزيع المجاني الفوري داخل المدرسة (بدون رسوم Apple أو Google)

### 🍎 لهواتف iPhone (الطريقة الأسهل — خلال 15 ثانية)
1. افتحي رابط التطبيق المباشر من متصفح **Safari**:
   `https://mohamedeltokhy437.github.io/al-israa-smart-swap/`
2. اضغطي زر **المشاركة (Share)** في أسفل Safari.
3. اختاري **إضافة إلى الشاشة الرئيسية (Add to Home Screen)** ← **إضافة**.
4. سيظهر التطبيق على شاشة الآيفون **بشعار ثانوية الإسراء** ويفتح ملء الشاشة (Full-Screen) بالوضع النهاري والداكن وطباعة AirPrint PDF.

*(خيار بديل لتثبيت ملف `.ipa` الأصلي على الآيفون من Windows مجاناً: حمّلي `al_israa_smart_swap_ios_unsigned.ipa` من [Releases](https://github.com/MohamedEltokhy437/al-israa-smart-swap/releases) وثبّتيه عبر **Sideloadly** أو **AltStore** بكابل USB وحساب Apple ID عادي).*

### 🤖 لهواتف Android (تثبيت مباشر)
1. افتحي صفحة الإصدارات:
   `https://github.com/MohamedEltokhy437/al-israa-smart-swap/releases`
2. حمّلي ملف **`al_israa_smart_swap_android.apk`**.
3. افتحي الملف ← اسمح بالتثبيت من مصادر غير معروفة ← **تثبيت**.

---

## 2) بوابة الخصوصية ورمز الدخول (PIN مشفّر) والوضع التجريبي

- **لا يوجد أي رمز دخول مكشوف في الكود أو GitHub** — يتم التحقق باستخدام التشفير أحادي الاتجاه (**SHA-256**).
- **خياران لإعداد رمز الدخول السري:**
  1. **رمز موحّد سري للقسم (موصى به):** من إعدادات المستودع في GitHub افتح `Settings ← Secrets and variables ← Actions ← New repository secret` وأضف Secret باسم **`SCHOOL_PIN`** وقيمته **4 أرقام سرية** من اختيارك، ثم أعد تشغيل البناء من تبويب **Actions** — يتم تشفيره تلقائياً بـ SHA-256 وقت البناء دون ظهوره لأي شخص.
  2. **إعداد خاص على كل جهاز (بدون Secret):** عند أول فتح للتطبيق على الهاتف، تختار المعلمة رمزها السري (4 أرقام) مباشرة عبر لوحة الأرقام المدمجة ويُحفظ مشفّراً محلياً فقط.
- **تغيير الرمز:** بعد الدخول، اضغطي أيقونة **القفل 🔒** في الشريط العلوي ← **تغيير رمز الدخول (PIN)**.
- **الوضع التجريبي (Demo Mode):** متاح بضغطة واحدة من شاشة الدخول لتجربة كل المزايا بأسماء وأرقام افتراضية تماماً (`50000001..50000010`) دون كشف أي أسماء أو أرقام حقيقية.

---

## 3) الترقية المستقبلية لـ Google Play و Apple App Store (المشروع جاهز 100%)

تم تجهيز المشروع مسبقاً بجميع متطلبات المتاجر الرسمية عند توفر حسابات المطوّرين:

### أ) Google Play Console ($25 مرة واحدة)
1. أنشئ مفتاح التوقيع الرسمي (مرة واحدة فقط واحتفظ به في مكان آمن):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. أنشئ ملف `android/key.properties` (مضاف تلقائياً في `.gitignore` فلا يُرفع أبداً لـ GitHub):
   ```properties
   storePassword=كلمة_مرور_المتجر
   keyPassword=كلمة_مرور_المفتاح
   keyAlias=upload
   storeFile=C:/path/to/upload-keystore.jks
   ```
3. ابنِ حزمة المتجر الرسمية:
   ```bash
   flutter build appbundle --release
   ```
4. ارفع ملف `build/app/outputs/bundle/release/app-release.aab` على Google Play Console مع رابط سياسة الخصوصية:
   `https://mohamedeltokhy437.github.io/al-israa-smart-swap/privacy-policy.html`

### ب) Apple App Store Connect ($99/سنة)
1. أنشئ التطبيق في App Store Connect بالمعرّف `kw.edu.alisraa.alIsraaSmartSwap`.
2. اربط مستودع GitHub بمنصة **Codemagic** (تستخدم ملف `codemagic.yaml` الموجود في المشروع) لتوقيع ورفع النسخة تلقائياً إلى **TestFlight** و **App Store** بدون الحاجة لجهاز Mac.
3. في ملاحظات مراجعة Apple (**App Review Notes**)، اذكر أن التطبيق يوفّر **الوضع التجريبي (Demo Mode)** بضغطة واحدة لمعاينة كافة المزايا بدون بيانات شخصية، وأضف روابط:
   - **Privacy Policy URL:** `https://mohamedeltokhy437.github.io/al-israa-smart-swap/privacy-policy.html`
   - **Support URL:** `https://mohamedeltokhy437.github.io/al-israa-smart-swap/support.html`
4. **موصى به للمدارس:** اطلب توزيع التطبيق كـ **Unlisted App** عبر Apple Business/School Manager ليصل فقط لرابط المدرسة دون ظهوره في البحث العام.
