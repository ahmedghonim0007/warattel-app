import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// نجمة ثمانية (خاتم) — الزخرفة الأساسية في التطبيق.
class WStar extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  const WStar({super.key, this.size = 12, required this.color, this.opacity = 1});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(size: Size(size, size), painter: _StarPainter(color)),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  _StarPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width / 2;
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final a2 = a + math.pi / 8;
      final o = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      final inn = Offset(c.dx + r * 0.55 * math.cos(a2), c.dy + r * 0.55 * math.sin(a2));
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
      p.lineTo(inn.dx, inn.dy);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = color..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

/// تاج صغير فوق الشعار.
class WCrown extends StatelessWidget {
  final double size;
  final Color color;
  const WCrown({super.key, this.size = 14, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size * 1.35, size), painter: _CrownPainter(color));
  }
}

class _CrownPainter extends CustomPainter {
  final Color color;
  _CrownPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.height * 0.09
      ..strokeJoin = StrokeJoin.round;
    final p = Path()
      ..moveTo(s.width * 0.08, s.height * 0.82)
      ..lineTo(s.width * 0.18, s.height * 0.28)
      ..lineTo(s.width * 0.5, s.height * 0.56)
      ..lineTo(s.width * 0.82, s.height * 0.28)
      ..lineTo(s.width * 0.92, s.height * 0.82)
      ..close();
    canvas.drawPath(p, paint);
    canvas.drawCircle(Offset(s.width * 0.18, s.height * 0.2), s.height * 0.06, Paint()..color = color);
    canvas.drawCircle(Offset(s.width * 0.5, s.height * 0.46), s.height * 0.06, Paint()..color = color);
    canvas.drawCircle(Offset(s.width * 0.82, s.height * 0.2), s.height * 0.06, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.color != color;
}

/// شعار «ورتل» بالتاج.
class Wordmark extends StatelessWidget {
  final Tok tok;
  final double size;
  const Wordmark({super.key, required this.tok, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            WCrown(size: size * 0.62, color: tok.gold),
            const SizedBox(width: 5),
            Text('ورتل', style: wd(size, color: tok.text)),
          ],
        ),
        const SizedBox(height: 1),
        WStar(size: size * 0.26, color: tok.gold, opacity: 0.85),
      ],
    );
  }
}

/// علامة التوثيق.
class Verified extends StatelessWidget {
  final double size;
  final Color color;
  const Verified({super.key, this.size = 12, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.verified_rounded, size: size, color: color);
  }
}

enum ChipTone { green, gold, neutral, danger }

class WChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  final IconData? icon;
  final Tok tok;
  final double size;
  const WChip({
    super.key,
    required this.label,
    required this.tok,
    this.tone = ChipTone.neutral,
    this.icon,
    this.size = 10.5,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      ChipTone.green => (tok.greenSoft, tok.isDark ? const Color(0xFF8FD9B6) : tok.green),
      ChipTone.gold => (tok.goldSoft, tok.gold),
      ChipTone.danger => (tok.danger.withValues(alpha: 0.12), tok.danger),
      ChipTone.neutral => (tok.surface2, tok.muted),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 0.85, vertical: size * 0.42),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        border: tone == ChipTone.neutral ? Border.all(color: tok.hair) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: size * 1.15, color: fg),
            SizedBox(width: size * 0.35),
          ],
          Text(label, style: wt(size, color: fg, w: FontWeight.w500)),
        ],
      ),
    );
  }
}

class WPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Tok tok;
  final Color? color;
  final Color? fg;
  final bool outline;
  final double height;
  final double size;
  const WPrimaryButton({
    super.key,
    required this.label,
    required this.tok,
    this.icon,
    this.onTap,
    this.color,
    this.fg,
    this.outline = false,
    this.height = 44,
    this.size = 12.5,
  });

  @override
  Widget build(BuildContext context) {
    final bg = outline ? Colors.transparent : (color ?? tok.green);
    final fgc = fg ?? (outline ? tok.gold : Colors.white);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: outline ? Border.all(color: tok.gold.withValues(alpha: 0.6)) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: size * 1.35, color: fgc),
              const SizedBox(width: 6),
            ],
            Text(label, style: wt(size, color: fgc, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// مربع أيقونة مدوّر — صفوف القوائم.
class IconSquare extends StatelessWidget {
  final IconData icon;
  final Tok tok;
  final double size;
  final Color? bg;
  final Color? fg;
  const IconSquare({
    super.key,
    required this.icon,
    required this.tok,
    this.size = 34,
    this.bg,
    this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg ?? tok.surface2,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: tok.hair),
      ),
      child: Icon(icon, size: size * 0.52, color: fg ?? tok.gold),
    );
  }
}

/// فاصل زخرفي: خط — نجمة — خط.
class OrnDivider extends StatelessWidget {
  final Tok tok;
  final double width;
  const OrnDivider({super.key, required this.tok, this.width = 60});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line(tok),
        const SizedBox(width: 7),
        WStar(size: 9, color: tok.gold, opacity: 0.9),
        const SizedBox(width: 7),
        _line(tok),
      ],
    );
  }

  Widget _line(Tok t) => Container(
        width: width,
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [t.gold.withValues(alpha: 0.0), t.gold.withValues(alpha: 0.45)],
          ),
        ),
      );
}

/// غلاف صفحة الموهبة — نقش هادئ خفيف.
class CoverPattern extends StatelessWidget {
  final Tok tok;
  const CoverPattern({super.key, required this.tok});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CoverPainter(tok), size: Size.infinite);
  }
}

class _CoverPainter extends CustomPainter {
  final Tok tok;
  _CoverPainter(this.tok);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = tok.gold.withValues(alpha: tok.isDark ? 0.12 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const step = 46.0;
    for (var y = 0.0; y < s.height + step; y += step) {
      for (var x = 0.0; x < s.width + step; x += step) {
        final c = Offset(x + step / 2, y + step / 2);
        final r = step / 2;
        final p = Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r, c.dy)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r, c.dy)
          ..close();
        canvas.drawPath(p, paint);
        canvas.drawCircle(c, r * 0.34, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.tok != tok;
}

/// قوس ذهبي — شاشة أول تشغيل.
class ArchPainter extends CustomPainter {
  final Color color;
  ArchPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final w = s.width;
    final h = s.height;
    final p = Path()
      ..moveTo(w * 0.06, h)
      ..lineTo(w * 0.06, h * 0.34)
      ..quadraticBezierTo(w * 0.06, h * 0.03, w * 0.5, h * 0.03)
      ..quadraticBezierTo(w * 0.94, h * 0.03, w * 0.94, h * 0.34)
      ..lineTo(w * 0.94, h);
    canvas.drawPath(p, paint);
    // خط داخلي رفيع
    final p2 = Path()
      ..moveTo(w * 0.10, h)
      ..lineTo(w * 0.10, h * 0.35)
      ..quadraticBezierTo(w * 0.10, h * 0.07, w * 0.5, h * 0.07)
      ..quadraticBezierTo(w * 0.90, h * 0.07, w * 0.90, h * 0.35)
      ..lineTo(w * 0.90, h);
    canvas.drawPath(
      p2,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(ArchPainter old) => old.color != color;
}

/// أيقونة «سجل» المرفوعة في وسط الشريط السفلي.
class MicButton extends StatelessWidget {
  final Tok tok;
  final VoidCallback? onTap;
  final double size;
  const MicButton({super.key, required this.tok, this.onTap, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: tok.green,
          shape: BoxShape.circle,
          border: Border.all(color: tok.gold.withValues(alpha: 0.55), width: 1.2),
          boxShadow: [
            BoxShadow(color: tok.green.withValues(alpha: 0.35), blurRadius: 14, spreadRadius: 1),
          ],
        ),
        child: Icon(Icons.mic_rounded, size: size * 0.46, color: Colors.white),
      ),
    );
  }
}

class WBottomBar extends StatelessWidget {
  final Tok tok;
  final int index;
  final void Function(int)? onTap;
  final VoidCallback? onMic;
  const WBottomBar({super.key, required this.tok, this.index = 0, this.onTap, this.onMic});

  static const labels = ['الرئيسية', 'استكشاف', 'سجل', 'المسابقات', 'الملف الشخصي'];
  static const icons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.mic_rounded,
    Icons.emoji_events_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tok.isDark ? tok.surface : tok.bg,
        border: Border(top: BorderSide(color: tok.hair)),
      ),
      child: SizedBox(
        height: 58,
        child: Row(
          children: List.generate(5, (i) {
            if (i == 2) {
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MicButton(tok: tok, onTap: onMic, size: 34),
                    const SizedBox(height: 2),
                    Text(labels[2], style: wt(9, color: tok.muted)),
                  ],
                ),
              );
            }
            final active = index == i;
            final color = active ? (tok.isDark ? tok.gold : tok.green) : tok.muted;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap?.call(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[i], size: 19, color: color),
                    const SizedBox(height: 3),
                    Text(labels[i], style: wt(9, color: color, w: active ? FontWeight.w700 : FontWeight.w400)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// عمود الأزرار الجانبي في شاشة الفيديوهات.
class ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? count;
  final Tok tok;
  final Color? color;
  final double size;
  final VoidCallback? onTap;
  const ActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.tok,
    this.count,
    this.color,
    this.size = 21,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? tok.text;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size, color: c),
        if (count != null) ...[
          const SizedBox(height: 2),
          Text(count!, style: wt(9, color: c, w: FontWeight.w700)),
        ],
        const SizedBox(height: 1),
        Text(label, style: wt(8.5, color: c.withValues(alpha: 0.8))),
      ],
      ),
    );
  }
}

/// قرص الصوت الدوّار.
class SoundDisc extends StatelessWidget {
  final Tok tok;
  final double size;
  const SoundDisc({super.key, required this.tok, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tok.surface2,
        shape: BoxShape.circle,
        border: Border.all(color: tok.gold.withValues(alpha: 0.5)),
      ),
      child: Icon(Icons.music_note_rounded, size: size * 0.45, color: tok.gold),
    );
  }
}

/// حالة فاضية داخل إطار زخرفي.
class EmptyState extends StatelessWidget {
  final Tok tok;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const EmptyState({
    super.key,
    required this.tok,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tok.hair),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tok.gold.withValues(alpha: 0.45)),
            ),
            child: Icon(icon, size: 24, color: tok.gold.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: wt(12.5, color: tok.text, w: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, textAlign: TextAlign.center, style: wt(10.5, color: tok.muted, h: 1.6)),
          ],
          if (action != null) ...[
            const SizedBox(height: 14),
            action!,
          ],
        ],
      ),
    );
  }
}

/// صورة بديلة (التطبيق لسه من غير محتوى) — تدرّج هادئ مكان الفيديو.
class PhotoStandIn extends StatelessWidget {
  final Tok tok;
  final double seed;
  final IconData icon;
  const PhotoStandIn({super.key, required this.tok, this.seed = 0.5, this.icon = Icons.play_arrow_rounded});

  @override
  Widget build(BuildContext context) {
    final base = Color.lerp(const Color(0xFF55665C), const Color(0xFF1D2C26), seed)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, Color.lerp(base, Colors.black, 0.55)!],
        ),
      ),
      child: Center(
        child: Icon(icon, size: 26, color: Colors.white.withValues(alpha: 0.28)),
      ),
    );
  }
}

/// إطار موبايل للوحات العرض.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  final String label;
  final Tok tok;
  final double width;
  const PhoneFrame({
    super.key,
    required this.child,
    required this.label,
    required this.tok,
    this.width = 208,
  });

  @override
  Widget build(BuildContext context) {
    final height = width * 2.05;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: wt(11, color: const Color(0xFFEDEDEA), w: FontWeight.w700)),
        const SizedBox(height: 7),
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF3A4A43), width: 1.2),
            color: tok.bg,
          ),
          clipBehavior: Clip.antiAlias,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Material(
              color: tok.bg,
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(
                  width: 390,
                  height: 800,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
