import 'dart:math' as math;

import 'package:flutter/material.dart';

/// طقم أيقونات ورتّل — كلها مرسومة بخطوط رفيعة بنفس الوزن، مش أيقونات النظام.
enum WGlyph {
  home,
  compass,
  mic,
  trophy,
  person,
  search,
  bell,
  gear,
  heart,
  comment,
  bookmark,
  share,
  star,
  play,
  pause,
  camera,
  videoFile,
  lock,
  info,
  help,
  logout,
  check,
  verified,
  music,
  live,
  send,
  image,
  chevronLeft,
  close,
  plus,
  grid,
  flag,
  clock,
  warning,
  refresh,
  gift,
  emoji,
  book,
  sun,
  moon,
  leaf,
  device,
}

class WIcon extends StatelessWidget {
  final WGlyph glyph;
  final double size;
  final Color color;
  final double stroke;
  final bool filled;
  final bool mirror;
  const WIcon(
    this.glyph, {
    super.key,
    this.size = 20,
    this.color = Colors.white,
    this.stroke = 1.5,
    this.filled = false,
    this.mirror = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WIconPainter(glyph: glyph, color: color, stroke: stroke, filled: filled, mirror: mirror),
      ),
    );
  }
}

class _WIconPainter extends CustomPainter {
  final WGlyph glyph;
  final Color color;
  final double stroke;
  final bool filled;
  final bool mirror;
  _WIconPainter({required this.glyph, required this.color, required this.stroke, required this.filled, required this.mirror});

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24.0;
    canvas.save();
    canvas.scale(k, k);
    if (mirror) {
      canvas.translate(24, 0);
      canvas.scale(-1, 1);
    }
    final p = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (glyph) {
      case WGlyph.home:
        canvas.drawPath(
          Path()
            ..moveTo(3.5, 10.5)
            ..lineTo(12, 3.5)
            ..lineTo(20.5, 10.5)
            ..lineTo(20.5, 20)
            ..lineTo(3.5, 20)
            ..close(),
          line,
        );
        canvas.drawLine(const Offset(9.5, 20), const Offset(9.5, 14), line);
        canvas.drawLine(const Offset(14.5, 20), const Offset(14.5, 14), line);
        canvas.drawLine(const Offset(9.5, 14), const Offset(14.5, 14), line);
        break;
      case WGlyph.compass:
        canvas.drawCircle(const Offset(12, 12), 8.5, line);
        canvas.drawPath(
          Path()
            ..moveTo(15.5, 8.5)
            ..lineTo(13.4, 13.4)
            ..lineTo(8.5, 15.5)
            ..lineTo(10.6, 10.6)
            ..close(),
          line,
        );
        break;
      case WGlyph.mic:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(12, 9.5), width: 6, height: 11), const Radius.circular(3)),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(7, 12)
            ..arcToPoint(const Offset(17, 12), radius: const Radius.circular(5), clockwise: false),
          line,
        );
        canvas.drawLine(const Offset(12, 17), const Offset(12, 20.5), line);
        canvas.drawLine(const Offset(8.5, 20.5), const Offset(15.5, 20.5), line);
        break;
      case WGlyph.trophy:
        canvas.drawPath(
          Path()
            ..moveTo(7.5, 3.5)
            ..lineTo(16.5, 3.5)
            ..lineTo(16.5, 9)
            ..quadraticBezierTo(16.5, 13.5, 12, 13.5)
            ..quadraticBezierTo(7.5, 13.5, 7.5, 9)
            ..close(),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(7.5, 5)
            ..quadraticBezierTo(4, 5.4, 4.6, 8.4)
            ..quadraticBezierTo(5.1, 10.6, 7.5, 10.6),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(16.5, 5)
            ..quadraticBezierTo(20, 5.4, 19.4, 8.4)
            ..quadraticBezierTo(18.9, 10.6, 16.5, 10.6),
          line,
        );
        canvas.drawLine(const Offset(12, 13.5), const Offset(12, 17), line);
        canvas.drawLine(const Offset(8, 20.5), const Offset(16, 20.5), line);
        canvas.drawLine(const Offset(9.5, 17), const Offset(14.5, 17), line);
        break;
      case WGlyph.person:
        canvas.drawCircle(const Offset(12, 8.2), 3.7, line);
        canvas.drawPath(
          Path()
            ..moveTo(4.8, 20.2)
            ..quadraticBezierTo(5.6, 13.6, 12, 13.6)
            ..quadraticBezierTo(18.4, 13.6, 19.2, 20.2),
          line,
        );
        break;
      case WGlyph.search:
        canvas.drawCircle(const Offset(10.8, 10.8), 6.3, line);
        canvas.drawLine(const Offset(15.4, 15.4), const Offset(20.2, 20.2), line);
        break;
      case WGlyph.bell:
        canvas.drawPath(
          Path()
            ..moveTo(6.4, 16.4)
            ..lineTo(6.4, 11)
            ..quadraticBezierTo(6.4, 5.6, 12, 5.6)
            ..quadraticBezierTo(17.6, 5.6, 17.6, 11)
            ..lineTo(17.6, 16.4)
            ..close(),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(10.2, 18.6)
            ..quadraticBezierTo(12, 20.6, 13.8, 18.6),
          line,
        );
        break;
      case WGlyph.gear:
        canvas.drawCircle(const Offset(12, 12), 3.1, line);
        canvas.drawCircle(const Offset(12, 12), 7.6, line);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(12 + 7.6 * math.cos(a), 12 + 7.6 * math.sin(a)),
            Offset(12 + 9.4 * math.cos(a), 12 + 9.4 * math.sin(a)),
            line,
          );
        }
        break;
      case WGlyph.heart:
        final hp = Path()
          ..moveTo(12, 19.6)
          ..cubicTo(4.2, 14.4, 3.4, 9.6, 6.2, 7.2)
          ..cubicTo(8.2, 5.6, 10.8, 6.4, 12, 8.6)
          ..cubicTo(13.2, 6.4, 15.8, 5.6, 17.8, 7.2)
          ..cubicTo(20.6, 9.6, 19.8, 14.4, 12, 19.6)
          ..close();
        canvas.drawPath(hp, filled ? p : line);
        break;
      case WGlyph.comment:
        canvas.drawPath(
          Path()
            ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3.6, 5, 16.8, 12.4), const Radius.circular(4)))
            ..moveTo(8.4, 17.4)
            ..lineTo(7.4, 20.4)
            ..lineTo(11.4, 17.4),
          line,
        );
        break;
      case WGlyph.bookmark:
        canvas.drawPath(
          Path()
            ..moveTo(6.6, 3.8)
            ..lineTo(17.4, 3.8)
            ..lineTo(17.4, 20.2)
            ..lineTo(12, 15.8)
            ..lineTo(6.6, 20.2)
            ..close(),
          filled ? p : line,
        );
        break;
      case WGlyph.share:
        canvas.drawPath(
          Path()
            ..moveTo(4.4, 12)
            ..quadraticBezierTo(9.6, 11.4, 12.4, 6.6)
            ..moveTo(12.4, 6.6)
            ..lineTo(12.4, 17.4)
            ..moveTo(12.4, 6.6)
            ..lineTo(19.6, 12)
            ..moveTo(12.4, 17.4)
            ..lineTo(19.6, 12),
          line,
        );
        break;
      case WGlyph.star:
        final sp = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final r = i.isEven ? 8.6 : 3.9;
          final o = Offset(12 + r * math.cos(a), 12 + r * math.sin(a));
          if (i == 0) {
            sp.moveTo(o.dx, o.dy);
          } else {
            sp.lineTo(o.dx, o.dy);
          }
        }
        sp.close();
        canvas.drawPath(sp, filled ? p : line);
        break;
      case WGlyph.play:
        canvas.drawPath(
          Path()
            ..moveTo(8.6, 5.4)
            ..lineTo(18.4, 12)
            ..lineTo(8.6, 18.6)
            ..close(),
          filled ? p : line,
        );
        break;
      case WGlyph.pause:
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 5.6, 2.8, 12.8), const Radius.circular(1.2)), p);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(13.2, 5.6, 2.8, 12.8), const Radius.circular(1.2)), p);
        break;
      case WGlyph.camera:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(3, 7, 18, 12.6), const Radius.circular(3.2)),
          line,
        );
        canvas.drawCircle(const Offset(12, 13.3), 3.5, line);
        canvas.drawLine(const Offset(8.4, 7), const Offset(9.8, 4.4), line);
        canvas.drawLine(const Offset(9.8, 4.4), const Offset(14.2, 4.4), line);
        canvas.drawLine(const Offset(14.2, 4.4), const Offset(15.6, 7), line);
        break;
      case WGlyph.videoFile:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(3.4, 5, 17.2, 14), const Radius.circular(3)),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(10.4, 9.4)
            ..lineTo(15.2, 12)
            ..lineTo(10.4, 14.6)
            ..close(),
          line,
        );
        break;
      case WGlyph.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(5.4, 10.6, 13.2, 9.6), const Radius.circular(2.6)),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(8.4, 10.6)
            ..lineTo(8.4, 8.4)
            ..quadraticBezierTo(8.4, 4.8, 12, 4.8)
            ..quadraticBezierTo(15.6, 4.8, 15.6, 8.4)
            ..lineTo(15.6, 10.6),
          line,
        );
        break;
      case WGlyph.info:
        canvas.drawCircle(const Offset(12, 12), 8.4, line);
        canvas.drawLine(const Offset(12, 11), const Offset(12, 16.2), line);
        canvas.drawCircle(const Offset(12, 8), 0.9, p);
        break;
      case WGlyph.help:
        canvas.drawCircle(const Offset(12, 12), 8.4, line);
        canvas.drawPath(
          Path()
            ..moveTo(9.6, 9.4)
            ..quadraticBezierTo(9.8, 6.9, 12.1, 6.9)
            ..quadraticBezierTo(14.6, 6.9, 14.5, 9.2)
            ..quadraticBezierTo(14.4, 11, 12, 11.6)
            ..lineTo(12, 13.6),
          line,
        );
        canvas.drawCircle(const Offset(12, 16.6), 0.9, p);
        break;
      case WGlyph.logout:
        canvas.drawPath(
          Path()
            ..moveTo(13.6, 4.6)
            ..lineTo(5.6, 4.6)
            ..lineTo(5.6, 19.4)
            ..lineTo(13.6, 19.4),
          line,
        );
        canvas.drawLine(const Offset(10.6, 12), const Offset(19.4, 12), line);
        canvas.drawLine(const Offset(16.4, 9), const Offset(19.4, 12), line);
        canvas.drawLine(const Offset(16.4, 15), const Offset(19.4, 12), line);
        break;
      case WGlyph.check:
        canvas.drawPath(
          Path()
            ..moveTo(5.4, 12.6)
            ..lineTo(10, 17)
            ..lineTo(18.6, 7.4),
          line,
        );
        break;
      case WGlyph.verified:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.2)
            ..lineTo(14.4, 5.6)
            ..lineTo(17.8, 5.4)
            ..lineTo(17.6, 8.8)
            ..lineTo(20, 12)
            ..lineTo(17.6, 15.2)
            ..lineTo(17.8, 18.6)
            ..lineTo(14.4, 18.4)
            ..lineTo(12, 20.8)
            ..lineTo(9.6, 18.4)
            ..lineTo(6.2, 18.6)
            ..lineTo(6.4, 15.2)
            ..lineTo(4, 12)
            ..lineTo(6.4, 8.8)
            ..lineTo(6.2, 5.4)
            ..lineTo(9.6, 5.6)
            ..close(),
          filled ? p : line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(8.6, 12.2)
            ..lineTo(11, 14.6)
            ..lineTo(15.6, 9.4),
          filled
              ? (Paint()
                ..color = Colors.white
                ..style = PaintingStyle.stroke
                ..strokeWidth = stroke
                ..strokeCap = StrokeCap.round)
              : line,
        );
        break;
      case WGlyph.music:
        canvas.drawLine(const Offset(15.4, 6.2), const Offset(15.4, 16.2), line);
        canvas.drawLine(const Offset(15.4, 6.2), const Offset(9.4, 7.6), line);
        canvas.drawLine(const Offset(9.4, 7.6), const Offset(9.4, 17.6), line);
        canvas.drawCircle(const Offset(7.4, 17.8), 2.1, line);
        canvas.drawCircle(const Offset(13.4, 16.4), 2.1, line);
        break;
      case WGlyph.live:
        canvas.drawCircle(const Offset(12, 12), 2, p);
        for (var i = 1; i <= 2; i++) {
          canvas.drawArc(Rect.fromCircle(center: const Offset(12, 12), radius: 4.4 * i), -0.9, 1.8, false, line);
          canvas.drawArc(Rect.fromCircle(center: const Offset(12, 12), radius: 4.4 * i), math.pi - 0.9, 1.8, false, line);
        }
        break;
      case WGlyph.send:
        canvas.drawPath(
          Path()
            ..moveTo(4.4, 11.6)
            ..lineTo(19.6, 4.6)
            ..lineTo(13.2, 19.8)
            ..lineTo(11.2, 12.8)
            ..close(),
          line,
        );
        break;
      case WGlyph.image:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(3.4, 5, 17.2, 14), const Radius.circular(3)),
          line,
        );
        canvas.drawCircle(const Offset(8.8, 10), 1.6, line);
        canvas.drawPath(
          Path()
            ..moveTo(4.4, 17.4)
            ..lineTo(10, 12.2)
            ..lineTo(14, 16)
            ..lineTo(16.4, 13.8)
            ..lineTo(19.6, 17.4),
          line,
        );
        break;
      case WGlyph.chevronLeft:
        canvas.drawPath(
          Path()
            ..moveTo(14.4, 5.6)
            ..lineTo(8.4, 12)
            ..lineTo(14.4, 18.4),
          line,
        );
        break;
      case WGlyph.close:
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), line);
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), line);
        break;
      case WGlyph.plus:
        canvas.drawLine(const Offset(12, 5.6), const Offset(12, 18.4), line);
        canvas.drawLine(const Offset(5.6, 12), const Offset(18.4, 12), line);
        break;
      case WGlyph.grid:
        for (final r in [
          const Rect.fromLTWH(4, 4, 6.6, 6.6),
          const Rect.fromLTWH(13.4, 4, 6.6, 6.6),
          const Rect.fromLTWH(4, 13.4, 6.6, 6.6),
          const Rect.fromLTWH(13.4, 13.4, 6.6, 6.6),
        ]) {
          canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.8)), line);
        }
        break;
      case WGlyph.flag:
        canvas.drawLine(const Offset(6.6, 3.6), const Offset(6.6, 20.4), line);
        canvas.drawPath(
          Path()
            ..moveTo(6.6, 5)
            ..lineTo(17.6, 5)
            ..lineTo(15.4, 9)
            ..lineTo(17.6, 13)
            ..lineTo(6.6, 13),
          line,
        );
        break;
      case WGlyph.clock:
        canvas.drawCircle(const Offset(12, 12), 8.4, line);
        canvas.drawLine(const Offset(12, 7.4), const Offset(12, 12.4), line);
        canvas.drawLine(const Offset(12, 12.4), const Offset(15.6, 14.2), line);
        break;
      case WGlyph.warning:
        canvas.drawPath(
          Path()
            ..moveTo(12, 4.2)
            ..lineTo(20.4, 19.4)
            ..lineTo(3.6, 19.4)
            ..close(),
          line,
        );
        canvas.drawLine(const Offset(12, 9.6), const Offset(12, 14), line);
        canvas.drawCircle(const Offset(12, 16.6), 0.9, p);
        break;
      case WGlyph.refresh:
        canvas.drawArc(Rect.fromCircle(center: const Offset(12, 12), radius: 7.6), -0.4, 5.0, false, line);
        canvas.drawPath(
          Path()
            ..moveTo(17.6, 3.8)
            ..lineTo(17.9, 8.4)
            ..lineTo(13.4, 7.6),
          line,
        );
        break;
      case WGlyph.gift:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 10, 16, 10), const Radius.circular(2.2)),
          line,
        );
        canvas.drawLine(const Offset(12, 10), const Offset(12, 20), line);
        canvas.drawLine(const Offset(4, 13.6), const Offset(20, 13.6), line);
        canvas.drawPath(
          Path()
            ..moveTo(12, 10)
            ..quadraticBezierTo(7.6, 9.4, 8, 6.6)
            ..quadraticBezierTo(8.6, 4.4, 11, 6)
            ..quadraticBezierTo(11.8, 7.6, 12, 10),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(12, 10)
            ..quadraticBezierTo(16.4, 9.4, 16, 6.6)
            ..quadraticBezierTo(15.4, 4.4, 13, 6)
            ..quadraticBezierTo(12.2, 7.6, 12, 10),
          line,
        );
        break;
      case WGlyph.emoji:
        canvas.drawCircle(const Offset(12, 12), 8.4, line);
        canvas.drawCircle(const Offset(9.2, 10), 0.95, p);
        canvas.drawCircle(const Offset(14.8, 10), 0.95, p);
        canvas.drawPath(
          Path()
            ..moveTo(8.8, 14.4)
            ..quadraticBezierTo(12, 17.6, 15.2, 14.4),
          line,
        );
        break;
      case WGlyph.sun:
        canvas.drawCircle(const Offset(12, 12), 4.2, line);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(12 + 6.6 * math.cos(a), 12 + 6.6 * math.sin(a)),
            Offset(12 + 9.0 * math.cos(a), 12 + 9.0 * math.sin(a)),
            line,
          );
        }
        break;
      case WGlyph.moon:
        canvas.drawPath(
          Path()
            ..addArc(Rect.fromCircle(center: const Offset(12, 12), radius: 8), -1.15, 3.6),
          line,
        );
        canvas.drawPath(
          Path()
            ..addArc(Rect.fromCircle(center: const Offset(9.4, 10.2), radius: 7.4), -1.5, 3.4),
          line,
        );
        break;
      case WGlyph.leaf:
        canvas.drawPath(
          Path()
            ..moveTo(5.6, 18.4)
            ..quadraticBezierTo(5.6, 6.6, 18.4, 5.6)
            ..quadraticBezierTo(18.4, 18.4, 5.6, 18.4)
            ..close(),
          line,
        );
        canvas.drawLine(const Offset(5.6, 18.4), const Offset(15.4, 8.6), line);
        break;
      case WGlyph.device:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(7, 3.4, 10, 17.2), const Radius.circular(2.6)),
          line,
        );
        canvas.drawLine(const Offset(10.6, 17.6), const Offset(13.4, 17.6), line);
        break;
      case WGlyph.book:
        canvas.drawPath(
          Path()
            ..moveTo(12, 6.4)
            ..quadraticBezierTo(9, 4.6, 4.4, 5.2)
            ..lineTo(4.4, 18.4)
            ..quadraticBezierTo(9, 17.8, 12, 19.6)
            ..quadraticBezierTo(15, 17.8, 19.6, 18.4)
            ..lineTo(19.6, 5.2)
            ..quadraticBezierTo(15, 4.6, 12, 6.4)
            ..close(),
          line,
        );
        canvas.drawLine(const Offset(12, 6.4), const Offset(12, 19.6), line);
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WIconPainter old) =>
      old.glyph != glyph || old.color != color || old.stroke != stroke || old.filled != filled || old.mirror != mirror;
}
