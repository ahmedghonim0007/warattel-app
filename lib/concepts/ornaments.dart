import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'concepts.dart';

/// نجمة ثمانية (خاتم) — وحدة زخرفة بسيطة.
class OrnStar extends StatelessWidget {
  final Color color;
  final double size;
  final double stroke;
  const OrnStar({super.key, required this.color, this.size = 10, this.stroke = 1});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _StarPainter(color, stroke));
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  final double stroke;
  _StarPainter(this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4;
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, p);
    // مربع داخلي مايل بيدّي شكل الخاتم
    final inner = Path();
    final ri = r * 0.62;
    for (var i = 0; i < 4; i++) {
      final a = -math.pi / 2 + math.pi / 4 + i * math.pi / 2;
      final pt = Offset(c.dx + ri * math.cos(a), c.dy + ri * math.sin(a));
      if (i == 0) {
        inner.moveTo(pt.dx, pt.dy);
      } else {
        inner.lineTo(pt.dx, pt.dy);
      }
    }
    inner.close();
    canvas.drawPath(inner, p);
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.color != color || old.stroke != stroke;
}

/// فاصل رفيع في نصه نجمة صغيرة.
class OrnDivider extends StatelessWidget {
  final Concept c;
  const OrnDivider({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final line = c.accent.withValues(alpha: 0.28);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: line)),
          const SizedBox(width: 6),
          Transform.rotate(angle: math.pi / 4, child: Container(width: 3, height: 3, color: c.accent.withValues(alpha: 0.45))),
          const SizedBox(width: 6),
          OrnStar(color: c.accent.withValues(alpha: 0.55), size: 9),
          const SizedBox(width: 6),
          Transform.rotate(angle: math.pi / 4, child: Container(width: 3, height: 3, color: c.accent.withValues(alpha: 0.45))),
          const SizedBox(width: 6),
          Expanded(child: Container(height: 1, color: line)),
        ],
      ),
    );
  }
}

/// إطار رفيع بزوايا صغيرة — حوالين الحالات الفاضية وصورة الملف.
class OrnFrame extends StatelessWidget {
  final Concept c;
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  const OrnFrame({super.key, required this.c, required this.child, this.padding = const EdgeInsets.all(14), this.radius = 14});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FramePainter(c.accent.withValues(alpha: 0.30), radius),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  final Color color;
  final double radius;
  _FramePainter(this.color, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(r, p..color = color.withValues(alpha: 0.35));
    // زوايا مؤكدة
    final t = 10.0;
    final corner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = color;
    void tick(Offset o, double dx, double dy) {
      canvas.drawLine(o, o.translate(dx, 0), corner);
      canvas.drawLine(o, o.translate(0, dy), corner);
    }

    tick(const Offset(0, 0), t, t);
    tick(Offset(size.width, 0), -t, t);
    tick(Offset(0, size.height), t, -t);
    tick(Offset(size.width, size.height), -t, -t);
  }

  @override
  bool shouldRepaint(covariant _FramePainter old) => old.color != color;
}

/// شريط زخرفة رفيع جدًا — بيتحط تحت الهيدر مش ورا النص.
class OrnBand extends StatelessWidget {
  final Concept c;
  const OrnBand({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: CustomPaint(painter: _BandPainter(c.accent.withValues(alpha: 0.22))),
    );
  }
}

class _BandPainter extends CustomPainter {
  final Color color;
  _BandPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    const step = 22.0;
    final h = size.height;
    for (double x = 0; x < size.width + step; x += step) {
      final path = Path()
        ..moveTo(x, h)
        ..lineTo(x + step / 2, 0)
        ..lineTo(x + step, h);
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _BandPainter old) => old.color != color;
}
