import 'package:flutter/material.dart';
import '../design/icons.dart';

/// هوية ورتّل — نسخة بسيطة وعصرية: أخضر غامق + لمسات ذهب خفيفة.
class C {
  static const bg = Color(0xFF07110E);
  static const bgTop = Color(0xFF0A1713);
  static const surface = Color(0xFF101C18);
  static const surface2 = Color(0xFF16241F);
  static const hair = Color(0x1AFFFFFF);
  static const gold = Color(0xFFC9A24A);
  static const goldSoft = Color(0xFFE6D2A0);
  static const text = Color(0xFFF2F4F2);
  static const muted = Color(0xFF8C9A94);
  static const danger = Color(0xFFE06C6C);
  static const light = Color(0xFFF7F7F4);
  static const lightCard = Color(0xFFFFFFFF);
  static const ink = Color(0xFF101F1A);
  static const inkSoft = Color(0xFF5C6A64);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.gold,
      secondary: C.goldSoft,
      surface: C.surface,
      onPrimary: Color(0xFF0B1512),
      onSurface: C.text,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Tajawal', bodyColor: C.text, displayColor: C.text),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.surface2,
      contentTextStyle: TextStyle(fontFamily: 'Tajawal', color: C.text),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

TextStyle t(double size, {Color color = C.text, FontWeight w = FontWeight.w400, double? h, double? ls}) =>
    TextStyle(fontFamily: 'Tajawal', fontSize: size, color: color, fontWeight: w, height: h, letterSpacing: ls);

/// شعار التطبيق — نظيف، من غير زخرفة.
class Wordmark extends StatelessWidget {
  final double size;
  final Color color;
  const Wordmark({super.key, this.size = 22, this.color = C.gold});

  @override
  Widget build(BuildContext context) {
    return Text(
      'ورتّل',
      style: t(size, color: color, w: FontWeight.w700, ls: 0.5),
    );
  }
}

/// سطح ناعم بحافة رقيقة.
class Surface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final Color border;
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.color = C.surface,
    this.border = C.hair,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

/// الزر الأساسي — أخضر هادي بلمسة ذهب، من غير تدرجات.
class PrimaryButton extends StatelessWidget {
  final String label;
  final WGlyph? icon;
  final VoidCallback? onTap;
  final double height;
  final bool expand;
  final bool loading;
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 52,
    this.expand = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: const Color(0xFF16342B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.gold.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.goldSoft))
            else if (icon != null)
              WIcon(icon, size: 18, color: C.goldSoft),
            if (loading || icon != null) const SizedBox(width: 8),
            Text(label, style: t(14.5, color: C.text, w: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final WGlyph? icon;
  final VoidCallback? onTap;
  final double height;
  const GhostButton({super.key, required this.label, this.icon, this.onTap, this.height = 48});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.hair),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              WIcon(icon, size: 17, color: C.muted),
              const SizedBox(width: 7),
            ],
            Text(label, style: t(13.5, color: C.muted, w: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

/// عنوان قسم صغير.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: t(12, color: C.muted, w: FontWeight.w600, ls: 0.3));
  }
}
