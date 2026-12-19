import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../main.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../screens/comments_page.dart';
import '../screens/person_page.dart';
import '../ui/fullscreen_clip.dart';
import '../ui/fullscreen_feed.dart';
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

class _ReelCardState extends State<ReelCard> with RouteAware {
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

  @override
  void didUpdateWidget(covariant ReelCard old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      if (!widget.active) {
        _c?.pause();
      } else if (_ready && !_paused) {
        _c?.play();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _tick?.cancel();
    _heartTimer?.cancel();
    _c?.dispose();
    super.dispose();
  }

  @override
  void didPushNext() {
    _c?.pause();
  }

  @override
  void didPopNext() {
    if (widget.active && _ready && !_paused) _c?.play();
  }

  @override
  void deactivate() {
    _c?.pause();
    super.deactivate();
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
    if (_isMine) {
      _ownerMenu(post);
    } else {
      _viewerMenu(post);
    }
  }

  void _viewerMenu(Map post) {
    final tok = widget.tok;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sheetRow(ctx, Ics.reels, 'شاشة كاملة', () {
              Navigator.of(ctx).pop();
              _fullscreenFeed();
            }, tok),
            _sheetRow(ctx, Ics.dots, 'إبلاغ', () {
              Navigator.of(ctx).pop();
              _reportSheet(post);
            }, tok, danger: true),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  // ===== قائمة صاحب الفيديو =====
  void _ownerMenu(Map post) {
    final tok = widget.tok;
    final visibility = (post['visibility'] ?? 'everyone').toString();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sheetRow(ctx, Ics.reels, 'شاشة كاملة', () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => FullscreenFeed(app: widget.app, startPost: widget.post, tok: widget.tok),
              ));
            }, tok),
            _sheetRow(ctx, Ics.eye, 'تعديل خصوصية الفيديو', () {
              Navigator.of(ctx).pop();
              _privacySheet(post);
            }, tok, trailing: _visLabel(visibility)),
            _sheetRow(ctx, Ics.gear, 'تعديل الفيديو', () {
              Navigator.of(ctx).pop();
              _editSheet(post);
            }, tok),
            _sheetRow(ctx, Ics.close, 'حذف الفيديو', () {
              Navigator.of(ctx).pop();
              _confirmDelete(post);
            }, tok, danger: true),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  String _visLabel(String v) => switch (v) {
        'followers' => 'المتابعين فقط',
        'me' => 'أنا فقط',
        _ => 'الجميع',
      };

  void _privacySheet(Map post) {
    final tok = widget.tok;
    final cur = (post['visibility'] ?? 'everyone').toString();
    final opts = [('everyone', 'الجميع'), ('followers', 'المتابعين فقط'), ('me', 'أنا فقط')];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('مين يقدر يشوف الفيديو؟', style: wt(13, color: tok.text, w: FontWeight.w600)),
              ),
            ),
            for (final o in opts)
              ListTile(
                leading: Wic(cur == o.$1 ? Ics.check : Ics.eye, size: 17, color: cur == o.$1 ? tok.green : tok.muted),
                title: Text(o.$2, style: wt(13, color: tok.text)),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  try {
                    final res = await Api.setVisibility(post['id'].toString(), widget.app.uid, o.$1);
                    final p = res['post'];
                    if (p is Map) widget.app.mergePost(Map<String, dynamic>.from(p));
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('الخصوصية بقت: ${o.$2}')));
                    }
                  } catch (_) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادر أغير الخصوصية دلوقتي')));
                    }
                  }
                },
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  void _editSheet(Map post) {
    final tok = widget.tok;
    final title = TextEditingController(text: (post['title'] ?? '').toString());
    final desc = TextEditingController(text: (post['desc'] ?? '').toString());
    List<int>? thumbBytes;
    String? thumbError;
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
                  Text('تعديل الفيديو', style: wt(14, color: tok.text, w: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('الكابشن والغلاف بس — الفيديو نفسه مش بيتغير', style: wt(11, color: tok.muted)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: title,
                    maxLength: 120,
                    style: wt(12.5, color: tok.text),
                    decoration: InputDecoration(
                      labelText: 'العنوان',
                      labelStyle: wt(11.5, color: tok.muted),
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: desc,
                    maxLines: 3,
                    maxLength: 400,
                    style: wt(12.5, color: tok.text),
                    decoration: InputDecoration(
                      labelText: 'الوصف',
                      labelStyle: wt(11.5, color: tok.muted),
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () async {
                      final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
                      if (x == null) return;
                      final bytes = await File(x.path).readAsBytes();
                      final img = await decodeImageFromList(Uint8List.fromList(bytes));
                      if (img.height <= img.width) {
                        setSheet(() => thumbError = 'الغلاف لازم يكون طولي (أطول من عرضه)');
                        return;
                      }
                      setSheet(() {
                        thumbBytes = bytes;
                        thumbError = null;
                      });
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
                          Text(thumbBytes == null ? 'تغيير الغلاف (صورة طولية)' : 'تم اختيار غلاف جديد', style: wt(11.5, color: tok.text)),
                        ],
                      ),
                    ),
                  ),
                  if (thumbError != null) ...[
                    const SizedBox(height: 6),
                    Text(thumbError!, style: wt(10.5, color: tok.danger)),
                  ],
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: busy
                        ? null
                        : () async {
                            setSheet(() => busy = true);
                            try {
                              final res = await Api.editPost(
                                post['id'].toString(),
                                widget.app.uid,
                                title: title.text.trim(),
                                desc: desc.text.trim(),
                                thumb: thumbBytes,
                              );
                              final p = res['post'];
                              if (p is Map) widget.app.mergePost(Map<String, dynamic>.from(p));
                              if (ctx.mounted) Navigator.of(ctx).pop();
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
                            : Text('حفظ التعديل', style: wt(12.5, color: Colors.white, w: FontWeight.w600)),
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

  void _confirmDelete(Map post) {
    final tok = widget.tok;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tok.surface,
        title: Text('حذف الفيديو؟', style: wt(14, color: tok.text, w: FontWeight.w600)),
        content: Text('الفيديو هيتشال خالص ومش هيرجع.', style: wt(12, color: tok.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('إلغاء', style: wt(12, color: tok.muted))),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await Api.deletePost(post['id'].toString(), widget.app.uid);
                widget.app.removePost(post['id'].toString());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اتحذف')));
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادر أحذف دلوقتي')));
                }
              }
            },
            child: Text('حذف', style: wt(12, color: tok.danger, w: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ===== إبلاغ =====
  void _fullscreenFeed() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FullscreenFeed(app: widget.app, startPost: widget.post, tok: widget.tok),
    ));
  }

  void _reportSheet(Map post) {
    final tok = widget.tok;
    const reasons = ['سب وقذف', 'محتوى غير لائق', 'فيديو فيه موسيقى', 'أخرى'];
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
                  Text('إبلاغ عن الفيديو', style: wt(14, color: tok.text, w: FontWeight.w600)),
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
                              await Api.report(post['id'].toString(), widget.app.uid, reason, note.text.trim(), photo: photo);
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('وصلنا الإبلاغ، شكراً لك')),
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
                            : Text('إرسال الإبلاغ', style: wt(12.5, color: Colors.white, w: FontWeight.w600)),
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

  Widget _sheetRow(BuildContext ctx, Ico ico, String label, VoidCallback onTap, Tok tok, {String? trailing, bool danger = false}) {
    return ListTile(
      leading: Wic(ico, size: 18, color: danger ? tok.danger : tok.text),
      title: Text(label, style: wt(13, color: danger ? tok.danger : tok.text)),
      trailing: trailing == null ? null : Text(trailing, style: wt(11, color: tok.muted)),
      onTap: onTap,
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
        child: LayoutBuilder(builder: (ctx, cons) {
          // مكان الحد السفلي للفيديو جوه الشاشة (الفيديو في النص)
          double videoBottomInset = 0;
          final sz = _c?.value.size;
          if (sz != null && sz.width > 0 && sz.height > 0) {
            final aspect = sz.width / sz.height;
            final shownH = cons.maxWidth / aspect;
            videoBottomInset = shownH < cons.maxHeight ? (cons.maxHeight - shownH) / 2 : 0;
          }
          return Stack(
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
                bottom: videoBottomInset + 6,
                child: Center(child: _fullscreenPill()),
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
        );
        }),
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
          if (((widget.post['editedAt'] ?? 0) as num) > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('تم تعديل', style: wt(9.5, color: Colors.white.withValues(alpha: 0.85), w: FontWeight.w500, h: 1.1)),
            ),
          ],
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
      left: 4,
      bottom: 24,
      width: 64,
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
            key: const ValueKey('reel-more'),
            onTap: () => _more(post),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              height: 30,
              child: Wic(Ics.dots, size: 24, color: Colors.white),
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

  void _openFullscreen() {
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FullscreenClip(
        videoUrl: (widget.post['video'] ?? '').toString(),
        startAt: _pos,
      ),
    ));
  }

  Widget _fullscreenPill() {
    return Listener(
      onPointerUp: (_) => _openFullscreen(),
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
    );
  }

  Widget _act(Ico ico, String count, Color color, VoidCallback onTap, List<Shadow> shadow) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wic(ico, size: 34, color: color),
          const SizedBox(height: 5),
          Text(count, style: wt(11.5, color: Colors.white, w: FontWeight.w600, h: 1.1).copyWith(shadows: shadow)),
        ],
      ),
    );
  }

  Future<void> _openComments(Map post) async {
    await showCommentsSheet(context, widget.app, post, widget.tok);
  }
}
