import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../screens/comments_page.dart';
import '../screens/person_page.dart';

String firstLetter(String s) => s.trim().isEmpty ? 'و' : String.fromCharCode(s.trim().runes.first);

/// كارت الفيديو في الريلز — نفس تصميم الموك أب، وبنفس تشغيل الفيديو اللي كان شغال.
class ReelCard extends StatefulWidget {
  final Map<String, dynamic> post;
  final AppState app;
  final bool active;
  final Tok tok;
  const ReelCard({super.key, required this.post, required this.app, required this.active, this.tok = tokGreen});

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
    final tok = widget.tok;
    final post = widget.post;
    final title = (post['title'] ?? '').toString();
    final desc = (post['desc'] ?? '').toString();
    final tags = (post['tags'] is List) ? (post['tags'] as List) : const [];
    final handle = (_author['handle'] ?? '').toString();
    final name = (_author['name'] ?? '').toString();
    final kindLabel = (post['audio'] ?? '').toString().trim();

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
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: Colors.white38)),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.30),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0, 0.32, 1],
                  ),
                ),
              ),
            ),
            if (_paused && _ready)
              Center(
                child: Icon(Icons.play_arrow_rounded, size: 56, color: Colors.white.withValues(alpha: 0.9)),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _rail(post),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WChip(
                            label: kindLabel.isEmpty ? 'فيديو' : kindLabel,
                            tok: tok,
                            tone: ChipTone.green,
                            icon: Icons.menu_book_rounded,
                            size: 9.5,
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '@' + (handle.isEmpty ? name : handle),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: wt(12, color: Colors.white, w: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Verified(size: 12, color: Color(0xFF8FD9B6)),
                              if (name.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: wt(9.5, color: Colors.white.withValues(alpha: 0.65)),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (title.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: wt(10.5, color: Colors.white.withValues(alpha: 0.92), h: 1.6),
                            ),
                          ],
                          if (desc.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              desc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: wt(10, color: Colors.white.withValues(alpha: 0.8), h: 1.6),
                            ),
                          ],
                          if (tags.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              tags.take(3).map((e) => '#' + e.toString()).join(' '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: wt(10, color: const Color(0xFF8FD9B6)),
                            ),
                          ],
                          const SizedBox(height: 9),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: tok.gold.withValues(alpha: 0.65)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.graphic_eq_rounded, size: 13, color: tok.gold),
                                const SizedBox(width: 5),
                                Text(
                                  'شارك بصوتك (تحدي التلاوة)',
                                  style: wt(10.5, color: tok.gold, w: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          _seekRow(),
                        ],
                      ),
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

  Widget _seekRow() {
    final ratio = _dur <= 0 ? 0.0 : (_pos / _dur).clamp(0.0, 1.0);
    final total = (_dur / 1000).round();
    final cur = (_pos / 1000).round();
    return Row(
      children: [
        Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 13, color: Colors.white70),
        const SizedBox(width: 8),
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
                      Container(height: 2, width: box.maxWidth, color: Colors.white.withValues(alpha: 0.24)),
                      Container(height: 2, width: box.maxWidth * ratio, color: widget.tok.gold),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${clock(cur)} / ${clock(total)}',
            style: wt(8.5, color: Colors.white70),
          ),
        ),
      ],
    );
  }

  void _seekTo(double ratio) {
    final c = _c;
    if (c == null) return;
    c.seekTo(Duration(milliseconds: (ratio * _dur).round()));
  }

  Widget _rail(Map post) {
    final tok = widget.tok;
    final liked = post['liked'] == true;
    final saved = post['saved'] == true;
    final handle = (_author['handle'] ?? '').toString();
    final name = (_author['name'] ?? '').toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 8, right: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              if (handle.isEmpty) return;
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: tok),
              ));
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tok.surface2,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.4),
                  ),
                  child: Center(child: Text(firstLetter(name), style: wt(14, color: Colors.white))),
                ),
                Positioned(
                  bottom: -4,
                  left: 6,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(color: tok.green, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded, size: 11, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ActionItem(
            icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            label: 'إعجاب',
            count: arCount((post['likes'] ?? 0) as num),
            tok: tok,
            color: liked ? tok.gold : Colors.white,
            onTap: () => widget.app.toggleLike(post),
          ),
          const SizedBox(height: 10),
          ActionItem(
            icon: Icons.mode_comment_outlined,
            label: 'تعليق',
            count: arCount((post['comments'] ?? 0) as num),
            tok: tok,
            onTap: () => _openComments(post),
          ),
          const SizedBox(height: 10),
          ActionItem(
            icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            label: 'حفظ',
            count: arCount((post['saves'] ?? post['savedCount'] ?? 0) as num),
            tok: tok,
            color: saved ? tok.gold : Colors.white,
            onTap: () => widget.app.toggleSave(post),
          ),
          const SizedBox(height: 10),
          ActionItem(
            icon: Icons.reply_rounded,
            label: 'مشاركة',
            count: arCount((post['shares'] ?? 0) as num),
            tok: tok,
            onTap: () => widget.app.share(post),
          ),
          const SizedBox(height: 10),
          ActionItem(
            icon: Icons.star_rounded,
            label: 'تصويت',
            count: '',
            tok: tok,
            color: tok.gold,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          SoundDisc(tok: tok, size: 30),
        ],
      ),
    );
  }

  Future<void> _openComments(Map post) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CommentsPage(app: widget.app, post: post, tok: widget.tok),
    ));
  }
}
