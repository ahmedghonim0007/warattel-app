import 'package:flutter/material.dart';

import 'svgpath.dart';

/// A part of an icon: path data in a 24x24 box, filled or stroked.
typedef IPart = (String, bool);

class Ico {
  final List<IPart> parts;
  final double sw;
  const Ico(this.parts, {this.sw = 1.8});
}

/// Icons copied one-to-one from the approved design (24x24, stroke 1.7-2.2).
class Ics {
  static const reels = Ico([
    ('M8.2 3.2h7.6a5 5 0 0 1 5 5v7.6a5 5 0 0 1-5 5H8.2a5 5 0 0 1-5-5V8.2a5 5 0 0 1 5-5z', false),
    ('M10.2 8.6l5.4 3.4-5.4 3.4z', true),
  ], sw: 1.7);

  static const compass = Ico([
    ('M3.4 12a8.6 8.6 0 1 0 17.2 0a8.6 8.6 0 1 0-17.2 0', false),
    ('M15.2 8.8l-2 4.4-4.4 2 2-4.4z', false),
  ], sw: 1.7);

  static const plus = Ico([('M12 5.5v13M5.5 12h13', false)], sw: 2.2);
  static const bell = Ico([
    ('M18 15.6V11a6 6 0 1 0-12 0v4.6L4.6 18h14.8z', false),
    ('M10 20.6a2.2 2.2 0 0 0 4 0', false),
  ], sw: 1.7);
  static const dots = Ico([
    ('M4.6 12a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0', true),
    ('M10.6 12a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0', true),
    ('M16.6 12a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0', true),
  ], sw: 0);
  static const heart = Ico([
    ('M12 20s-7.2-4.4-7.2-9.3A4.2 4.2 0 0 1 12 8.2a4.2 4.2 0 0 1 7.2 2.5C19.2 15.6 12 20 12 20z', false),
  ], sw: 1.8);
  static const heartFill = Ico([
    ('M12 20s-7.2-4.4-7.2-9.3A4.2 4.2 0 0 1 12 8.2a4.2 4.2 0 0 1 7.2 2.5C19.2 15.6 12 20 12 20z', true),
  ], sw: 0);
  static const comment = Ico([
    ('M20 12.2c0 3.7-3.6 6.7-8 6.7a9.7 9.7 0 0 1-2.6-.35L5 20.2l1.1-3.1A6.2 6.2 0 0 1 4 12.2c0-3.7 3.6-6.7 8-6.7s8 3 8 6.7z', false),
  ], sw: 1.8);
  static const bookmark = Ico([
    ('M7 4.6h10a1 1 0 0 1 1 1v14.2l-6-3.9-6 3.9V5.6a1 1 0 0 1 1-1z', false),
  ], sw: 1.8);
  static const bookmarkFill = Ico([
    ('M7 4.6h10a1 1 0 0 1 1 1v14.2l-6-3.9-6 3.9V5.6a1 1 0 0 1 1-1z', true),
  ], sw: 0);
  static const lock = Ico([
    ('M7.5 10.5V8a4.5 4.5 0 0 1 9 0v2.5', false),
    ('M5.6 10.5h12.8a1 1 0 0 1 1 1v7.4a1 1 0 0 1-1 1H5.6a1 1 0 0 1-1-1v-7.4a1 1 0 0 1 1-1z', false),
  ], sw: 1.7);
  static const copy = Ico([
    ('M9 9h9.4a1 1 0 0 1 1 1v9.4a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V10a1 1 0 0 1 1-1z', false),
    ('M15.5 6.6V4.6a1 1 0 0 0-1-1H4.6a1 1 0 0 0-1 1v9.9a1 1 0 0 0 1 1h2', false),
  ], sw: 1.6);
  static const share = Ico([
    ('M20.5 3.5L10 14', false),
    ('M20.5 3.5l-6.2 17-3.4-6.6-6.6-3.4z', false),
  ], sw: 1.8);
  static const search = Ico([
    ('M4 11a7 7 0 1 0 14 0a7 7 0 1 0-14 0', false),
    ('M20 20l-3.6-3.6', false),
  ], sw: 1.9);
  static const camera = Ico([
    ('M3.4 8.8h3.1l1.5-2.3h8l1.5 2.3h3.1v9.4H3.4z', false),
    ('M8.8 13.2a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0-6.4 0', false),
  ], sw: 1.8);
  static const gallery = Ico([
    ('M6.4 4.6h11.2a3 3 0 0 1 3 3v8.8a3 3 0 0 1-3 3H6.4a3 3 0 0 1-3-3V7.6a3 3 0 0 1 3-3z', false),
    ('M7.4 10a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0-3.2 0', false),
    ('M4.6 17.4l4.6-4.3 3.6 3.3 3-2.6 3.6 3.4', false),
  ], sw: 1.8);
  static const close = Ico([('M6.4 6.4l11.2 11.2M17.6 6.4L6.4 17.6', false)], sw: 2.0);
  static const back = Ico([('M9.5 6l6 6-6 6', false)], sw: 2.0);
  static const flash = Ico([('M13.4 3L6.6 13.4h4.4L10 21l7-10.6h-4.4z', false)], sw: 1.8);
  static const timer = Ico([
    ('M4.6 13.4a7.4 7.4 0 1 0 14.8 0a7.4 7.4 0 1 0-14.8 0', false),
    ('M12 9.6v3.8h2.8M9.6 3.4h4.8', false),
  ], sw: 1.8);
  static const flip = Ico([
    ('M4.6 9.4A7.6 7.6 0 0 1 18 7.4', false),
    ('M19.4 14.6A7.6 7.6 0 0 1 6 16.6', false),
    ('M18 3.8v3.9h-3.9M6 20.2v-3.9h3.9', false),
  ], sw: 1.8);
  static const eye = Ico([
    ('M2.8 12S6.2 6.4 12 6.4 21.2 12 21.2 12 17.8 17.6 12 17.6 2.8 12 2.8 12z', false),
    ('M9.4 12a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0-5.2 0', false),
  ], sw: 1.8);
  static const download = Ico([
    ('M12 4v10', false),
    ('M7.6 10l4.4 4.4 4.4-4.4', false),
    ('M5 19.4h14', false),
  ], sw: 1.8);
  static const play = Ico([('M8 5.6l10 6.4-10 6.4z', true)], sw: 0);
  static const audio = Ico([
    ('M5.6 17a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0-4.8 0', false),
    ('M15 15a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0-4.8 0', false),
    ('M10.4 17V7.6l9.4-2v9.4', false),
  ], sw: 1.8);
  static const chev = Ico([('M14.5 6.5L9 12l5.5 5.5', false)], sw: 1.9);
  static const check = Ico([('M5 12.6l4.4 4.4L19 7.4', false)], sw: 2.0);
  static const gear = Ico([
    ('M19.4 13.5a7.6 7.6 0 0 0 0-3l1.8-1.4-1.8-3.2-2.2.9a7.6 7.6 0 0 0-2.6-1.5L14.2 3h-3.6l-.4 2.3a7.6 7.6 0 0 0-2.6 1.5l-2.2-.9L3.6 9.1l1.8 1.4a7.6 7.6 0 0 0 0 3l-1.8 1.4 1.8 3.2 2.2-.9a7.6 7.6 0 0 0 2.6 1.5l.4 2.3h3.6l.4-2.3a7.6 7.6 0 0 0 2.6-1.5l2.2.9 1.8-3.2z', false),
    ('M8.8 12a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0-6.4 0', false),
  ], sw: 1.6);
  static const person = Ico([
    ('M8.6 7.8a3.4 3.4 0 1 0 6.8 0a3.4 3.4 0 1 0-6.8 0', false),
    ('M4.8 20.2c0-4 3.2-6.6 7.2-6.6s7.2 2.6 7.2 6.6', false),
  ], sw: 1.7);
}

/// Verified seal — gold badge with a dark check, exactly as in the design.
class VerifiedSeal extends StatelessWidget {
  final double size;
  final Color color;
  final Color checkColor;
  const VerifiedSeal({super.key, this.size = 15, this.color = const Color(0xFFDFBC7A), this.checkColor = const Color(0xFF0B0F0D)});

  static const _seal = 'M12 2.6l2.4 1.8 3-.1 1 2.8 2.4 1.8-1 2.8 1 2.8-2.4 1.8-1 2.8-3-.1L12 21.4l-2.4-1.8-3 .1-1-2.8L3.2 15l1-2.8-1-2.8L5.6 7.6l1-2.8 3 .1z';
  static const _tick = 'M8.6 12.2l2.4 2.4 4.4-4.6';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SealPainter(color, checkColor)),
    );
  }
}

class _SealPainter extends CustomPainter {
  final Color color;
  final Color checkColor;
  _SealPainter(this.color, this.checkColor);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    canvas.drawPath(
      parseSvgPath(VerifiedSeal._seal),
      Paint()..color = color..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      parseSvgPath(VerifiedSeal._tick),
      Paint()
        ..color = checkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SealPainter old) => old.color != color || old.checkColor != checkColor;
}

class Wic extends StatelessWidget {
  final Ico ico;
  final double size;
  final Color color;
  final double? stroke;
  const Wic(this.ico, {super.key, this.size = 22, this.color = Colors.white, this.stroke});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IcoPainter(ico, color, stroke)),
    );
  }
}

class _IcoPainter extends CustomPainter {
  final Ico ico;
  final Color color;
  final double? stroke;
  _IcoPainter(this.ico, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    final sw = stroke ?? ico.sw;
    for (final part in ico.parts) {
      final path = parseSvgPath(part.$1);
      final paint = Paint()..color = color;
      if (part.$2) {
        paint.style = PaintingStyle.fill;
      } else {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IcoPainter old) => old.ico != ico || old.color != color || old.stroke != stroke;
}
