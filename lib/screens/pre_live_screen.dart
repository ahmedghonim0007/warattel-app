import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../ui/ic.dart';
import 'live_screen.dart';

/// قبل البث: يختار يعرض إيه (فيديو من المعرض، صورة، أو تصوير)، يشوف معاينة،
/// وبعدين يبدأ. مفيش حاجة بتظهر لحد ما يدوس «ابدأ البث».
class PreLiveScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  const PreLiveScreen({super.key, required this.app, this.tok = tokGreen});

  @override
  State<PreLiveScreen> createState() => _PreLiveScreenState();
}

class _PreLiveScreenState extends State<PreLiveScreen> {
  final _title = TextEditingController();
  String _path = '';
  bool _isVideo = false;
  VideoPlayerController? _vpc;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _vpc?.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick(String mode) async {
    try {
      final picker = ImagePicker();
      XFile? x;
      if (mode == 'video') {
        x = await picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(minutes: 30));
      } else if (mode == 'image') {
        x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      } else {
        x = await picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(minutes: 30));
      }
      if (x == null) return;
      await _vpc?.dispose();
      _vpc = null;
      final isVid = mode != 'image';
      if (isVid) {
        final c = VideoPlayerController.file(File(x.path));
        await c.initialize();
        await c.setLooping(true);
        await c.play();
        _vpc = c;
      }
      if (!mounted) return;
      setState(() {
        _path = x!.path;
        _isVideo = isVid;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'مش قادرين نفتح الملف ده');
    }
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.liveStart(widget.app.uid, title: _title.text.trim().isEmpty ? 'بث مباشر' : _title.text.trim());
      if (!mounted) return;
      final me = widget.app.me ?? const {};
      await Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => LiveStreamScreen(
          app: widget.app,
          tok: widget.tok,
          hostId: widget.app.uid,
          hostName: (me['name'] ?? '').toString(),
          hostPicture: (me['avatar'] ?? '').toString(),
          title: _title.text.trim(),
          isHost: true,
        ),
      ));
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'البث مفتحش: ${e.toString().replaceFirst('ApiError: ', '')}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                      child: Center(child: Wic(Ics.back, size: 18, color: t.text)),
                    ),
                  ),
                  const Spacer(),
                  Text('بث مباشر جديد', style: wt(14, color: t.text, w: FontWeight.w700)),
                  const Spacer(),
                  const SizedBox(width: 34),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  const SizedBox(height: 8),
                  AspectRatio(
                    aspectRatio: 9 / 12,
                    child: Container(
                      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(16)),
                      clipBehavior: Clip.antiAlias,
                      child: _preview(t),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _pickBtn(t, Ics.gallery, 'فيديو من المعرض', () => _pick('video')),
                      const SizedBox(width: 8),
                      _pickBtn(t, Ics.gallery, 'صورة', () => _pick('image')),
                      const SizedBox(width: 8),
                      _pickBtn(t, Ics.camera, 'تصوير', () => _pick('camera')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.hair),
                    ),
                    child: TextField(
                      controller: _title,
                      style: wt(12.5, color: t.text),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'عنوان البث (اختياري)',
                        hintStyle: wt(12, color: t.dim),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'محدش هيشوف حاجة غير لما تدوس «ابدأ البث».',
                    textAlign: TextAlign.center,
                    style: wt(11, color: t.muted),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, textAlign: TextAlign.center, style: wt(11.5, color: const Color(0xFFFF8A8A))),
                  ],
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _busy ? null : _start,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _busy ? t.surface2 : const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: _busy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('ابدأ البث', style: wt(14.5, color: Colors.white, w: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(Tok t) {
    if (_path.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wic(Ics.play, size: 34, color: t.muted),
            const SizedBox(height: 10),
            Text('اختار اللي هتعرضه في البث', style: wt(12, color: t.muted)),
          ],
        ),
      );
    }
    if (_isVideo && _vpc != null && _vpc!.value.isInitialized) {
      return VideoPlayer(_vpc!);
    }
    return Image.file(File(_path), fit: BoxFit.cover);
  }

  Widget _pickBtn(Tok t, Ico ico, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: _busy ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.hair),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wic(ico, size: 14, color: t.text),
              const SizedBox(width: 6),
              Text(label, style: wt(10.5, color: t.text, w: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
