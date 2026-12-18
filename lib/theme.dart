import 'package:flutter/material.dart';

class C {
  static const bg0 = Color(0xFF04100C);
  static const bg1 = Color(0xFF08241C);
  static const bg2 = Color(0xFF0B3025);
  static const emerald = Color(0xFF0E3B30);
  static const emerald2 = Color(0xFF12463A);
  static const gold = Color(0xFFC9A24A);
  static const goldLite = Color(0xFFF0DCA8);
  static const goldDeep = Color(0xFF9A7A2E);
  static const cream = Color(0xFFF6F1E4);
  static const muted = Color(0xFFA9B7B0);
  static const line = Color(0x33C9A24A);
  static const cream0 = Color(0xFFFAF6EC);
  static const cream1 = Color(0xFFF1E9D8);
  static const ink = Color(0xFF123024);
  static const inkSoft = Color(0xFF4C5F55);
}

const kGoldGrad = LinearGradient(
  colors: [Color(0xFFF3E2B4), Color(0xFFC9A24A), Color(0xFF9A7A2E)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kBgGrad = LinearGradient(
  colors: [Color(0xFF0B3226), Color(0xFF05150F), Color(0xFF030C09)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: C.bg0,
    colorScheme: const ColorScheme.dark(
      primary: C.gold,
      secondary: C.goldLite,
      surface: C.bg1,
      onPrimary: Color(0xFF1A1508),
      onSurface: C.cream,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Tajawal',
      bodyColor: C.cream,
      displayColor: C.cream,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF12352A),
      contentTextStyle: TextStyle(fontFamily: 'Tajawal', color: C.cream),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

TextStyle amiri(double size, {Color color = C.cream, FontWeight w = FontWeight.w700, double? h}) =>
    TextStyle(fontFamily: 'Amiri', fontSize: size, color: color, fontWeight: w, height: h ?? 1.3);

TextStyle taj(double size, {Color color = C.cream, FontWeight w = FontWeight.w400, double? h, double? ls}) =>
    TextStyle(fontFamily: 'Tajawal', fontSize: size, color: color, fontWeight: w, height: h, letterSpacing: ls);

class GoldText extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight weight;
  final String? family;
  const GoldText(this.text, {super.key, this.size = 22, this.weight = FontWeight.w700, this.family});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => kGoldGrad.createShader(r),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: family ?? 'Amiri',
          fontSize: size,
          fontWeight: weight,
          color: Colors.white,
          height: 1.35,
        ),
      ),
    );
  }
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  final bool expand;
  const GoldButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.height = 50,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: kGoldGrad,
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: [
          BoxShadow(color: C.gold.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: const Color(0xFF1A1508)),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: taj(15, color: const Color(0xFF1A1508), w: FontWeight.w700),
          ),
        ],
      ),
    );
    return GestureDetector(onTap: onTap, child: child);
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  const GhostButton({super.key, required this.label, this.onTap, this.icon, this.height = 48});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: C.gold.withValues(alpha: 0.45), width: 1.2),
          color: C.gold.withValues(alpha: 0.05),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: C.goldLite),
              const SizedBox(width: 8),
            ],
            Text(label, style: taj(14, color: C.goldLite, w: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class Ornament extends StatelessWidget {
  final Color color;
  const Ornament({super.key, this.color = C.gold});

  @override
  Widget build(BuildContext context) {
    final c = color.withValues(alpha: 0.55);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: Container(height: 1, color: c.withValues(alpha: 0.35))),
        const SizedBox(width: 6),
        Transform.rotate(angle: 0.785, child: Container(width: 4, height: 4, color: c)),
        const SizedBox(width: 6),
        Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 1))),
        const SizedBox(width: 6),
        Transform.rotate(angle: 0.785, child: Container(width: 4, height: 4, color: c)),
        const SizedBox(width: 6),
        Expanded(child: Container(height: 1, color: c.withValues(alpha: 0.35))),
      ],
    );
  }
}

class Emblem extends StatelessWidget {
  final double size;
  const Emblem({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: C.gold.withValues(alpha: 0.55), width: 1.1),
        gradient: const RadialGradient(colors: [Color(0xFF175243), Color(0xFF0A2C22)]),
      ),
      child: Icon(Icons.nightlight_round, size: size * 0.46, color: C.goldLite),
    );
  }
}
