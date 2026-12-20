import 'tokens.dart';

/// ثيم بيتعرض في المتجر.
/// التصميم نفسه بيتحط هنا زي ما هو (نفس الـTok بالظبط) — اللي بيتشاف في
/// المعاينة هو اللي بيتطبق على التطبيق، من غير أي تغيير.
class StoreTheme {
  final String id;
  final String name;
  final String desc;
  final Tok tok;
  const StoreTheme(this.id, this.name, this.desc, this.tok);
}

/// ثيمات المتجر. التصميمات اللي بتوصل من صاحب التطبيق بتتحط هنا نسخة طبق الأصل.
const List<StoreTheme> kStoreThemes = [
  StoreTheme('green', 'أخضر ديني', 'الأخضر الهادئ', tokGreen),
  StoreTheme('dark', 'غامق', 'أسود ليلي', tokDark),
  StoreTheme('light', 'فاتح', 'نهاري أبيض', tokLight),
];

StoreTheme? storeThemeById(String id) {
  for (final t in kStoreThemes) {
    if (t.id == id) return t;
  }
  return null;
}
