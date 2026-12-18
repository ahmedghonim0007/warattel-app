import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'concepts.dart';
import 'ornaments.dart';

/// أخضر غامق + ذهب — للعرض في اختيار مستوى الزخرفة.
const conceptEmerald = Concept(
  label: 'ورتّل',
  bg: Color(0xFF0A241D),
  card: Color(0xFF12332A),
  fg: Color(0xFFF3F1E8),
  muted: Color(0xFF9CAFA6),
  accent: Color(0xFFC9A24A),
  line: Color(0xFF1E3C33),
  dark: true,
  ctaBg: Color(0xFFC9A24A),
  ctaFg: Color(0xFF16130A),
);

class ProfileLevelsBoard extends StatelessWidget {
  const ProfileLevelsBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9EAEC),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'زخرفة صفحة الملف الشخصي — ١ / ٢ / ٣',
            style: TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A1D21)),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _col(1, '١ — خفيفة')),
                const SizedBox(width: 14),
                Expanded(child: _col(2, '٢ — متوسطة')),
                const SizedBox(width: 14),
                Expanded(child: _col(3, '٣ — غنية')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _col(int level, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4B5057))),
        const SizedBox(height: 6),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: conceptEmerald.bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x22000000)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(color: conceptEmerald.bg, child: ProfileVariant(level: level)),
          ),
        ),
      ],
    );
  }
}

class ProfileVariant extends StatelessWidget {
  final int level;
  const ProfileVariant({super.key, required this.level});

  Concept get c => conceptEmerald;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (level == 3)
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: PageBorderPainter(c.accent.withValues(alpha: 0.35)))),
          ),
        Column(
          children: [
            // هيدر
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Row(
                children: [
                  Text('ملفي', style: cs(c, 15, w: FontWeight.w700)),
                  const Spacer(),
                  Icon(Icons.settings_outlined, size: 17, color: c.muted),
                ],
              ),
            ),
            // شريط زخرفي
            SizedBox(
              height: level == 1 ? 16 : 22,
              child: CustomPaint(
                painter: HeaderBandPainter(
                  c.accent.withValues(alpha: level == 1 ? 0.28 : 0.45),
                  dense: level >= 2,
                ),
              ),
            ),
            if (level >= 2)
              SizedBox(
                height: 18,
                child: CustomPaint(painter: ArabesqueBandPainter(c.accent.withValues(alpha: 0.4))),
              ),
            const SizedBox(height: 14),
            // الصورة
            _avatar(),
            const SizedBox(height: 10),
            Text('اسم الموهبة', style: cs(c, 13, w: FontWeight.w700)),
            const SizedBox(height: 3),
            Text('@handle · مصر', style: cs(c, 9.5, color: c.muted)),
            const SizedBox(height: 14),
            _stats(),
            const SizedBox(height: 14),
            _button(),
            const SizedBox(height: 18),
            _section('فيديوهات'),
            const SizedBox(height: 8),
            Expanded(child: _empty()),
          ],
        ),
      ],
    );
  }

  Widget _avatar() {
    final base = Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.card, border: Border.all(color: c.accent.withValues(alpha: 0.45))),
      child: Icon(Icons.person_outline_rounded, size: 26, color: c.muted),
    );
    if (level == 1) {
      return Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent.withValues(alpha: 0.45))),
        child: base,
      );
    }
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: AvatarRingPainter(c.accent.withValues(alpha: 0.6), dots: level == 3 ? 16 : 12))),
          base,
        ],
      ),
    );
  }

  Widget _stats() {
    final items = [('0', 'فيديو'), ('0', 'إعجاب'), ('0', 'متابع')];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: level >= 2
            ? BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accent.withValues(alpha: 0.22)),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                level >= 2
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: OrnStar(color: c.accent.withValues(alpha: 0.5), size: 7),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(width: 1, height: 10, color: c.line),
                      ),
              Column(
                children: [
                  Text(items[i].$1, style: cs(c, 11.5, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(items[i].$2, style: cs(c, 8.5, color: c.muted)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _button() {
    final label = Text('ارفع فيديو', style: cs(c, 11, color: c.ctaFg, w: FontWeight.w700));
    if (level < 3) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(
          height: 34,
          decoration: BoxDecoration(color: c.ctaBg, borderRadius: BorderRadius.circular(9)),
          child: Center(child: label),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: c.ctaBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.accent.withValues(alpha: 0.9)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OrnStar(color: c.ctaFg.withValues(alpha: 0.85), size: 9),
            const SizedBox(width: 8),
            label,
            const SizedBox(width: 8),
            OrnStar(color: c.ctaFg.withValues(alpha: 0.85), size: 9),
          ],
        ),
      ),
    );
  }

  Widget _section(String text) {
    if (level < 2) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Align(alignment: Alignment.centerRight, child: Text(text, style: cs(c, 10, color: c.muted, w: FontWeight.w600))),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          OrnStar(color: c.accent.withValues(alpha: 0.55), size: 8),
          const SizedBox(width: 6),
          Text(text, style: cs(c, 10, color: c.muted, w: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: c.accent.withValues(alpha: 0.25))),
        ],
      ),
    );
  }

  Widget _empty() {
    final inner = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.videocam_outlined, size: 20, color: c.muted),
        const SizedBox(height: 8),
        Text('لسه مفيش فيديوهات', style: cs(c, 9.5, color: c.muted)),
      ],
    );
    if (level == 1) return Center(child: inner);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: OrnFrame(c: c, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18), child: inner),
      ),
    );
  }
}

/// نمط هندسي (شبكة مثمنات) — للهيدر.
class HeaderBandPainter extends CustomPainter {
  final Color color;
  final bool dense;
  HeaderBandPainter(this.color, {this.dense = false});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final step = dense ? 14.0 : 20.0;
    for (double x = -step; x < size.width + step; x += step) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + step / 2, 0)
        ..lineTo(x + step, size.height);
      canvas.drawPath(path, p);
      if (dense) {
        final mid = Path()
          ..moveTo(x + step / 2, size.height)
          ..lineTo(x + step, 0)
          ..lineTo(x + step * 1.5, size.height);
        canvas.drawPath(mid, p..color = color.withValues(alpha: color.a * 0.6));
        p.color = color;
      }
    }
  }

  @override
  bool shouldRepaint(covariant HeaderBandPainter old) => old.color != color || old.dense != dense;
}

/// شريط أرابيسك: نجوم صغيرة متصلة بأقواس.
class ArabesqueBandPainter extends CustomPainter {
  final Color color;
  ArabesqueBandPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final h = size.height;
    const step = 26.0;
    for (double x = -step; x < size.width + step; x += step) {
      final r = Rect.fromLTWH(x, h * 0.15, step, h * 0.7);
      canvas.drawArc(r, math.pi, math.pi, false, p);
      canvas.drawArc(r.shift(Offset(step / 2, 0)), 0, math.pi, false, p);
    }
  }

  @override
  bool shouldRepaint(covariant ArabesqueBandPainter old) => old.color != color;
}

/// حلقة نقاط حوالين الصورة.
class AvatarRingPainter extends CustomPainter {
  final Color color;
  final int dots;
  AvatarRingPainter(this.color, {this.dots = 12});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.35);
    canvas.drawCircle(c, r, ring);
    final dot = Paint()..color = color;
    for (var i = 0; i < dots; i++) {
      final a = i * 2 * math.pi / dots;
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      canvas.drawCircle(pt, 1.4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant AvatarRingPainter old) => old.color != color || old.dots != dots;
}

/// إطار رفيع حوالين الصفحة كلها.
class PageBorderPainter extends CustomPainter {
  final Color color;
  PageBorderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(6, 6, size.width - 12, size.height - 12), const Radius.circular(14)),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(10, 10, size.width - 20, size.height - 20), const Radius.circular(11)),
      p..color = color.withValues(alpha: color.a * 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant PageBorderPainter old) => old.color != color;
}
