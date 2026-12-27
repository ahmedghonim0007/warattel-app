import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'search_screen.dart';
import '../design/icons.dart';

/// استكشاف — تصميم الموك أب: مربعين كبيرين وقوائم مقترحة.
class ExploreScreen extends StatelessWidget {
  final AppState app;
  final Tok tok;
  const ExploreScreen({super.key, required this.app, this.tok = tokGreen});

  static const _lists = <(String, WGlyph)>[
    ('تلاوة قرآن', WGlyph.book),
    ('إنشاد ديني', WGlyph.music),
    ('ابتهالات', WGlyph.star),
    ('أذان', WGlyph.bell),
    ('مقامات', WGlyph.music),
  ];

  void _search(BuildContext context, String q) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen(app: app, initialQuery: q)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  Wordmark(tok: tok, size: 18),
                  const Spacer(),
                  WIcon(WGlyph.bell, size: 18, color: tok.text),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                children: [
                  GestureDetector(
                    onTap: () => _search(context, ''),
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: tok.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Row(
                        children: [
                          WIcon(WGlyph.search, size: 15, color: tok.muted),
                          const SizedBox(width: 6),
                          Text('ابحث عن موهبة أو فيديو...', style: wt(10, color: tok.muted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _search(context, ''),
                          child: Container(
                            height: 96,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: [tok.green, Color.lerp(tok.green, Colors.black, 0.35)!],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(color: tok.green.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 6)),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                WStar(size: 14, color: Colors.white.withValues(alpha: 0.9)),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('مواهب', style: wt(12.5, color: Colors.white, w: FontWeight.w700)),
                                    Text('دينية', style: wt(9.5, color: Colors.white.withValues(alpha: 0.85))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _search(context, ''),
                          child: Container(
                            height: 96,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: tok.surface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: tok.gold.withValues(alpha: 0.28)),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 12, offset: const Offset(0, 5)),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                WIcon(WGlyph.play, size: 16, color: tok.gold, filled: true),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('فيديوهات', style: wt(12.5, color: tok.text, w: FontWeight.w700)),
                                    Text('دينية', style: wt(9.5, color: tok.muted)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('قوائم مقترحة', style: wt(12, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ..._lists.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () => _search(context, e.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                            decoration: BoxDecoration(
                              color: tok.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: tok.hair),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Row(
                              children: [
                                WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                                const Spacer(),
                                Text(e.$1, style: wt(11, color: tok.text, w: FontWeight.w500)),
                                const SizedBox(width: 8),
                                IconSquare(icon: e.$2, tok: tok, size: 28),
                              ],
                            ),
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
