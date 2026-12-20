import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// خلفية زخرفية بديلة عن المستطيل الرمادي الفاضي اللي كان واقف مكان صورة.
/// تصميم من صنع التطبيق: تدرّج من ألوان الثيم + زخرفة هندسية إسلامية خفيفة،
/// ولو [arch] متفعّل بيترسم ظل قوس محراب، ولو [icon] متحدّد بيظهر في النص.
class OrnamentBox extends StatelessWidget {
  final Tok tok;
  final bool arch;
  final Widget? icon;

  const OrnamentBox({
    super.key,
    required this.tok,
    this.arch = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OrnamentPainter(tok: tok, arch: arch),
      child: icon == null
          ? const SizedBox.expand()
          : Center(child: Opacity(opacity: 0.45, child: icon!)),
    );
  }
}

class _OrnamentPainter extends CustomPainter {
  final Tok tok;
  final bool arch;
  _OrnamentPainter({required this.tok, required this.arch});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (size.width <= 0 || size.height <= 0) return;

    // 1) تدرّج هادي من ألوان الثيم
    final base = Color.lerp(tok.surface2, tok.green, tok.isDark ? 0.16 : 0.10)!;
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [base, Color.lerp(base, tok.bg, 0.62)!],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = shader);

    // 2) زخرفة هندسية: شبكة معينات متداخلة، خفيفة جداً
    canvas.save();
    canvas.clipRect(rect);
    final cell = (size.shortestSide / 5).clamp(20.0, 44.0);
    final ink = (tok.isDark ? tok.gold : tok.green)
        .withValues(alpha: tok.isDark ? 0.085 : 0.10);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ink;
    var row = 0;
    for (double y = -cell * 0.5; y < size.height + cell; y += cell * 0.5, row++) {
      final shift = row.isEven ? 0.0 : cell * 0.5;
      for (double x = -cell + shift; x < size.width + cell; x += cell) {
        final p = Path()
          ..moveTo(x, y - cell * 0.5)
          ..lineTo(x + cell * 0.5, y)
          ..lineTo(x, y + cell * 0.5)
          ..lineTo(x - cell * 0.5, y)
          ..close();
        canvas.drawPath(p, line);
      }
    }
    canvas.restore();

    // 3) قوس محراب + ظلّه
    if (arch && size.height > 40) {
      final w = size.width, h = size.height;
      final outer = Path()
        ..moveTo(w * 0.16, h)
        ..lineTo(w * 0.16, h * 0.56)
        ..quadraticBezierTo(w * 0.16, h * 0.22, w * 0.5, h * 0.06)
        ..quadraticBezierTo(w * 0.84, h * 0.22, w * 0.84, h * 0.56)
        ..lineTo(w * 0.84, h);
      final shadow = Path()
        ..moveTo(w * 0.20, h)
        ..lineTo(w * 0.20, h * 0.57)
        ..quadraticBezierTo(w * 0.20, h * 0.26, w * 0.5, h * 0.11)
        ..quadraticBezierTo(w * 0.80, h * 0.26, w * 0.80, h * 0.57)
        ..lineTo(w * 0.80, h)
        ..close();
      canvas.drawPath(
        shadow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.0),
              Colors.black.withValues(alpha: tok.isDark ? 0.22 : 0.10),
            ],
          ).createShader(rect),
      );
      canvas.drawPath(
        outer,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = tok.gold.withValues(alpha: tok.isDark ? 0.42 : 0.46),
      );
      final inner = Path()
        ..moveTo(w * 0.20, h)
        ..lineTo(w * 0.20, h * 0.57)
        ..quadraticBezierTo(w * 0.20, h * 0.26, w * 0.5, h * 0.11)
        ..quadraticBezierTo(w * 0.80, h * 0.26, w * 0.80, h * 0.57)
        ..lineTo(w * 0.80, h);
      canvas.drawPath(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = tok.gold.withValues(alpha: tok.isDark ? 0.24 : 0.28),
      );
      // نجمة ثمانية صغيرة في قمة القوس
      final c = Offset(w * 0.5, h * 0.14);
      final star = Paint()..color = tok.gold.withValues(alpha: tok.isDark ? 0.55 : 0.6);
      final r1 = (size.shortestSide * 0.045).clamp(4.0, 9.0);
      final sp = Path();
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8;
        final r = i.isEven ? r1 : r1 * 0.42;
        final px = c.dx + r * math.cos(a);
        final py = c.dy + r * math.sin(a);
        if (i == 0) {
          sp.moveTo(px, py);
        } else {
          sp.lineTo(px, py);
        }
      }
      sp.close();
      canvas.drawPath(sp, star);

      // تدرّج سفلي بيدوّب الشريط في خلفية الصفحة من غير خط فاصل
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.62, size.width, size.height * 0.38),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tok.bg.withValues(alpha: 0.0), tok.bg],
          ).createShader(Rect.fromLTWH(0, size.height * 0.62, size.width, size.height * 0.38)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrnamentPainter old) =>
      old.tok != tok || old.arch != arch;
}
