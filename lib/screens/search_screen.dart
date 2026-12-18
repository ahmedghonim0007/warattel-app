import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../widgets/reel_card.dart';
import 'person_page.dart';
import '../design/icons.dart';

/// البحث — بنفس لغة التصميم.
class SearchScreen extends StatefulWidget {
  final AppState app;
  final String initialQuery;
  final Tok? tok;
  const SearchScreen({super.key, required this.app, this.initialQuery = '', this.tok});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  List<dynamic> _posts = [];
  List<dynamic> _users = [];
  bool _busy = false;
  bool _done = false;
  int _filter = 0;

  Tok get tok => widget.tok ?? tokFor(widget.app.theme, platform: Theme.of(context).brightness);

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      _q.text = widget.initialQuery;
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final q = _q.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _done = false;
    });
    try {
      final res = await Api.search(q, userId: widget.app.uid);
      final p = res['posts'];
      final u = res['users'];
      if (!mounted) return;
      setState(() {
        _posts = p is List ? p : [];
        _users = u is List ? u : [];
        _done = true;
      });
    } catch (_) {
      if (mounted) setState(() => _done = true);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _openPerson(String handle) {
    if (handle.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: tok),
    ));
  }

  void _openPost(Map post) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        body: ReelCard(post: Map<String, dynamic>.from(post), app: widget.app, active: true, tok: tok),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = tok;
    final showUsers = _filter != 1;
    final showPosts = _filter != 2;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: t.text, mirror: true),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: t.hair),
                      ),
                      child: Row(
                        children: [
                          WIcon(WGlyph.search, size: 15, color: t.muted),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: _q,
                              focusNode: _focus,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _run(),
                              style: wt(10.5, color: t.text),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'ابحث عن موهبة أو فيديو...',
                                hintStyle: wt(10, color: t.muted),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    GestureDetector(
                      onTap: () => setState(() => _filter = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: i == _filter ? t.green : t.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: i == _filter ? t.green : t.hair),
                        ),
                        child: Text(
                          ['الكل', 'فيديوهات', 'مواهب'][i],
                          style: wt(9.5, color: i == _filter ? Colors.white : t.muted, w: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _busy
                  ? Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: t.muted)))
                  : !_done
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                            child: EmptyState(
                              tok: t,
                              icon: WGlyph.search,
                              title: 'ابحث عن موهبة أو فيديو',
                              subtitle: 'اكتب اسم الموهبة أو كلمة من العنوان',
                            ),
                          ),
                        )
                      : (_users.isEmpty && _posts.isEmpty)
                          ? Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                                child: EmptyState(
                                  tok: t,
                                  icon: WGlyph.search,
                                  title: 'مفيش نتائج',
                                  subtitle: 'جرّب كلمة تانية',
                                ),
                              ),
                            )
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              children: [
                                if (showUsers && _users.isNotEmpty) ...[
                                  Text('المواهب', style: wt(11.5, color: t.text, w: FontWeight.w700)),
                                  const SizedBox(height: 8),
                                  ..._users.map((u) {
                                    final m = u is Map ? u : const {};
                                    final name = (m['name'] ?? 'موهبة').toString();
                                    final handle = (m['handle'] ?? '').toString();
                                    final followers = (m['followers'] ?? 0) as num;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 7),
                                      child: GestureDetector(
                                        onTap: () => _openPerson(handle),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(9),
                                            border: Border.all(color: t.hair),
                                          ),
                                          child: Row(
                                            children: [
                                              WIcon(WGlyph.chevronLeft, size: 15, color: t.muted),
                                              const Spacer(),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(name, style: wt(10.5, color: t.text, w: FontWeight.w700)),
                                                  Text(
                                                    '\u200F@$handle · ${arCount(followers)} متابع',
                                                    style: wt(8.5, color: t.muted),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(width: 8),
                                              IconSquare(icon: WGlyph.person, tok: t, size: 30),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 8),
                                ],
                                if (showPosts && _posts.isNotEmpty) ...[
                                  Text('الفيديوهات', style: wt(11.5, color: t.text, w: FontWeight.w700)),
                                  const SizedBox(height: 8),
                                  ..._posts.map((p) {
                                    final m = p is Map ? p : const {};
                                    final title = (m['title'] ?? '').toString();
                                    final thumb = (m['thumb'] ?? '').toString();
                                    final likes = (m['likes'] ?? 0) as num;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 7),
                                      child: GestureDetector(
                                        onTap: () => _openPost(m),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(9),
                                            border: Border.all(color: t.hair),
                                          ),
                                          child: Row(
                                            children: [
                                              WIcon(WGlyph.chevronLeft, size: 15, color: t.muted),
                                              const Spacer(),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      title.isEmpty ? 'فيديو' : title,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: wt(10.5, color: t.text, w: FontWeight.w700),
                                                    ),
                                                    Text('${arCount(likes)} إعجاب', style: wt(8.5, color: t.muted)),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(6),
                                                child: SizedBox(
                                                  width: 40,
                                                  height: 40,
                                                  child: thumb.isEmpty
                                                      ? PhotoStandIn(tok: t, seed: 0.4)
                                                      : Image.network(
                                                          kBase + thumb,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (_, __, ___) => PhotoStandIn(tok: t, seed: 0.4),
                                                        ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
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
}
