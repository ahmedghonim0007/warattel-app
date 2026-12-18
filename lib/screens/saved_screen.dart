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
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: tk.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: tk.hair),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: tk.surface2,
                                        border: Border.all(color: tk.hair),
                                      ),
                                      child: WIcon(WGlyph.play, size: 20, color: tk.text, filled: true),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: t(13.5, w: FontWeight.w500)),
                                          const SizedBox(height: 2),
                                          Text('@' + (author['handle'] ?? '').toString(), style: t(11.5, color: tk.muted)),
                                        ],
                                      ),
                                    ),
                                    Text(arCount((m['likes'] ?? 0) as num), style: t(11, color: tk.muted)),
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
