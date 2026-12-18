# ورتّل — تطبيق المواهب الصوتية

تطبيق أندرويد (Flutter) لمنصة ورتّل: ريلز تلاوة وابتهال وأذان، بروفايل موهبة، رفع مقطع من الكاميرا أو المعرض، وفحص المحتوى قبل النشر.

- الواجهة عربية بالكامل من اليمين للشمال، هوية زمردية وذهبية.
- التطبيق يفتح فاضي بحالة نظيفة (مفيش أي محتوى وهمي).
- بيتكلم مع نفس الـAPI على Cloudflare Workers: `https://warattel.ahmedghonim0007.workers.dev`

## البناء

الـAPK بيتبني على GitHub Actions (workflow: `.github/workflows/build.yml`) — release، arm64.

```
flutter build apk --release --target-platform android-arm64
```
