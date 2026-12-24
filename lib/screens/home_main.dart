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
                    decoration: glass(t, radius: 17),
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
            const SizedBox(height: 22),
            _sectionHead(t, 'أحدث الريلز', () => onGo(1)),
            const SizedBox(height: 10),
            _reelsStrip(t),
            const SizedBox(height: 22),
            _sectionHead(t, 'مواهب مقترحة', () => onGo(3)),
            const SizedBox(height: 10),
            _talentsStrip(t),
            const SizedBox(height: 18),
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
          decoration: glass(t, radius: 18),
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

  Widget _sectionHead(Tok t, String title, VoidCallback onAll) {
    return Row(
      children: [
        Container(width: 3, height: 13, decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 7),
        Text(title, style: wt(13, color: t.text, w: FontWeight.w700, h: 1.2)),
        const Spacer(),
        GestureDetector(
          onTap: onAll,
          behavior: HitTestBehavior.opaque,
          child: Text('شوف الكل', style: wt(10.5, color: t.muted, w: FontWeight.w500, h: 1.2)),
        ),
      ],
    );
  }

  Widget _reelsStrip(Tok t) {
    final posts = app.posts;
    if (posts.isEmpty) {
      return _emptyBox(t, 'لسه مفيش مقاطع — أول مقطع ينزل هيظهر هنا');
    }
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: posts.length > 12 ? 12 : posts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final p = posts[i] as Map;
          final author = (p['author'] is Map) ? p['author'] as Map : const {};
          final thumb = (p['thumb'] ?? '').toString();
          return GestureDetector(
            onTap: () => onGo(1),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 116,
              decoration: glass(t, radius: 14),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: thumb.isEmpty
                        ? ColoredBox(color: t.surface2)
                        : Image.network(thumb, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => ColoredBox(color: t.surface2)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(7, 6, 7, 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (p['title'] ?? '').toString().isEmpty ? 'تلاوة' : p['title'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: wt(10, color: t.text, w: FontWeight.w600, h: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (author['name'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: wt(8.5, color: t.muted, w: FontWeight.w500, h: 1.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _talentsStrip(Tok t) {
    final seen = <String>{};
    final people = <Map>[];
    for (final raw in app.posts) {
      final p = raw as Map;
      final a = (p['author'] is Map) ? p['author'] as Map : null;
      if (a == null) continue;
      final id = (a['id'] ?? a['handle'] ?? '').toString();
      if (id.isEmpty || seen.contains(id)) continue;
      seen.add(id);
      people.add(a);
      if (people.length >= 10) break;
    }
    if (people.isEmpty) {
      return _emptyBox(t, 'المواهب هتظهر هنا أول ما ينزل أول مقطع');
    }
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: people.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final a = people[i];
          final photo = (a['photo'] ?? a['avatar'] ?? '').toString();
          return GestureDetector(
            onTap: () => onGo(3),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 78,
              decoration: glass(t, radius: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: t.surface2),
                    clipBehavior: Clip.antiAlias,
                    child: photo.isEmpty
                        ? Center(child: Wic(Ics.person, size: 20, color: t.muted))
                        : Image.network(photo, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(child: Wic(Ics.person, size: 20, color: t.muted))),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      (a['name'] ?? '').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: wt(9, color: t.text, w: FontWeight.w600, h: 1.2),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _emptyBox(Tok t, String text) {
    return Container(
      height: 92,
      alignment: Alignment.center,
      decoration: glass(t, radius: 14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(text, textAlign: TextAlign.center, style: wt(10.5, color: t.muted, w: FontWeight.w500, h: 1.4)),
      ),
    );
  }
}
