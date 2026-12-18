import 'package:flutter/material.dart';

/// ثلاثة اتجاهات تصميم مقترحة لشاشة الفيديوهات + شاشة قايمة، للعرض فقط.
class Concept {
  final String label;
  final Color bg;
  final Color card;
  final Color fg;
  final Color muted;
  final Color accent;
  final Color line;
  final bool dark;
  final Color ctaBg;
  final Color ctaFg;
  const Concept({
    required this.label,
    required this.bg,
    required this.card,
    required this.fg,
    required this.muted,
    required this.accent,
    required this.line,
    required this.dark,
    this.ctaBg = const Color(0xFF1F7A5C),
    this.ctaFg = const Color(0xFFFFFFFF),
  });
}

const conceptLight = Concept(
  label: '١ — أبيض نضيف بلون واحد',
  bg: Color(0xFFFFFFFF),
  card: Color(0xFFF5F5F5),
  fg: Color(0xFF111111),
  muted: Color(0xFF8A8A8A),
  accent: Color(0xFF1F7A5C),
  line: Color(0xFFEDEDED),
  dark: false,
);

const conceptDark = Concept(
  label: '٢ — غامق هادي',
  bg: Color(0xFF0E1110),
  card: Color(0xFF181D1B),
  fg: Color(0xFFEDEFEE),
  muted: Color(0xFF8B9491),
  accent: Color(0xFF9CC3B2),
  line: Color(0xFF232A27),
  dark: true,
);

const conceptGrey = Concept(
  label: '٣ — رمادي فاتح زي التطبيقات الكبيرة',
  bg: Color(0xFFF4F5F7),
  card: Color(0xFFFFFFFF),
  fg: Color(0xFF111418),
  muted: Color(0xFF6B7280),
  accent: Color(0xFF0E7490),
  line: Color(0xFFE6E8EC),
  dark: false,
);


const conceptWhite = Concept(
  label: 'الثيم الأبيض',
  bg: Color(0xFFFFFFFF),
  card: Color(0xFFF5F6F7),
  fg: Color(0xFF111315),
  muted: Color(0xFF8A9099),
  accent: Color(0xFFA98545),
  line: Color(0xFFECEEF0),
  dark: false,
  ctaBg: Color(0xFF111315),
  ctaFg: Color(0xFFFFFFFF),
);

const conceptBlack = Concept(
  label: 'الثيم الأسود',
  bg: Color(0xFF0C0F0E),
  card: Color(0xFF171B1A),
  fg: Color(0xFFEFF1F0),
  muted: Color(0xFF8C948F),
  accent: Color(0xFFC9A24A),
  line: Color(0xFF222826),
  dark: true,
  ctaBg: Color(0xFFC9A24A),
  ctaFg: Color(0xFF16130A),
);

TextStyle cs(Concept c, double size, {Color? color, FontWeight w = FontWeight.w400, double? h}) => TextStyle(
      fontFamily: 'Tajawal',
      fontSize: size,
      color: color ?? c.fg,
      fontWeight: w,
      height: h,
      decoration: TextDecoration.none,
    );

/// لوحة واحدة فيها شاشتين: الفيديوهات + القايمة.
class ConceptBoard extends StatelessWidget {
  final Concept c;
  const ConceptBoard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9EAEC),
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.label,
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1A1D21)),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _Phone(c: c, child: ConceptFeed(c: c))),
                const SizedBox(width: 18),
                Expanded(child: _Phone(c: c, child: ConceptList(c: c))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  final Concept c;
  final Widget child;
  const _Phone({required this.c, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x22000000)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(color: c.bg, child: child),
    );
  }
}

/// شاشة الفيديوهات.
class ConceptFeed extends StatelessWidget {
  final Concept c;
  const ConceptFeed({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('فيديوهات', style: cs(c, 20, w: FontWeight.w700)),
              const Spacer(),
              Icon(Icons.search_rounded, size: 20, color: c.fg),
              const SizedBox(width: 14),
              Icon(Icons.sensors_rounded, size: 20, color: c.fg),
            ],
          ),
          const SizedBox(height: 16),
          // مكان الفيديو
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: c.card,
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.dark ? const Color(0x22FFFFFF) : const Color(0x11000000)),
                        child: Icon(Icons.play_arrow_rounded, size: 30, color: c.fg.withValues(alpha: 0.75)),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 60,
                      child: Column(
                        children: [
                          _rail(Icons.favorite_border_rounded, '123'),
                          _rail(Icons.mode_comment_outlined, '45'),
                          _rail(Icons.bookmark_border_rounded, '12'),
                          _rail(Icons.reply_rounded, ''),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.card, border: Border.all(color: c.line)),
                child: Icon(Icons.person_outline_rounded, size: 18, color: c.muted),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اسم الموهبة', style: cs(c, 13, w: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('عنوان الفيديو يظهر هنا في سطر واحد', style: cs(c, 11.5, color: c.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(height: 3, color: c.line),
                ),
              ),
              const SizedBox(width: 10),
              Directionality(textDirection: TextDirection.ltr, child: Text('0:35 / 1:00', style: cs(c, 10, color: c.muted))),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: c.line,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nav(Icons.home_rounded, 'الرئيسية', true),
              _nav(Icons.explore_outlined, 'استكشاف', false),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.add_rounded, size: 22, color: Colors.white),
              ),
              _nav(Icons.bookmark_border_rounded, 'محفوظات', false),
              _nav(Icons.person_outline_rounded, 'ملفي', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rail(IconData icon, String n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Icon(icon, size: 22, color: c.fg.withValues(alpha: 0.9)),
          if (n.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(n, style: cs(c, 9.5, color: c.muted)),
          ],
        ],
      ),
    );
  }

  Widget _nav(IconData icon, String label, bool active) {
    return Column(
      children: [
        Icon(icon, size: 21, color: active ? c.accent : c.muted),
        const SizedBox(height: 3),
        Text(label, style: cs(c, 9.5, color: active ? c.accent : c.muted, w: active ? FontWeight.w600 : FontWeight.w400)),
      ],
    );
  }
}

/// شاشة القايمة (استكشاف).
class ConceptList extends StatelessWidget {
  final Concept c;
  const ConceptList({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('استكشاف', style: cs(c, 20, w: FontWeight.w700)),
          const SizedBox(height: 14),
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: c.dark ? c.card : (c.bg == const Color(0xFFF4F5F7) ? c.card : const Color(0xFFF5F5F5)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.line),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: c.muted),
                const SizedBox(width: 8),
                Text('دوّر على موهبة أو فيديو', style: cs(c, 12, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('مواهب', style: cs(c, 11.5, color: c.muted, w: FontWeight.w600)),
          const SizedBox(height: 10),
          ...List.generate(3, (i) => _row(round: true)),
          const SizedBox(height: 14),
          Text('فيديوهات', style: cs(c, 11.5, color: c.muted, w: FontWeight.w600)),
          const SizedBox(height: 10),
          ...List.generate(4, (i) => _row(round: false)),
        ],
      ),
    );
  }

  Widget _row({required bool round}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(round ? 18 : 10),
              border: Border.all(color: c.line),
            ),
            child: Icon(round ? Icons.person_outline_rounded : Icons.play_arrow_rounded, size: 17, color: c.muted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 9, width: double.infinity, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 6),
                Container(height: 7, width: 90, decoration: BoxDecoration(color: c.line.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('123', style: cs(c, 10, color: c.muted)),
        ],
      ),
    );
  }
}
