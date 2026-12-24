import 'package:flutter/material.dart';
import 'icons.dart';

/// ثيمات ورتل الأربعة — من نفس طقم واحد.
enum WTheme { system, light, dark, green, night, gold, ink }

extension WThemeLabel on WTheme {
  /// الثيمات اللي بتتباع في المتجر (مش ظاهرة في الإعدادات).
  bool get premium => switch (this) {
        WTheme.night || WTheme.gold || WTheme.ink => true,
        _ => false,
      };

  String get desc => switch (this) {
        WTheme.night => 'كحلي ليلي هادي',
        WTheme.gold => 'ذهبي دافئ',
        WTheme.ink => 'أسود حِبْر بلمسة نحاسي',
        _ => '',
      };

  String get label => switch (this) {
        WTheme.system => 'النظام',
        WTheme.light => 'فاتح',
        WTheme.dark => 'غامق',
        WTheme.green => 'أخضر ديني',
        WTheme.night => 'ليلي',
        WTheme.gold => 'ذهبي',
        WTheme.ink => 'حِبْر',
      };
  WGlyph get icon => switch (this) {
        WTheme.system => WGlyph.device,
        WTheme.light => WGlyph.sun,
        WTheme.dark => WGlyph.moon,
        WTheme.green => WGlyph.leaf,
        WTheme.night => WGlyph.moon,
        WTheme.gold => WGlyph.star,
        WTheme.ink => WGlyph.book,
      };
}

class Tok {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color text;
  final Color muted;
  final Color hair;
  final Color line2;
  final Color dim;
  final Color green;
  final Color greenSoft;
  final Color gold;
  final Color goldSoft;
  final Color danger;
  final Color cover;

  const Tok({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.text,
    required this.muted,
    required this.hair,
    required this.line2,
    required this.dim,
    required this.green,
    required this.greenSoft,
    required this.gold,
    required this.goldSoft,
    required this.danger,
    required this.cover,
  });
  /// نسخة بتخلي لون الخلفية شفاف جزئياً، عشان صورة الثيم تبان من ورا الشاشات.
  Tok wash(double a) => Tok(
        isDark: isDark,
        bg: bg.withOpacity(a),
        surface: surface.withOpacity((a + 0.18).clamp(0.0, 0.92)),
        surface2: surface2.withOpacity((a + 0.24).clamp(0.0, 0.94)),
        text: text,
        muted: muted,
        hair: hair,
        line2: line2,
        dim: dim,
        green: green,
        greenSoft: greenSoft,
        gold: gold,
        goldSoft: goldSoft,
        danger: danger,
        cover: cover.withOpacity(a),
      );

  /// نسخة من غير أي لون خلفية: الصورة تبان ورا الشاشة كلها من غير مستطيل.
  Tok seeThrough() => Tok(
        isDark: isDark,
        bg: const Color(0x00000000),
        surface: surface,
        surface2: surface2,
        text: text,
        muted: muted,
        hair: hair,
        line2: line2,
        dim: dim,
        green: green,
        greenSoft: greenSoft,
        gold: gold,
        goldSoft: goldSoft,
        danger: danger,
        cover: cover,
      );
}

/// الثيم الأخضر الديني — الافتراضي في الموك أب.
const Tok tokGreen = Tok(
  isDark: true,
  bg: Color(0xFF070A09),
  surface: Color(0xFF0E1411),
  surface2: Color(0xFF141C18),
  text: Color(0xFFF3F6F4),
  muted: Color(0xFF8E9F96),
  hair: Color(0x13FFFFFF),
  line2: Color(0x1FFFFFFF),
  dim: Color(0xFF65766D),
  green: Color(0xFF17C08A),
  greenSoft: Color(0x2117C08A),
  gold: Color(0xFFDFBC7A),
  goldSoft: Color(0x1FDFBC7A),
  danger: Color(0xFFE06C6C),
  cover: Color(0xFF0C1712),
);

const Tok tokDark = Tok(
  isDark: true,
  bg: Color(0xFF0B0C0D),
  surface: Color(0xFF15171A),
  surface2: Color(0xFF1D2024),
  text: Color(0xFFF1F2F3),
  muted: Color(0xFF9AA1A7),
  hair: Color(0x14FFFFFF),
  line2: Color(0x24FFFFFF),
  dim: Color(0xFF6C747A),
  green: Color(0xFFD9DEE2),
  greenSoft: Color(0x1FD9DEE2),
  gold: Color(0xFFE6C384),
  goldSoft: Color(0x1FE6C384),
  danger: Color(0xFFE4695C),
  cover: Color(0xFF15171A),
);

const Tok tokLight = Tok(
  isDark: false,
  bg: Color(0xFFFFFFFF),
  surface: Color(0xFFF6F7F6),
  surface2: Color(0xFFEFF2F0),
  text: Color(0xFF0B1210),
  muted: Color(0xFF6E7C76),
  hair: Color(0xFFE6EAE8),
  line2: Color(0xFFDDE3E0),
  dim: Color(0xFF8D9A94),
  green: Color(0xFF12A576),
  greenSoft: Color(0xFFE3F5EE),
  gold: Color(0xFFB18B3F),
  goldSoft: Color(0xFFF6EEDC),
  danger: Color(0xFFC4453A),
  cover: Color(0xFFEDE7DA),
);

/// ثيمات المتجر — بتتباع، ومش ظاهرة في الإعدادات.
const Tok tokNight = Tok(
  isDark: true,
  bg: Color(0xFF070B14),
  surface: Color(0xFF0E1524),
  surface2: Color(0xFF162034),
  text: Color(0xFFF0F4FB),
  muted: Color(0xFF8C9BB4),
  hair: Color(0x14FFFFFF),
  line2: Color(0x24FFFFFF),
  dim: Color(0xFF61708A),
  green: Color(0xFF5C8DFF),
  greenSoft: Color(0x215C8DFF),
  gold: Color(0xFFC8A96B),
  goldSoft: Color(0x1FC8A96B),
  danger: Color(0xFFE06C6C),
  cover: Color(0xFF0A101C),
);

const Tok tokGoldTheme = Tok(
  isDark: true,
  bg: Color(0xFF100C07),
  surface: Color(0xFF191307),
  surface2: Color(0xFF221A0C),
  text: Color(0xFFF8F1E1),
  muted: Color(0xFFA5977C),
  hair: Color(0x1FFFFFFF),
  line2: Color(0x2EFFFFFF),
  dim: Color(0xFF75664A),
  green: Color(0xFFD9A94C),
  greenSoft: Color(0x26D9A94C),
  gold: Color(0xFFEBCB86),
  goldSoft: Color(0x1FEBCB86),
  danger: Color(0xFFE07A6C),
  cover: Color(0xFF150F07),
);

const Tok tokInk = Tok(
  isDark: true,
  bg: Color(0xFF0A0A0B),
  surface: Color(0xFF141416),
  surface2: Color(0xFF1C1C1F),
  text: Color(0xFFF2F2F3),
  muted: Color(0xFF9A9AA1),
  hair: Color(0x14FFFFFF),
  line2: Color(0x24FFFFFF),
  dim: Color(0xFF6A6A72),
  green: Color(0xFFC97A5A),
  greenSoft: Color(0x21C97A5A),
  gold: Color(0xFFD8C08C),
  goldSoft: Color(0x1FD8C08C),
  danger: Color(0xFFE06C6C),
  cover: Color(0xFF101012),
);

Tok tokFor(WTheme t, {Brightness platform = Brightness.dark}) => switch (t) {
      WTheme.green => tokGreen,
      WTheme.dark => tokDark,
      WTheme.light => tokLight,
      WTheme.system => platform == Brightness.dark ? tokGreen : tokLight,
      WTheme.night => tokNight,
      WTheme.gold => tokGoldTheme,
      WTheme.ink => tokInk,
    };

TextStyle wt(
  double size, {
  Color? color,
  FontWeight w = FontWeight.w400,
  double h = 1.45,
  double? spacing,
}) =>
    TextStyle(
      fontFamily: 'Plex',
      fontSize: size,
      color: color,
      fontWeight: w,
      height: h,
      letterSpacing: spacing,
      decoration: TextDecoration.none,
    );

/// خط العناوين الزخرفية (أميري) — للشعار وعناوين الأقسام فقط.
TextStyle wd(double size, {Color? color, FontWeight w = FontWeight.w700}) =>
    TextStyle(fontFamily: 'Amiri', fontSize: size, color: color, fontWeight: w, height: 1.4, decoration: TextDecoration.none);

/// زجاج هادي: لمعة ناعمة من فوق، حدود فاتحة رقيقة، وظل خفيف —
/// من غير جلو مضيء ولا نيون.
BoxDecoration glass(Tok t, {double radius = 18, Color? tint}) {
  final base = tint ?? t.surface;
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(Colors.white.withValues(alpha: t.isDark ? 0.06 : 0.5), base),
        base,
        Color.alphaBlend(Colors.black.withValues(alpha: t.isDark ? 0.12 : 0.02), base),
      ],
      stops: const [0, 0.42, 1],
    ),
    border: Border.all(color: Colors.white.withValues(alpha: t.isDark ? 0.075 : 0.6), width: 0.9),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: t.isDark ? 0.26 : 0.06),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
