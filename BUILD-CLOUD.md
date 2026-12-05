# بناء APK و EXE مجاناً عبر GitHub Actions

لماذا؟ جهاز Muse السحابي يمنع Gradle من استعمال الشبكة الداخلية، فالبناء
المحلي للـ APK يفشل. الحل: البناء يتم على سيرفر GitHub المجاني، والنتيجة
ملف APK جاهز للتحميل.

## الخطوات (3 خطوات فقط)
1. أنشئ حساب GitHub مجاني، وأنشئ مستودعاً (repo) جديداً.
2. ارفع هذا المشروع إليه:
   git init && git add . && git commit -m "first app"
   git remote add origin https://github.com/<اسمك>/<المستودع>.git
   git push -u origin main
3. افتح تبويب Actions في المستودع، انتظر انتهاء Build APK، ثم حمّل
   الملف من قسم Artifacts باسم app-release-apk.
   لنسخة ويندوز: شغّل Build Windows EXE يدوياً من Actions، وحمّل windows-app.

## ملاحظة
البناء مجاني لحسابات GitHub العامة (2000 دقيقة شهرياً للحسابات المجانية).
