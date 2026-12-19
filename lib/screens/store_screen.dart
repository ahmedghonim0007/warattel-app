import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/icons.dart';
import '../design/tokens.dart';
import '../store.dart';

/// المتجر — شاشة بتتفتح من الإعدادات. المحتوى لسه فاضي لحد ما يتحدد بيتباع إيه.
class StoreScreen extends StatelessWidget {
  final AppState app;
  const StoreScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(app.theme, platform: Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                  ),
                  const Spacer(),
                  Text('المتجر', style: wt(13, color: tok.text, w: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _ornament(tok),
                  const SizedBox(height: 40),
                  _shelf(tok),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'ورتّل',
                      style: wt(10.5, color: tok.dim, w: FontWeight.w500, h: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// فاصل ذهبي هادي — نفس زخرفة التطبيق.
  Widget _ornament(Tok tok) {
    Widget line() => Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [tok.gold.withValues(alpha: 0), tok.gold.withValues(alpha: 0.45)]),
            ),
          ),
        );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: 0.785,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(border: Border.all(color: tok.gold.withValues(alpha: 0.7), width: 1.2)),
            ),
          ),
        ),
        line(),
      ],
    );
  }

  /// رف فاضي — بيتكسر لما يتحط فيه منتج.
  Widget _shelf(Tok tok) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 34),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tok.hair),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: tok.greenSoft, shape: BoxShape.circle, border: Border.all(color: tok.green.withValues(alpha: 0.35))),
            child: Center(child: WIcon(WGlyph.gift, size: 24, color: tok.green, stroke: 1.6)),
          ),
          const SizedBox(height: 14),
          Text('لسه مفيش حاجة هنا', style: wt(13, color: tok.text, w: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            'المتجر فاضي دلوقتي، وأول ما ينزل فيه حاجة هتلاقيها في المكان ده.',
            textAlign: TextAlign.center,
            style: wt(11.5, color: tok.muted, h: 1.7),
          ),
        ],
      ),
    );
  }
}
