import 'package:flutter/material.dart';

import '../api.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';

class SavedScreen extends StatefulWidget {
  final AppState app;
  const SavedScreen({super.key, required this.app});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<dynamic>? _items;
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _err = null);
    try {
      final list = await Api.saved(userId: widget.app.uid);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) {
        setState(() {
          _items = [];
          _err = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Container(
      decoration: const BoxDecoration(gradient: kBgGrad),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  const GoldText('المحفوظات', size: 24),
                  const Spacer(),
                  GestureDetector(
                    onTap: _load,
                    child: Icon(Icons.refresh_rounded, size: 20, color: C.gold.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items == null
                  ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: C.gold)))
                  : items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(30, 0, 30, 80),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const RadialGradient(colors: [Color(0xFF14483A), Color(0xFF08201A)]),
                                    border: Border.all(color: C.gold.withValues(alpha: 0.3)),
                                  ),
                                  child: const Icon(Icons.bookmark_border_rounded, size: 34, color: C.goldLite),
                                ),
                                const SizedBox(height: 18),
                                Text('مفيش مقاطع محفوظة', style: amiri(22)),
                                const SizedBox(height: 8),
                                Text(
                                  _err ?? 'اضغط على علامة الحفظ في أي مقطع عشان تلاقيه هنا.',
                                  textAlign: TextAlign.center,
                                  style: taj(12.5, color: C.muted, h: 1.7),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          itemCount: items.length,
                          itemBuilder: (ctx, i) {
                            final p = items[i];
                            final m = p is Map ? p : {};
                            final author = m['author'] is Map ? m['author'] as Map : {};
                            return GestureDetector(
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  backgroundColor: Colors.black,
                                  body: ReelCard(post: Map<String, dynamic>.from(m), app: widget.app, active: true),
                                ),
                              )),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: C.gold.withValues(alpha: 0.16)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(colors: [Color(0xFF1B5C49), Color(0xFF0B3226)]),
                                        border: Border.all(color: C.gold.withValues(alpha: 0.3)),
                                      ),
                                      child: const Icon(Icons.play_arrow_rounded, color: C.goldLite),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: taj(13, w: FontWeight.w700)),
                                          const SizedBox(height: 3),
                                          Text('@' + (author['handle'] ?? '').toString(), style: taj(11, color: C.muted)),
                                        ],
                                      ),
                                    ),
                                    Text(arCount((m['likes'] ?? 0) as num), style: taj(11, color: C.goldLite)),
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
