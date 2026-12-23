import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../ui/ic.dart';
import '../ui/radio_card.dart';

/// الصفحة الرئيسية الجديدة — أول تاب، بهوية مختلفة عن الريلز.
class HomeMain extends StatelessWidget {
  final AppState app;
  final Tok tok;
  final ValueChanged<int> onGo;
  final VoidCallback onSearch;
  const HomeMain({
    super.key,
    required this.app,
    required this.tok,
    required this.onGo,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final t = tok;
    final base = Color.lerp(t.bg, const Color(0xFF0B100E), 0.72)!;
    final bottom = Color.lerp(t.bg, const Color(0xFF060908), 0.88)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, bottom],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('ورتّل', style: wt(20, color: t.gold, w: FontWeight.w700, h: 1.15)),
                    Text('مواهب صوتية', style: wt(9.5, color: t.muted, w: FontWeight.w500, h: 1.3)),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onSearch,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: t.hair, width: 1),
                    ),
                    child: Center(child: Wic(Ics.search, size: 17, color: t.muted)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RadioCard(tok: t),
            const SizedBox(height: 20),
            Row(
              children: [
                _tile(t, 'ريلز', Ics.reels, () => onGo(1)),
                const SizedBox(width: 10),
                _tile(t, 'المواهب', Ics.person, () => onGo(3)),
                const SizedBox(width: 10),
                _tile(t, 'حسابي', Ics.person, () => onGo(5)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Tok t, String label, Ico ico, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 74,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.hair, width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wic(ico, size: 22, color: t.green),
              const SizedBox(height: 6),
              Text(label, style: wt(11, color: t.text, w: FontWeight.w600, h: 1)),
            ],
          ),
        ),
      ),
    );
  }
}
