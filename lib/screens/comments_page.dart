import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../util.dart';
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
  Map? _replyTo;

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
    final target = _replyTo;
    setState(() => _busy = true);
    try {
      if (target == null) {
        await widget.app.addComment(widget.post, v);
      } else {
        await widget.app.replyToComment(widget.post, (target['id'] ?? '').toString(), v);
      }
      _text.clear();
      if (mounted) setState(() => _replyTo = null);
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مبعتهوش، جرّب تاني')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    // بتفتح على نص الشاشة دايماً، والكيبورد لما يفتح الشيت بيرتفع معاه
    const startSize = 0.52;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: DraggableScrollableSheet(
        initialChildSize: startSize,
        minChildSize: 0.45,
        maxChildSize: 0.92,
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
              if (_replyTo != null) _replyBar(tok),
              _input(tok),
            ],
          ),
        ),
      ),
    );
  }

  Widget _replyBar(Tok tok) {
    final a = (_replyTo!['author'] is Map) ? _replyTo!['author'] as Map : const {};
    final name = (a['name'] ?? 'مستخدم').toString();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
      color: tok.surface2,
      child: Row(
        children: [
          Expanded(
            child: Text('بترد على $name', style: wt(11, color: tok.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          GestureDetector(
            onTap: () => setState(() => _replyTo = null),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Wic(Ics.close, size: 14, color: tok.muted, stroke: 2.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(Map author, Tok tok, double size) {
    final name = (author['name'] ?? 'مستخدم').toString();
    final avatar = (author['avatar'] ?? '').toString();
    final url = avatar.isEmpty ? '' : (avatar.startsWith('http') ? avatar : kBase + avatar);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? Center(child: Text(firstLetterOf(name), style: wt(size * 0.42, color: tok.text)))
          : Image.network(url, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(child: Text(firstLetterOf(name), style: wt(size * 0.42, color: tok.text)))),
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
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (ctx, i) => _comment(items[i], tok),
    );
  }

  Widget _comment(dynamic c, Tok tok) {
    final author = (c is Map && c['author'] is Map) ? c['author'] as Map : const {};
    final name = (author['name'] ?? 'مستخدم').toString();
    final text = (c is Map ? (c['text'] ?? '') : '').toString();
    final isOwner = c is Map && c['isOwner'] == true;
    final liked = c is Map && c['liked'] == true;
    final likes = (c is Map ? (c['likes'] ?? 0) : 0) as num;
    final ownerLiked = c is Map && c['ownerLiked'] == true;
    final ownerAvatar = (c is Map ? (c['ownerAvatar'] ?? '') : '').toString();
    final replies = (c is Map && c['replies'] is List) ? c['replies'] as List : const [];

    final canDelete = _isPostOwner;
    return GestureDetector(
      onLongPress: canDelete && c is Map ? () => _confirmDeleteComment(c) : null,
      behavior: HitTestBehavior.opaque,
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(onTap: () => _openPerson(author), child: _avatar(author, tok, 32)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(name, style: wt(12, color: tok.muted, w: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (isOwner) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: tok.green.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(5)),
                      child: Text('صاحب المنشور', style: wt(8.5, color: tok.green, w: FontWeight.w600, h: 1.1)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(text, style: wt(12.5, color: tok.text, h: 1.6)),
              const SizedBox(height: 4),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _replyTo = c is Map ? c : null),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text('رد', style: wt(12, color: tok.muted, w: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () async {
                      if (c is! Map) return;
                      try {
                        await widget.app.likeComment(widget.post, (c['id'] ?? '').toString());
                        await _load();
                      } catch (_) {}
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        children: [
                          Wic(liked ? Ics.heartFill : Ics.heart, size: 18, color: liked ? const Color(0xFFFE2C55) : tok.muted),
                          if (likes > 0) ...[
                            const SizedBox(width: 5),
                            Text(arShort(likes), style: wt(11, color: tok.muted, h: 1.1)),
                          ],
                          if (ownerLiked) ...[
                            const SizedBox(width: 6),
                            _avatar({'name': 'صاحب الفيديو', 'avatar': ownerAvatar}, tok, 16),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _reportComment(c),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      child: Text('إبلاغ', style: wt(11.5, color: tok.dim)),
                    ),
                  ),
                ],
              ),
              if (replies.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final r in replies) _replyRow(r, tok),
              ],
            ],
          ),
        ),
      ],
      ),
    );
  }

  bool get _isPostOwner {
    final a = widget.post['author'];
    if (a is! Map) return false;
    final id = (a['id'] ?? '').toString();
    return id.isNotEmpty && id == widget.app.uid;
  }

  Future<void> _confirmDeleteComment(Map c) async {
    final tok = widget.tok;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Wic(Ics.close, size: 18, color: tok.danger),
              title: Text('حذف التعليق', style: wt(13, color: tok.danger, w: FontWeight.w600)),
              onTap: () => Navigator.of(ctx).pop(true),
            ),
            ListTile(
              title: Text('إلغاء', style: wt(13, color: tok.muted)),
              onTap: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await widget.app.deleteComment(widget.post, (c['id'] ?? '').toString());
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادر أحذف التعليق دلوقتي')));
      }
    }
  }

  Widget _replyRow(dynamic r, Tok tok) {
    final a = (r is Map && r['author'] is Map) ? r['author'] as Map : const {};
    final name = (a['name'] ?? 'مستخدم').toString();
    final isOwner = r is Map && r['isOwner'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(onTap: () => _openPerson(a), child: _avatar(a, tok, 22)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(name, style: wt(10.5, color: tok.muted, w: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    if (isOwner) ...[
                      const SizedBox(width: 5),
                      Text('· صاحب المنشور', style: wt(8.5, color: tok.green, w: FontWeight.w500)),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text((r is Map ? (r['text'] ?? '') : '').toString(), style: wt(11.5, color: tok.text, h: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _reportComment(dynamic c) {
    if (c is! Map) return;
    final tok = widget.tok;
    const reasons = ['سب وقذف', 'إساءة', 'محتوى غير لائق', 'أخرى'];
    String reason = reasons.first;
    final note = TextEditingController();
    List<int>? photo;
    bool busy = false;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('إبلاغ عن التعليق', style: wt(14, color: tok.text, w: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in reasons)
                        GestureDetector(
                          onTap: () => setSheet(() => reason = r),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: reason == r ? tok.green.withValues(alpha: 0.16) : tok.surface2,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: reason == r ? tok.green : tok.hair),
                            ),
                            child: Text(r, style: wt(11.5, color: reason == r ? tok.green : tok.text)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: note,
                    maxLines: 3,
                    maxLength: 300,
                    style: wt(12.5, color: tok.text),
                    decoration: InputDecoration(
                      hintText: 'اكتب تفاصيل الإبلاغ (اختياري)',
                      hintStyle: wt(11.5, color: tok.dim),
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                      if (x == null) return;
                      final bytes = await File(x.path).readAsBytes();
                      setSheet(() => photo = bytes);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: tok.surface2,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Wic(Ics.gallery, size: 16, color: tok.text),
                          const SizedBox(width: 8),
                          Text(photo == null ? 'إرفاق صورة (اختياري)' : 'تم إرفاق صورة', style: wt(11.5, color: tok.text)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: busy
                        ? null
                        : () async {
                            setSheet(() => busy = true);
                            try {
                              await Api.report(
                                widget.post['id'].toString(),
                                widget.app.uid,
                                reason,
                                note.text.trim(),
                                photo: photo,
                                commentId: (c['id'] ?? '').toString(),
                              );
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('سيتم مراجعة بلاغك خلال 48 ساعة')),
                                );
                              }
                            } catch (_) {
                              if (ctx.mounted) setSheet(() => busy = false);
                            }
                          },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(12)),
                      child: Center(
                        child: busy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('إرسال البلاغ', style: wt(12.5, color: Colors.white, w: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
                  hintText: _replyTo == null ? 'أضف تعليقاً...' : 'اكتب ردك...',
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
