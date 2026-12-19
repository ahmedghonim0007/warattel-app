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
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            final m = items[i] is Map ? items[i] as Map : {};
                            final author = m['author'] is Map ? m['author'] as Map : {};
                            return GestureDetector(
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  backgroundColor: Colors.black,
                                  body: ReelCard(post: Map<String, dynamic>.from(m), app: widget.app, active: true),
                                ),
                              )),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: tk.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: tk.hair),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        width: 56,
                                        height: 76,
                                        child: _thumb(m, tk),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            ((m['title'] ?? '').toString().trim().isEmpty ? 'فيديو' : m['title']).toString(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: t(13.5, w: FontWeight.w600, h: 1.35),
                                          ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              _miniAvatar(author, tk),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  (author['name'] ?? '').toString().isEmpty
                                                      ? '@' + (author['handle'] ?? '').toString()
                                                      : (author['name'] ?? '').toString(),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: t(11.5, color: tk.muted),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              WIcon(WGlyph.play, size: 11, color: tk.muted, filled: true),
                                              const SizedBox(width: 4),
                                              Text(arShort((m['views'] ?? m['likes'] ?? 0) as num), style: t(10.5, color: tk.muted)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_left, size: 18, color: tk.muted),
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
