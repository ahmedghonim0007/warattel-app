import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import 'person_page.dart';
import '../ui/ic.dart';

String firstLetterOf(String s) => s.trim().isEmpty ? 'و' : String.fromCharCode(s.trim().runes.first);

/// شيت التعليقات — بيطلع من تحت زي تيك توك، الفيديو بيفضل باين وراه.
Future<void> showCommentsSheet(BuildContext context, AppState app, Map post, Tok tok) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (_) => CommentsSheet(app: app, post: post, tok: tok),
  );
}

class CommentsSheet extends StatefulWidget {
  final AppState app;
  final Map post;
  final Tok tok;
  /// للاختبارات فقط
  final List<dynamic>? debugItems;
  const CommentsSheet({super.key, required this.app, required this.post, required this.tok, this.debugItems});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _text = TextEditingController();
  List<dynamic>? _items;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final d = widget.debugItems;
    if (d != null) {
      _items = d;
      return;
    }
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await widget.app.comments(widget.post);
      if (mounted) setState(() => _items = list);
    } catch (_) {
      if (mounted) setState(() => _items = []);
    }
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
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final up = inset > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: DraggableScrollableSheet(
      initialChildSize: up ? 0.82 : 0.55,
      minChildSize: 0.42,
      maxChildSize: up ? 0.95 : 0.92,
      expand: false,
      builder: (ctx, controller) => Container(
        decoration: BoxDecoration(
          color: tok.isDark ? const Color(0xFF121614) : tok.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: tok.line2)),
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(ctx).maybePop(),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: tok.dim.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: Row(
                children: [
                  Text('التعليقات', style: wt(13.5, color: tok.text, w: FontWeight.w600)),
                  const SizedBox(width: 6),
                  Text('${items?.length ?? 0}', style: wt(11.5, color: tok.muted)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(ctx).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Wic(Ics.close, size: 16, color: tok.muted, stroke: 2.0),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: tok.hair),
            Expanded(child: _list(items, controller, tok)),
            _input(tok),
          ],
        ),
      ),
      ),
    );
  }

  Widget _list(List<dynamic>? items, ScrollController controller, Tok tok) {
    if (items == null) {
      return Center(
        child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted)),
      );
    }
    if (items.isEmpty) {
      return ListView(
        controller: controller,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Column(
              children: [
                Wic(Ics.comment, size: 30, color: tok.dim),
                const SizedBox(height: 12),
                Text('لسه مفيش تعليقات', style: wt(13.5, color: tok.text, w: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('كون أول واحد يعلّق على المقطع', style: wt(12, color: tok.muted)),
              ],
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (ctx, i) {
        final c = items[i];
        final author = (c is Map && c['author'] is Map) ? c['author'] as Map : const {};
        final name = (author['name'] ?? 'مستخدم').toString();
        final avatar = (author['avatar'] ?? '').toString();
        final url = avatar.isEmpty ? '' : (avatar.startsWith('http') ? avatar : 'https://warattel.ahmedghonim0007.workers.dev' + avatar);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openPerson(author),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
                clipBehavior: Clip.antiAlias,
                child: url.isEmpty
                    ? Center(child: Text(firstLetterOf(name), style: wt(13, color: tok.text)))
                    : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(firstLetterOf(name), style: wt(13, color: tok.text)))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: wt(12, color: tok.muted, w: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(
                      (c is Map ? (c['text'] ?? '') : '').toString(),
                      style: wt(12.5, color: tok.text, h: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _input(Tok tok) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(color: tok.bg, border: Border(top: BorderSide(color: tok.hair))),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: tok.surface2,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: tok.hair),
              ),
              child: TextField(
                controller: _text,
                style: wt(12.5, color: tok.text),
                cursorColor: tok.green,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'أضف تعليقاً...',
                  hintStyle: wt(12, color: tok.dim),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _busy ? null : _send,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(20)),
              child: Center(child: Wic(Ics.share, size: 17, color: const Color(0xFF04150F))),
            ),
          ),
        ],
      ),
    );
  }
}
