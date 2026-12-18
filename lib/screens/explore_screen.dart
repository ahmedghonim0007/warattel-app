import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'search_screen.dart';

/// استكشاف — تصميم الموك أب: مربعين كبيرين وقوائم مقترحة.
class ExploreScreen extends StatelessWidget {
  final AppState app;
  final Tok tok;
  const ExploreScreen({super.key, required this.app, this.tok = tokGreen});

  static const _lists = <(String, IconData)>[
    ('تلاوة قرآن', Icons.menu_book_rounded),
    ('إنشاد ديني', Icons.music_note_rounded),
    ('ابتهالات', Icons.nightlight_round),
    ('أذان', Icons.campaign_rounded),
    ('مقامات', Icons.graphic_eq_rounded),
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
                  Icon(Icons.notifications_none_rounded, size: 18, color: tok.text),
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
                          Icon(Icons.search_rounded, size: 15, color: tok.muted),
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
                            height: 78,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(10)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const WStar(size: 14, color: Colors.white),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('مواهب', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
                                    Text('دينية', style: wt(9, color: Colors.white.withValues(alpha: 0.85))),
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
                            height: 78,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: tok.surface2,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: tok.hair),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(Icons.play_arrow_rounded, size: 16, color: tok.text),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('فيديوهات', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                                    Text('دينية', style: wt(9, color: tok.muted)),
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
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: tok.hair),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.chevron_left_rounded, size: 15, color: tok.muted),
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
