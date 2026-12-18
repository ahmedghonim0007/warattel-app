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
        final v = _c!.value;
        setState(() {
          _pos = v.position.inMilliseconds.toDouble();
        });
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

  void _seekTo(double ratio) {
    final c = _c;
    if (c == null) return;
    final ms = (ratio * _dur).round();
    c.seekTo(Duration(milliseconds: ms));
  }

  Map get _author => (widget.post['author'] is Map) ? widget.post['author'] as Map : {};

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final title = (post['title'] ?? '').toString();
    final desc = (post['desc'] ?? '').toString();
    final tags = (post['tags'] is List) ? (post['tags'] as List) : const [];
    final audio = (post['audio'] ?? '').toString();
    final handle = (_author['handle'] ?? '').toString();
    final name = (_author['name'] ?? '').toString();
    final verified = _author['verified'] == true;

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
              Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2, color: C.gold.withValues(alpha: 0.7)),
                ),
              ),
            // تظليل علوي وسفلي
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.88),
                    ],
                    stops: const [0, 0.28, 0.55, 1],
                  ),
                ),
              ),
            ),
            if (_paused && _ready)
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.4),
                    border: Border.all(color: C.gold.withValues(alpha: 0.6)),
                  ),
                  child: const Icon(Icons.play_arrow_rounded, size: 40, color: C.goldLite),
                ),
              ),
            // شريط المعلومات
            Positioned(
              left: 16,
              right: 78,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '@' + (handle.isEmpty ? name : handle),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: taj(14.5, color: C.cream, w: FontWeight.w700),
                        ),
                      ),
                      if (verified) ...[
                        const SizedBox(width: 5),
                        const Icon(Icons.verified_rounded, size: 15, color: C.gold),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  _kindChip((post['kind'] ?? 'tilawa').toString()),
                  if (title.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: amiri(19, color: C.cream),
                    ),
                  ],
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: taj(12.5, color: C.muted, h: 1.5)),
                  ],
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: tags.take(5).map((t) {
                        return Text('#${t.toString()}', style: taj(11.5, color: C.gold.withValues(alpha: 0.95), w: FontWeight.w500));
                      }).toList(),
                    ),
                  ],
                  if (audio.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: C.gold.withValues(alpha: 0.5)),
                          ),
                          child: const Icon(Icons.music_note_rounded, size: 13, color: C.goldLite),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            audio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: taj(11.5, color: C.cream.withValues(alpha: 0.9)),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  GoldButton(label: 'شارك بصوتك', icon: Icons.mic_none_rounded, height: 42),
                  const SizedBox(height: 12),
                  _seekRow(),
                ],
              ),
            ),
            // شريط الإجراءات
            Positioned(
              right: 10,
              bottom: 90,
              child: _rail(post),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kindChip(String kind) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: C.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_rounded, size: 12, color: C.goldLite),
          const SizedBox(width: 5),
          Text(kindIconLabel(kind), style: taj(10.5, color: C.goldLite, w: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _seekRow() {
    final ratio = _dur <= 0 ? 0.0 : (_pos / _dur).clamp(0.0, 1.0);
    final total = (_dur / 1000).round();
    final cur = (_pos / 1000).round();
    return Row(
      children: [
        Text(clock(cur), style: taj(10.5, color: C.cream.withValues(alpha: 0.85))),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _seekTo((d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
              onHorizontalDragUpdate: (d) => _seekTo((d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
              child: SizedBox(
                height: 22,
                child: Center(
                  child: Stack(
                    children: [
                      Container(
                        height: 3,
                        width: box.maxWidth,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(3)),
                      ),
                      Container(
                        height: 3,
                        width: box.maxWidth * ratio,
                        decoration: BoxDecoration(gradient: kGoldGrad, borderRadius: BorderRadius.circular(3)),
                      ),
                      Positioned(
                        left: (box.maxWidth * ratio) - 5,
                        top: -3.5,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: C.goldLite,
                            boxShadow: [BoxShadow(color: C.gold.withValues(alpha: 0.7), blurRadius: 8)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(clock(total), style: taj(10.5, color: C.cream.withValues(alpha: 0.6))),
      ],
    );
  }

  Widget _rail(Map post) {
    final author = _author;
    final initial = firstLetter((author['name'] ?? 'و').toString());
    final liked = post['liked'] == true;
    final saved = post['saved'] == true;
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: C.gold.withValues(alpha: 0.85), width: 1.6),
            gradient: const LinearGradient(colors: [Color(0xFF1A5646), Color(0xFF0A2B22)]),
          ),
          child: Center(child: Text(initial, style: amiri(20, color: C.goldLite))),
        ),
        Transform.translate(
          offset: const Offset(0, -9),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: kGoldGrad,
              border: Border.all(color: const Color(0xFF06110D), width: 1.4),
            ),
            child: const Icon(Icons.add_rounded, size: 13, color: Color(0xFF1A1508)),
          ),
        ),
        _action(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: liked ? C.goldLite : C.cream,
          label: arCount((post['likes'] ?? 0) as num),
          onTap: () => widget.app.toggleLike(post),
        ),
        _action(
          icon: Icons.mode_comment_outlined,
          color: C.cream,
          label: arCount((post['comments'] ?? 0) as num),
          onTap: () => _openComments(post),
        ),
        _action(
          icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? C.goldLite : C.cream,
          label: arCount((post['shares'] ?? 0) as num),
          onTap: () => widget.app.toggleSave(post),
        ),
        _action(
          icon: Icons.reply_rounded,
          color: C.cream,
          label: 'مشاركة',
          onTap: () => widget.app.share(post),
          flip: true,
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _action({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    bool flip = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.09),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Transform.scale(
                scaleX: flip ? -1 : 1,
                child: Icon(icon, size: 21, color: color),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: taj(10, color: C.cream.withValues(alpha: 0.92), w: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _openComments(Map post) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF08201A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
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
    final t = _text.text.trim();
    if (t.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.app.addComment(widget.post, t);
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
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(width: 42, height: 4, decoration: BoxDecoration(color: C.muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('التعليقات', style: taj(14, color: C.cream, w: FontWeight.w700)),
            ),
            Expanded(
              child: items == null
                  ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: C.gold)))
                  : items.isEmpty
                      ? Center(child: Text('لسه مفيش تعليقات — كن أول واحد يعلّق', style: taj(12.5, color: C.muted)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: items.length,
                          itemBuilder: (ctx, i) {
                            final c = items[i];
                            final author = (c is Map && c['author'] is Map) ? c['author'] as Map : {};
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: C.gold.withValues(alpha: 0.5)),
                                      color: C.emerald2,
                                    ),
                                    child: Center(
                                      child: Text(
                                        firstLetter((author['name'] ?? 'و').toString()),
                                        style: amiri(14, color: C.goldLite),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text((author['name'] ?? 'مستخدم').toString(), style: taj(12, color: C.goldLite, w: FontWeight.w700)),
                                        const SizedBox(height: 2),
                                        Text((c is Map ? (c['text'] ?? '') : '').toString(), style: taj(12.5, color: C.cream, h: 1.5)),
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
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: C.gold.withValues(alpha: 0.18)))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      style: taj(13, color: C.cream),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليقك…',
                        hintStyle: taj(12.5, color: C.muted),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _busy ? null : _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: kGoldGrad),
                      child: const Icon(Icons.send_rounded, size: 18, color: Color(0xFF1A1508)),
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
