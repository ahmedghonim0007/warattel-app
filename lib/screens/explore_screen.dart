import 'package:flutter/material.dart';

import '../api.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';

class ExploreScreen extends StatefulWidget {
  final AppState app;
  const ExploreScreen({super.key, required this.app});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<dynamic> _posts = [];
  List<dynamic> _users = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await Api.search('تلاوة', userId: widget.app.uid);
      final p = res['posts'];
      final u = res['users'];
      setState(() {
        _posts = p is List ? p : [];
        _users = u is List ? u : [];
      });
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Text('استكشاف', style: t(22, w: FontWeight.w600)),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.muted)))
                  : _posts.isEmpty && _users.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(32, 0, 32, 90),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.explore_outlined, size: 34, color: C.muted.withValues(alpha: 0.8)),
                                const SizedBox(height: 16),
                                Text('لسه مفيش حاجة هنا', style: t(16, w: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text(
                                  'أول ما المواهب تنزل فيديوهات هتلاقيها في الصفحة دي.',
                                  textAlign: TextAlign.center,
                                  style: t(12.5, color: C.muted, h: 1.7),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
                          children: [
                            if (_users.isNotEmpty) ...[
                              const SectionLabel('المواهب'),
                              const SizedBox(height: 10),
                              ..._users.map((u) {
                                final m = u is Map ? u : {};
                                return _row(
                                  title: (m['name'] ?? '').toString(),
                                  sub: '@' + (m['handle'] ?? '').toString(),
                                  trailing: arCount((m['followers'] ?? 0) as num) + ' متابع',
                                  initial: firstLetter((m['name'] ?? 'و').toString()),
                                );
                              }),
                              const SizedBox(height: 18),
                            ],
                            if (_posts.isNotEmpty) ...[
                              const SectionLabel('فيديوهات'),
                              const SizedBox(height: 10),
                              ..._posts.map((p) {
                                final m = p is Map ? p : {};
                                final author = m['author'] is Map ? m['author'] as Map : {};
                                return GestureDetector(
                                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => Scaffold(
                                      backgroundColor: Colors.black,
                                      body: ReelCard(post: Map<String, dynamic>.from(m), app: widget.app, active: true),
                                    ),
                                  )),
                                  child: _row(
                                    title: (m['title'] ?? '').toString(),
                                    sub: '@' + (author['handle'] ?? '').toString(),
                                    trailing: arCount((m['likes'] ?? 0) as num),
                                    initial: null,
                                    play: true,
                                  ),
                                );
                              }),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({required String title, required String sub, required String trailing, String? initial, bool play = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.hair),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(play ? 10 : 20),
              color: C.surface2,
              border: Border.all(color: C.hair),
            ),
            child: play
                ? const Icon(Icons.play_arrow_rounded, size: 20, color: C.text)
                : Center(child: Text(initial ?? '', style: t(15, w: FontWeight.w600))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t(13.5, w: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(sub, style: t(11.5, color: C.muted)),
              ],
            ),
          ),
          Text(trailing, style: t(11, color: C.muted)),
        ],
      ),
    );
  }
}
