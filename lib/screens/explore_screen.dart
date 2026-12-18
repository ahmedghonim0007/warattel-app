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
  final _q = TextEditingController();
  List<dynamic> _posts = [];
  List<dynamic> _users = [];
  bool _busy = false;
  bool _searched = false;
  String? _err;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final q = _q.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final res = await Api.search(q, userId: widget.app.uid);
      final p = res['posts'];
      final u = res['users'];
      setState(() {
        _posts = p is List ? p : [];
        _users = u is List ? u : [];
        _searched = true;
      });
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const GoldText('استكشف', size: 24),
                  const Spacer(),
                  Icon(Icons.tune_rounded, size: 19, color: C.gold.withValues(alpha: 0.8)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _q,
                onSubmitted: (_) => _run(),
                style: taj(14, color: C.cream),
                decoration: InputDecoration(
                  hintText: 'دوّر على موهبة أو مقطع أو هاشتاج',
                  hintStyle: taj(13, color: C.muted),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: C.gold),
                  suffixIcon: _busy
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: C.gold)),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: C.gold.withValues(alpha: 0.25)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: C.gold.withValues(alpha: 0.7)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_err != null) {
      return Center(child: Text(_err!, style: taj(12.5, color: C.muted)));
    }
    if (!_searched) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 90),
        child: Column(
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Color(0xFF14483A), Color(0xFF08201A)]),
                border: Border.all(color: C.gold.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.travel_explore_rounded, size: 34, color: C.goldLite),
            ),
            const SizedBox(height: 18),
            Text('اكتشف مواهب جديدة', style: amiri(22)),
            const SizedBox(height: 8),
            Text(
              'ابحث باسم القارئ أو بنوع المقطع: تلاوة، ابتهال، أذان.',
              textAlign: TextAlign.center,
              style: taj(12.5, color: C.muted, h: 1.7),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: ['تلاوة', 'ابتهال', 'أذان', 'قرآن', 'مقام'].map((t) {
                return GestureDetector(
                  onTap: () {
                    _q.text = t;
                    _run();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: C.gold.withValues(alpha: 0.35)),
                      color: C.gold.withValues(alpha: 0.06),
                    ),
                    child: Text(t, style: taj(12.5, color: C.goldLite)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }
    if (_posts.isEmpty && _users.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: C.muted.withValues(alpha: 0.7)),
            const SizedBox(height: 12),
            Text('مفيش نتايج للبحث ده', style: taj(13, color: C.muted)),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      children: [
        if (_users.isNotEmpty) ...[
          Text('المواهب', style: taj(13, color: C.goldLite, w: FontWeight.w700)),
          const SizedBox(height: 8),
          ..._users.map((u) {
            final m = u is Map ? u : {};
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.gold.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: C.gold.withValues(alpha: 0.6)),
                      color: C.emerald2,
                    ),
                    child: Center(child: Text(firstLetter((m['name'] ?? 'و').toString()), style: amiri(16, color: C.goldLite))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((m['name'] ?? '').toString(), style: taj(13, w: FontWeight.w700)),
                        Text('@' + (m['handle'] ?? '').toString(), style: taj(11, color: C.muted)),
                      ],
                    ),
                  ),
                  Text(arCount((m['followers'] ?? 0) as num) + ' متابع', style: taj(10.5, color: C.muted)),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
        ],
        if (_posts.isNotEmpty) ...[
          Text('المقاطع', style: taj(13, color: C.goldLite, w: FontWeight.w700)),
          const SizedBox(height: 8),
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
          }),
        ],
      ],
    );
  }
}
