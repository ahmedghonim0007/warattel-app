import 'package:flutter/material.dart';

/// علامة Google الرسمية بأربعة ألوان — بترسم بالكود من غير صور.
class GoogleGMark extends StatelessWidget {
  final double size;
  const GoogleGMark({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GPainter()),
    );
  }
}

class _GPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.22;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s - stroke, s - stroke);
    final center = Offset(s / 2, s / 2);
    final r = (s - stroke) / 2;

    void arc(double start, double sweep, Color c) {
      final p = Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep, false, p);
    }

    arc(-0.35, 1.2, const Color(0xFF4285F4)); // أزرق
    arc(0.9, 1.05, const Color(0xFF34A853)); // أخضر
    arc(1.95, 1.0, const Color(0xFFFBBC05)); // أصفر
    arc(2.95, 1.2, const Color(0xFFEA4335)); // أحمر

    // الشرطة الأفقية
    final bar = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(Rect.fromLTWH(center.dx - stroke * 0.1, center.dy - stroke * 0.55, r + stroke * 0.1, stroke * 1.1), bar);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
