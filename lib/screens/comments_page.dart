import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'person_page.dart';
import '../design/icons.dart';

String firstLetterOf(String s) => s.trim().isEmpty ? 'و' : String.fromCharCode(s.trim().runes.first);

/// قائمة التعليقات — صفحة كاملة، وكل صف بيفتح صفحة صاحبه.
class CommentsPage extends StatefulWidget {
  final AppState app;
  final Map post;
  final Tok tok;
  const CommentsPage({super.key, required this.app, required this.post, required this.tok});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final _text = TextEditingController();
  List<dynamic>? _items;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.app.comments(widget.post);
      if (mounted) setState(() => _items = list);
    } catch (_) {
      if (mounted) setState(() => _items = []);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final v = _text.text.trim();
    if (v.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.app.addComment(widget.post, v);
      _text.clear();
      await _load();
    } catch (_) {}
    if (mounted) setState(() => _busy = false);
  }

  void _openPerson(Map author) {
    final handle = (author['handle'] ?? '').toString();
    if (handle.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: widget.tok),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.tok;
    final items = _items;
    return Scaffold(
      backgroundColor: tok.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                  ),
                  const Spacer(),
                  Text('التعليقات', style: wt(13, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(width: 5),
                  Text('(${items?.length ?? 0})', style: wt(10, color: tok.muted)),
                ],
              ),
            ),
            Expanded(
              child: items == null
                  ? Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted)))
                  : items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: EmptyState(
                            tok: tok,
                            icon: WGlyph.comment,
                            title: 'لسه مفيش تعليقات',
                            subtitle: 'كن أول واحد يعلّق على الفيديو',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => Divider(color: tok.hair, height: 18),
                          itemBuilder: (ctx, i) {
                            final c = items[i];
                            final author = (c is Map && c['author'] is Map) ? c['author'] as Map : {};
                            final name = (author['name'] ?? 'مستخدم').toString();
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _openPerson(author),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: tok.surface2,
                                      border: Border.all(color: tok.hair),
                                    ),
                                    child: Center(child: Text(firstLetterOf(name), style: wt(12, color: tok.text))),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(name, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                                        const SizedBox(height: 3),
                                        Text(
                                          (c is Map ? (c['text'] ?? '') : '').toString(),
                                          style: wt(10.5, color: tok.text.withValues(alpha: 0.85), h: 1.6),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(color: tok.bg, border: Border(top: BorderSide(color: tok.hair))),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: tok.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: tok.hair),
                      ),
                      child: TextField(
                        controller: _text,
                        style: wt(10.5, color: tok.text),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'أضف تعليقاً...',
                          hintStyle: wt(10, color: tok.muted),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _busy ? null : _send,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tok.green,
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: WIcon(WGlyph.send, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
