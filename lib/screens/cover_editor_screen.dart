import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../ui/ic.dart';

/// تعديل غلاف الصفحة: اختيار صورة من المعرض وتكبيرها/تصغيرها لحد ما تظبط.
class CoverEditorScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  final String url;
  final double scale;
  final double offsetX;
  final double offsetY;
  const CoverEditorScreen({super.key, required this.app, required this.url, this.scale = 1, this.offsetX = 0, this.offsetY = 0, this.tok = tokGreen});

  @override
  State<CoverEditorScreen> createState() => _CoverEditorScreenState();
}

class _CoverEditorScreenState extends State<CoverEditorScreen> {
  late double _scale = widget.scale <= 0 ? 1 : widget.scale;
  double _dx = 0;
  double _dy = 0;
  double _startScale = 1;
  Offset _startOffset = Offset.zero;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _dx = widget.offsetX;
    _dy = widget.offsetY;
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.app.updateProfile(
        cover: widget.url,
        coverScale: double.parse(_scale.toStringAsFixed(2)),
        coverOffsetX: double.parse(_dx.toStringAsFixed(3)),
        coverOffsetY: double.parse(_dy.toStringAsFixed(3)),
      );
      if (mounted) Navigator.of(context).maybePop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('ApiError: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    final url = widget.url.startsWith('http') ? widget.url : kBase + widget.url;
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
                  Text('غلاف الصفحة', style: wt(13.5, color: t.text, w: FontWeight.w700)),
                  const Spacer(),
                  const SizedBox(width: 34),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: AspectRatio(
                aspectRatio: 2.35,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    color: t.surface2,
                      child: LayoutBuilder(
                    builder: (ctx, box) => GestureDetector(
                      onScaleStart: (d) {
                        _startScale = _scale;
                      },
                      onScaleUpdate: (d) {
                        setState(() {
                          _scale = (_startScale * d.scale).clamp(1.0, 4.0);
                          _dx = (_dx + d.focalPointDelta.dx / box.maxWidth).clamp(-1.0, 1.0);
                          _dy = (_dy + d.focalPointDelta.dy / box.maxHeight).clamp(-1.0, 1.0);
                        });
                      },
                      child: ClipRect(
                        child: Transform.translate(
                          offset: Offset(_dx * box.maxWidth, _dy * box.maxHeight),
                          child: Transform.scale(
                            scale: _scale,
                            alignment: Alignment.center,
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) => Center(child: Wic(Ics.gallery, size: 26, color: t.muted)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text('اسحب الصورة بصباعك في أي اتجاه، وقرّب/بعّد بإصبعين — أو استخدم الشريط', style: wt(11, color: t.muted, h: 1.4)),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Wic(Ics.close, size: 14, color: t.muted),
                  Expanded(
                    child: Slider(
                      value: _scale.clamp(1.0, 4.0),
                      min: 1,
                      max: 4,
                      divisions: 40,
                      activeColor: t.green,
                      inactiveColor: t.hair,
                      onChanged: (v) => setState(() => _scale = v),
                    ),
                  ),
                  Wic(Ics.plus, size: 15, color: t.muted),
                ],
              ),
            ),
            const Spacer(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(_error!, style: wt(12, color: const Color(0xFFFF8A8A), h: 1.4)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: GestureDetector(
                onTap: _busy ? null : _save,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: _busy ? t.surface2 : t.green,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: _busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('حفظ الغلاف', style: wt(14.5, color: Colors.white, w: FontWeight.w700)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بترفع صورة الغلاف وبترجّع لينكها.
Future<String> uploadCoverImage(AppState app) async {
  final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 80);
  if (x == null) return '';
  final bytes = await File(x.path).readAsBytes();
  if (bytes.length > 6 * 1024 * 1024) throw ApiError('too_big');
  return Api.uploadAvatar(bytes, 'cover.jpg', userId: app.uid);
}

/// بيرجّع سبب مقروء بدل الرسالة العامة.
String uploadErrorText(Object e) {
  final m = e.toString().replaceFirst('ApiError: ', '').trim();
  switch (m) {
    case 'too_big':
      return 'الصورة كبيرة أوي (أكتر من ٦ ميجا) — جرّب صورة أصغر';
    case 'photo_rejected':
      return 'الصورة فيها محتوى مرفوض';
    case 'no_user':
      return 'الحساب مش متسجل — سجّل دخول تاني';
    case 'no_image':
      return 'الصورة موصلتش للسيرفر — جرّب تاني';
    case 'مفيش اتصال بالإنترنت':
      return 'مفيش اتصال بالإنترنت — اتأكد من الشبكة وجرّب تاني';
  }
  if (m.contains('مفيش اتصال')) return 'مفيش اتصال بالإنترنت — اتأكد من الشبكة وجرّب تاني';
  if (m.contains('TimeoutException')) return 'الرفع خد وقت طويل — جرّب على شبكة أسرع';
  return 'الرفع فشل: $m';
}
