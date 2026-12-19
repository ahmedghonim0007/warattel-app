import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';
import '../design/icons.dart';

class SavedScreen extends StatefulWidget {
  final AppState app;
  const SavedScreen({super.key, required this.app});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<dynamic>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await Api.saved(userId: widget.app.uid);
      if (mounted) setState(() => _items = list);
    } catch (_) {
      if (mounted) setState(() => _items = []);
    }
  }

  Widget _thumb(Map m, Tok tk) {
    final t = (m['thumb'] ?? '').toString();
    final url = t.isEmpty ? '' : (t.startsWith('http') ? t : kBase + t);
    if (url.isEmpty) {
      return ColoredBox(color: tk.surface2, child: Center(child: WIcon(WGlyph.play, size: 20, color: tk.muted)));
    }
    return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: tk.surface2));
  }

  Widget _miniAvatar(Map a, Tok tk) {
    final av = (a['avatar'] ?? '').toString();
    final url = av.isEmpty ? '' : (av.startsWith('http') ? av : kBase + av);
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tk.surface2),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? Center(child: Text(((a['name'] ?? 'و').toString().trim().isEmpty ? 'و' : (a['name'] ?? 'و').toString().substring(0, 1)), style: t(8, color: tk.text)))
          : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: tk.surface2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tk = tokFor(widget.app.theme, platform: Theme.of(context).brightness);
    final items = _items;
    return Container(
      color: tk.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Row(
                children: [
                  Text('المحفوظات', style: t(22, w: FontWeight.w600)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _load,
                    child: WIcon(WGlyph.refresh, size: 19, color: tk.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items == null
                  ? Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: tk.muted)))
                  : items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(32, 0, 32, 90),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                WIcon(WGlyph.bookmark, size: 34, color: tk.muted.withValues(alpha: 0.8)),
                                const SizedBox(height: 16),
                                Text('مفيش فيديوهات محفوظة', style: t(16, w: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text(
                                  'اضغط علامة الحفظ في أي فيديو عشان تلاقيه هنا.',
                                  textAlign: TextAlign.center,
                                  style: t(12.5, color: tk.muted, h: 1.7),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 4,
                            mainAxisSpacing: 4,
                            childAspectRatio: 1,
                          ),
                          itemCount: items.length,
                          itemBuilder: (ctx, i) {
                            final m = items[i] is Map ? items[i] as Map : {};
                            return GestureDetector(
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  backgroundColor: Colors.black,
                                  body: ReelCard(post: Map<String, dynamic>.from(m), app: widget.app, active: true),
                                ),
                              )),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _thumb(m, tk),
                                    const DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          stops: [0, 0.45],
                                          colors: [Color(0x9E000000), Color(0x00000000)],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 5,
                                      right: 6,
                                      child: Row(
                                        children: [
                                          WIcon(WGlyph.play, size: 9, color: Colors.white, filled: true),
                                          const SizedBox(width: 3),
                                          Text(
                                            arShort((m['views'] ?? m['likes'] ?? 0) as num),
                                            style: t(10, color: Colors.white, w: FontWeight.w600, h: 1.1),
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
            ),
          ],
        ),
      ),
    );
  }
}
