import 'package:flutter/material.dart';

/// ثيمات ورتل الأربعة — من نفس طقم واحد.
enum WTheme { system, light, dark, green }

extension WThemeLabel on WTheme {
  String get label => switch (this) {
        WTheme.system => 'النظام',
        WTheme.light => 'فاتح',
        WTheme.dark => 'غامق',
        WTheme.green => 'أخضر ديني',
      };
  IconData get icon => switch (this) {
        WTheme.system => Icons.circle_outlined,
        WTheme.light => Icons.wb_sunny_outlined,
        WTheme.dark => Icons.dark_mode_outlined,
        WTheme.green => Icons.eco_outlined,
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
  bg: Color(0xFF071310),
  surface: Color(0xFF0D1F19),
  surface2: Color(0xFF12291F),
  text: Color(0xFFF3F1E8),
  muted: Color(0xFF9AAFA5),
  hair: Color(0xFF1C332A),
  green: Color(0xFF1E7A58),
  greenSoft: Color(0xFF143D2E),
  gold: Color(0xFFC9A24A),
  goldSoft: Color(0xFF3A2F17),
  danger: Color(0xFFE4695C),
  cover: Color(0xFF0A2A20),
);

const Tok tokDark = Tok(
  isDark: true,
  bg: Color(0xFF0B0C0C),
  surface: Color(0xFF151717),
  surface2: Color(0xFF1D2020),
  text: Color(0xFFF1F2F1),
  muted: Color(0xFF8D9492),
  hair: Color(0xFF232727),
  green: Color(0xFF1E7A58),
  greenSoft: Color(0xFF14302A),
  gold: Color(0xFFC9A24A),
  goldSoft: Color(0xFF2E2817),
  danger: Color(0xFFE4695C),
  cover: Color(0xFF151717),
);

const Tok tokLight = Tok(
  isDark: false,
  bg: Color(0xFFFFFFFF),
  surface: Color(0xFFF6F7F6),
  surface2: Color(0xFFEFF2F0),
  text: Color(0xFF14201B),
  muted: Color(0xFF7E8A84),
  hair: Color(0xFFE6EAE8),
  green: Color(0xFF17694E),
  greenSoft: Color(0xFFE3F0E9),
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
      fontFamily: 'Tajawal',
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
