import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../screens/comments_page.dart';
import '../screens/person_page.dart';
import '../ui/fullscreen_clip.dart';
import '../ui/ic.dart';

String firstLetter(String s) => s.trim().isEmpty ? 'و' : String.fromCharCode(s.trim().runes.first);

/// كارت الريل — نفس موك أب ورتّل المعتمد بالحرف.
class ReelCard extends StatefulWidget {
  final Map<String, dynamic> post;
  final AppState app;
  final bool active;
  final Tok tok;
  final bool? debugLandscape;
  const ReelCard({super.key, required this.post, required this.app, required this.active, this.tok = tokGreen, this.debugLandscape});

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
  bool _followed = false;
  bool _bigHeart = false;
  Timer? _heartTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = (widget.post['video'] ?? '').toString();
    if (v.isEmpty) return;
    final c = VideoPlayerController.networkUrl(Uri.parse(v.startsWith('http') ? v : kBase + v));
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
      _tick = Timer.periodic(const Duration(milliseconds: 200), (_) {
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
    _heartTimer?.cancel();
    _tick?.cancel();
    _c?.dispose();
    super.dispose();
  }

  void _doubleTapLike() {
    if (widget.post['liked'] != true) {
      widget.app.toggleLike(widget.post);
    }
    setState(() => _bigHeart = true);
    _heartTimer?.cancel();
    _heartTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _bigHeart = false);
    });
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

  Future<void> _follow() async {
    final id = (_author['id'] ?? _author['handle'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await Api.follow(widget.app.uid, id);
      if (mounted) setState(() => _followed = true);
    } catch (_) {}
  }

  Future<void> _share(Map post) async {
    final v = (post['video'] ?? '').toString();
    final url = v.isEmpty ? kBase : (v.startsWith('http') ? v : kBase + v);
    final name = (_author['name'] ?? '').toString().trim();
    final text = '$url\n${name.isEmpty ? 'ورتّل' : name} على ورتّل';
    try {
      await widget.app.share(post);
    } catch (_) {}
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'ورتّل'));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الفيديو')));
      }
    }
  }

  Future<void> _toggleSave(Map post) async {
    final wasSaved = post['saved'] == true;
    try {
      await widget.app.toggleSave(post);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(wasSaved ? 'تم إلغاء الحفظ' : 'تم الحفظ في المحفوظات'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادر أحفظ دلوقتي، جرّب تاني')));
    }
  }

  bool get _isMine {
    final me = widget.app.uid;
    final authorId = (_author['id'] ?? '').toString();
    return me.isNotEmpty && authorId.isNotEmpty && me == authorId;
  }

  void _more(Map post) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D1310),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Wic(Ics.share, size: 18, color: Colors.white),
              title: Text('نسخ رابط الفيديو', style: wt(13.5, color: Colors.white, w: FontWeight.w500)),
              onTap: () {
                Navigator.of(ctx).pop();
                _share(post);
              },
            ),
            ListTile(
              leading: const Wic(Ics.close, size: 18, color: Colors.white54),
              title: Text('إلغاء', style: wt(13.5, color: Colors.white54)),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Map get _author => (widget.post['author'] is Map) ? widget.post['author'] as Map : {};

  String get _thumb {
    final t = (widget.post['thumb'] ?? '').toString();
    if (t.isEmpty) return '';
    return t.startsWith('http') ? t : kBase + t;
  }

  bool get _isLandscape {
    if (widget.debugLandscape != null) return widget.debugLandscape!;
    final sz = _c?.value.size;
    if (sz == null || sz.height == 0) return false;
    return sz.width > sz.height;
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final title = (post['title'] ?? '').toString().trim();
    final desc = (post['desc'] ?? '').toString().trim();
    final tags = (post['tags'] is List) ? (post['tags'] as List) : const [];
    final name = (_author['name'] ?? '').toString().trim();
    final handle = (_author['handle'] ?? '').toString().trim();
    final kind = (post['audio'] ?? '').toString().trim();
    final ratio = _dur <= 0 ? 0.0 : (_pos / _dur).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: _togglePlay,
      onDoubleTap: _doubleTapLike,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_ready && _c != null)
              Center(
                child: AspectRatio(
                  aspectRatio: _c!.value.size.width / _c!.value.size.height,
                  child: VideoPlayer(_c!),
                ),
              )
            else if (_thumb.isNotEmpty)
              Center(
                child: Image.network(
                  _thumb,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF070A09)),
                ),
              )
            else
              const ColoredBox(color: Color(0xFF070A09)),

            // تظليل من تحت لفوق (نفس قيم التصميم)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0, 0.18, 0.44, 1],
                  colors: [
                    Color(0xF7030504),
                    Color(0xB8030504),
                    Color(0x1F030504),
                    Color(0x6B030504),
                  ],
                ),
              ),
            ),
            // تظليل من الشمال
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0, 0.38],
                  colors: [Color(0x6B000000), Color(0x00000000)],
                ),
              ),
            ),

            if (_paused && _ready)
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                  child: const Center(child: Wic(Ics.play, size: 26, color: Colors.white)),
                ),
              ),

            if (_bigHeart)
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  builder: (ctx, v, child) => Transform.scale(scale: v, child: Opacity(opacity: v.clamp(0.0, 1.0), child: child)),
                  child: const Icon(Icons.favorite, size: 96, color: Color(0xFFFE2C55)),
                ),
              ),
            _caption(title, desc, tags, name, handle, kind),
            _rail(post, name, handle),

            if (_isLandscape)
              Positioned(
                left: 0,
                right: 0,
                bottom: 26,
                child: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => FullscreenClip(
                        videoUrl: (widget.post['video'] ?? '').toString(),
                        startAt: _pos,
                      ),
                    )),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.fullscreen, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Text('شاشة كاملة', style: wt(12, color: Colors.white, w: FontWeight.w500, h: 1.2)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            // شريط التقدّم فوق الشريط السفلي
            Positioned(
              left: 0,
              right: 0,
              bottom: 2,
              height: 2,
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 0.16),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: ratio == 0 ? 0.34 : ratio,
                    child: const ColoredBox(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caption(String title, String desc, List tags, String name, String handle, String kind) {
    const shadow = [Shadow(color: Color(0x73000000), blurRadius: 4, offset: Offset(0, 1))];
    final tagsText = tags.take(3).map((e) => '#' + e.toString().replaceAll(' ', '_')).join(' ');
    return Positioned(
      right: 15,
      bottom: 20,
      width: 232,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  name.isEmpty ? (handle.isEmpty ? 'موهبة ورتّل' : handle) : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: wt(15, color: Colors.white, w: FontWeight.w600, h: 1.2).copyWith(shadows: shadow),
                ),
              ),
              const SizedBox(width: 5),
              const VerifiedSeal(size: 15),
            ],
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: wd(15.5, color: Colors.white).copyWith(height: 1.75),
            ),
          ],
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: wt(12.5, color: Colors.white.withValues(alpha: 0.86), h: 1.6),
            ),
          ],
          if (tagsText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              tagsText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: wt(12.5, color: Colors.white, w: FontWeight.w600, h: 1.4),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 19,
                height: 19,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                child: const Center(child: Wic(Ics.audio, size: 11, color: Colors.white, stroke: 1.8)),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  'الصوت الأصلي · ${name.isEmpty ? (kind.isEmpty ? 'ورتّل' : kind) : name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: wt(11.5, color: Colors.white.withValues(alpha: 0.9), h: 1.3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rail(Map post, String name, String handle) {
    final liked = post['liked'] == true;
    final saved = post['saved'] == true;
    const shadow = [Shadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1))];
    return Positioned(
      left: 6,
      bottom: 24,
      width: 58,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              if (handle.isEmpty) return;
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: widget.tok),
              ));
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(onTap: () {
                  if (handle.isEmpty) return;
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: widget.tok),
                  ));
                }, child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.tok.surface2,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _avatar(),
                )),
                if (!_followed && !_isMine)
                Positioned(
                  bottom: -6,
                  left: 11.5,
                  child: GestureDetector(
                    onTap: _follow,
                    child: Container(
                    width: 19,
                    height: 19,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF2D55),
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 6, offset: Offset(0, 2))],
                    ),
                    child: const Center(child: Wic(Ics.plus, size: 12, color: Colors.white, stroke: 2.6)),
                  ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          _act(
            liked ? Ics.heartFill : Ics.heart,
            arShort((post['likes'] ?? 0) as num),
            liked ? const Color(0xFFFE2C55) : Colors.white,
            () => widget.app.toggleLike(post),
            shadow,
          ),
          const SizedBox(height: 17),
          _act(Ics.comment, arShort((post['comments'] ?? 0) as num), Colors.white, () => _openComments(post), shadow),
          const SizedBox(height: 17),
          _act(
            saved ? Ics.bookmarkFill : Ics.bookmark,
            arShort((post['saves'] ?? post['savedCount'] ?? 0) as num),
            saved ? widget.tok.green : Colors.white,
            () => _toggleSave(post),
            shadow,
          ),
          const SizedBox(height: 17),
          _act(Ics.share, arShort((post['shares'] ?? 0) as num), Colors.white, () => _share(post), shadow),
          const SizedBox(height: 17),
          GestureDetector(
            onTap: () => _more(post),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              height: 22,
              child: Wic(Ics.dots, size: 22, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    final a = (_author['avatar'] ?? '').toString();
    if (a.isEmpty) {
      return Center(
        child: Text(firstLetter((_author['name'] ?? '').toString()), style: wt(15, color: Colors.white, w: FontWeight.w600)),
      );
    }
    final url = a.startsWith('http') ? a : kBase + a;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Center(
        child: Text(firstLetter((_author['name'] ?? '').toString()), style: wt(15, color: Colors.white, w: FontWeight.w600)),
      ),
    );
  }

  Widget _act(Ico ico, String count, Color color, VoidCallback onTap, List<Shadow> shadow) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wic(ico, size: 31, color: color),
          const SizedBox(height: 5),
          Text(count, style: wt(11, color: Colors.white, w: FontWeight.w600, h: 1.1).copyWith(shadows: shadow)),
        ],
      ),
    );
  }

  Future<void> _openComments(Map post) async {
    await showCommentsSheet(context, widget.app, post, widget.tok);
  }
}
