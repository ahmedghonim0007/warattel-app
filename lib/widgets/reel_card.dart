import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';

String firstLetter(String s) => s.trim().isEmpty ? 'و' : String.fromCharCode(s.trim().runes.first);

class ReelCard extends StatefulWidget {
  final Map<String, dynamic> post;
  final AppState app;
  final bool active;
  const ReelCard({super.key, required this.post, required this.app, required this.active});

  @override
  State<ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<ReelCard> {
  VideoPlayerController? _c;
  Timer? _tick;
  bool _ready = false;
  bool _paused = false;
  double _pos = 0;
  double _dur = 1;
  bool _viewed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final url = kBase + (widget.post['video'] ?? '').toString();
    final c = VideoPlayerController.networkUrl(Uri.parse(url));
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      if (!mounted) return;
      setState(() {
        _ready = true;
        _dur = c.value.duration.inMilliseconds.toDouble().clamp(1, double.infinity);
      });
      await c.play();
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted || _c == null) return;
        setState(() => _pos = _c!.value.position.inMilliseconds.toDouble());
      });
      if (!_viewed) {
        _viewed = true;
        widget.app.view(widget.post);
      }
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _c?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final c = _c;
    if (c == null) return;
    if (c.value.isPlaying) {
      c.pause();
      setState(() => _paused = true);
    } else {
      c.play();
      setState(() => _paused = false);
    }
  }

  Map get _author => (widget.post['author'] is Map) ? widget.post['author'] as Map : {};

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final title = (post['title'] ?? '').toString();
    final desc = (post['desc'] ?? '').toString();
    final tags = (post['tags'] is List) ? (post['tags'] as List) : const [];
    final handle = (_author['handle'] ?? '').toString();
    final name = (_author['name'] ?? '').toString();

    return GestureDetector(
      onTap: _togglePlay,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_ready && _c != null)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _c!.value.size.width,
                  height: _c!.value.size.height,
                  child: VideoPlayer(_c!),
                ),
              )
            else
              const Center(
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.muted)),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.72),
                    ],
                    stops: const [0, 0.3, 1],
                  ),
                ),
              ),
            ),
            if (_paused && _ready)
              Center(
                child: Icon(Icons.play_arrow_rounded, size: 56, color: Colors.white.withValues(alpha: 0.9)),
              ),
            Positioned(
              left: 18,
              right: 74,
              bottom: 26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '@' + (handle.isEmpty ? name : handle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t(14, w: FontWeight.w600),
                  ),
                  if (title.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: t(13.5, color: C.text.withValues(alpha: 0.92), h: 1.5)),
                  ],
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: t(12, color: C.muted)),
                  ],
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      tags.take(3).map((e) => '#' + e.toString()).join('  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t(11.5, color: C.goldSoft.withValues(alpha: 0.85)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _seekRow(),
                ],
              ),
            ),
            Positioned(right: 8, bottom: 96, child: _rail(post)),
          ],
        ),
      ),
    );
  }

  Widget _seekRow() {
    final ratio = _dur <= 0 ? 0.0 : (_pos / _dur).clamp(0.0, 1.0);
    final total = (_dur / 1000).round();
    final cur = (_pos / 1000).round();
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _seekTo((d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
              onHorizontalDragUpdate: (d) => _seekTo((d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
              child: SizedBox(
                height: 18,
                child: Center(
                  child: Stack(
                    children: [
                      Container(
                        height: 2,
                        width: box.maxWidth,
                        color: Colors.white.withValues(alpha: 0.24),
                      ),
                      Container(
                        height: 2,
                        width: box.maxWidth * ratio,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('${clock(cur)} / ${clock(total)}', style: t(10.5, color: Colors.white.withValues(alpha: 0.75))),
      ],
    );
  }

  void _seekTo(double ratio) {
    final c = _c;
    if (c == null) return;
    c.seekTo(Duration(milliseconds: (ratio * _dur).round()));
  }

  Widget _rail(Map post) {
    final liked = post['liked'] == true;
    final saved = post['saved'] == true;
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.2),
            color: C.surface2,
          ),
          child: Center(child: Text(firstLetter((_author['name'] ?? 'و').toString()), style: t(17, w: FontWeight.w600))),
        ),
        const SizedBox(height: 22),
        _act(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: liked ? C.goldSoft : Colors.white,
          label: arCount((post['likes'] ?? 0) as num),
          onTap: () => widget.app.toggleLike(post),
        ),
        _act(
          icon: Icons.mode_comment_outlined,
          color: Colors.white,
          label: arCount((post['comments'] ?? 0) as num),
          onTap: () => _openComments(post),
        ),
        _act(
          icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? C.goldSoft : Colors.white,
          label: arCount((post['shares'] ?? 0) as num),
          onTap: () => widget.app.toggleSave(post),
        ),
        _act(
          icon: Icons.reply_rounded,
          color: Colors.white,
          label: 'مشاركة',
          onTap: () => widget.app.share(post),
          flip: true,
        ),
      ],
    );
  }

  Widget _act({required IconData icon, required Color color, required String label, required VoidCallback onTap, bool flip = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Transform.scale(scaleX: flip ? -1 : 1, child: Icon(icon, size: 25, color: color)),
            const SizedBox(height: 4),
            Text(label, style: t(10, color: Colors.white.withValues(alpha: 0.9), w: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _openComments(Map post) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: C.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _CommentsSheet(app: widget.app, post: post),
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final AppState app;
  final Map post;
  const _CommentsSheet({required this.app, required this.post});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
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

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.58,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(width: 36, height: 3, decoration: BoxDecoration(color: C.hair, borderRadius: BorderRadius.circular(3))),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text('التعليقات', style: t(13.5, w: FontWeight.w600)),
            ),
            Expanded(
              child: items == null
                  ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.muted)))
                  : items.isEmpty
                      ? Center(child: Text('مفيش تعليقات لسه', style: t(12.5, color: C.muted)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          itemCount: items.length,
                          itemBuilder: (ctx, i) {
                            final c = items[i];
                            final author = (c is Map && c['author'] is Map) ? c['author'] as Map : {};
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.hair), color: C.surface2),
                                    child: Center(child: Text(firstLetter((author['name'] ?? 'و').toString()), style: t(12))),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text((author['name'] ?? 'مستخدم').toString(), style: t(12, w: FontWeight.w600)),
                                        const SizedBox(height: 2),
                                        Text((c is Map ? (c['text'] ?? '') : '').toString(), style: t(12.5, color: C.text.withValues(alpha: 0.85), h: 1.5)),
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.hair))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      style: t(13),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليق…',
                        hintStyle: t(12.5, color: C.muted),
                        filled: true,
                        fillColor: C.surface2,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _busy ? null : _send,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: C.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.hair)),
                      child: const Icon(Icons.send_rounded, size: 17, color: C.text),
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
