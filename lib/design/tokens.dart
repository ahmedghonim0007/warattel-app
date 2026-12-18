import 'package:flutter/material.dart';
import 'icons.dart';

/// ثيمات ورتل الأربعة — من نفس طقم واحد.
enum WTheme { system, light, dark, green }

extension WThemeLabel on WTheme {
  String get label => switch (this) {
        WTheme.system => 'النظام',
        WTheme.light => 'فاتح',
        WTheme.dark => 'غامق',
        WTheme.green => 'أخضر ديني',
      };
  WGlyph get icon => switch (this) {
        WTheme.system => WGlyph.device,
        WTheme.light => WGlyph.sun,
        WTheme.dark => WGlyph.moon,
        WTheme.green => WGlyph.leaf,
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

Tok tokFor(WTheme t, {Brightness platform = Brightness.dark}) => switch (t) {
      WTheme.green => tokGreen,
      WTheme.dark => tokDark,
      WTheme.light => tokLight,
      WTheme.system => platform == Brightness.dark ? tokGreen : tokLight,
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
