import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../media.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';

class UploadScreen extends StatefulWidget {
  final AppState app;
  const UploadScreen({super.key, required this.app});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  String step = 'pick';
  String? videoPath;
  int durationSec = 0;
  List<int> thumb = [];
  double skin = 0;
  String? error;

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();

  String status = '';
  List<String> reasons = [];
  String progress = '';

  VideoPlayerController? _vc;
  final GlobalKey _boundKey = GlobalKey();
  bool _capturing = false;

  @override
  void dispose() {
    _vc?.dispose();
    _title.dispose();
    _desc.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _pickCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => error = 'مفيش كاميرا متاحة على الجهاز');
        return;
      }
      final path = await Navigator.of(context).push<String>(MaterialPageRoute(
        builder: (_) => CameraRecordScreen(camera: cams.first),
      ));
      if (path != null) await _prepare(path);
    } catch (_) {
      setState(() => error = 'مش قادر أفتح الكاميرا — اتأكد من الأذونات');
    }
  }

  Future<void> _pickGallery() async {
    try {
      final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (f != null) await _prepare(f.path);
    } catch (_) {
      setState(() => error = 'مش قادر أفتح المعرض');
    }
  }

  Future<void> _prepare(String path) async {
    setState(() {
      error = null;
      progress = 'بنجهّز الفيديو…';
    });
    final f = File(path);
    final size = await f.length();
    if (size > 24 * 1024 * 1024) {
      setState(() {
        error = 'الفيديو أكبر من ٢٤ ميجا. اختار فيديو أقصر.';
        progress = '';
      });
      return;
    }
    var dur = 0;
    try {
      await _vc?.dispose();
      final vc = VideoPlayerController.file(f);
      await vc.initialize();
      _vc = vc;
      dur = vc.value.duration.inSeconds;
    } catch (_) {
      _vc = null;
    }
    setState(() {
      videoPath = path;
      durationSec = dur;
      thumb = [];
      skin = 0;
      step = 'meta';
      progress = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  Future<void> _capture() async {
    if (_capturing || !mounted) return;
    _capturing = true;
    try {
      final vc = _vc;
      if (vc != null && vc.value.isInitialized) {
        final target = vc.value.duration.inMilliseconds > 1200 ? const Duration(milliseconds: 900) : Duration.zero;
        await vc.seekTo(target);
        await vc.pause();
        await Future.delayed(const Duration(milliseconds: 400));
      }
      final ctx = _boundKey.currentContext;
      if (ctx == null) return;
      final obj = ctx.findRenderObject();
      if (obj is! RenderRepaintBoundary) return;
      final image = await obj.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return;
      final bytes = data.buffer.asUint8List();
      final s = await skinRatio(bytes);
      if (mounted) {
        setState(() {
          thumb = bytes;
          skin = s;
        });
      }
    } catch (_) {
      // لو التصوير فشل، الرفع بيكمل من غير صورة مصغّرة
    } finally {
      _capturing = false;
    }
  }

  Future<void> _publish() async {
    if (videoPath == null) return;
    setState(() {
      step = 'checking';
      progress = 'بنجهّز الصوت للفحص…';
    });
    final audio = await extractAudio(videoPath!);
    setState(() => progress = 'جاري فحص الفيديو…');
    try {
      final res = await Api.upload(
        userId: widget.app.uid,
        videoPath: videoPath!,
        title: _title.text.trim(),
        desc: _desc.text.trim(),
        tags: _tags.text.trim(),
        kind: 'tilawa',
        durationSec: durationSec,
        thumbBytes: thumb,
        audioB64: (audio['b64'] ?? '').toString(),
        rms: (audio['rms'] as num?)?.toDouble() ?? 0,
        skin: skin,
      );
      final st = (res['status'] ?? 'approved').toString();
      final rs = res['reasons'];
      setState(() {
        status = st;
        reasons = rs is List ? rs.map((e) => e.toString()).toList() : [];
        step = 'result';
      });
      final p = res['post'];
      if (st == 'approved' && p is Map) {
        widget.app.pushPost(Map<String, dynamic>.from(p));
      }
    } catch (e) {
      setState(() {
        step = 'meta';
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        title: Text(step == 'meta' ? 'تفاصيل الفيديو' : (step == 'pick' ? 'ارفع فيديو' : 'فحص الفيديو'), style: t(15, w: FontWeight.w600)),
        iconTheme: const IconThemeData(color: C.text, size: 20),
      ),
      body: SafeArea(
        top: false,
        child: switch (step) {
          'meta' => _meta(),
          'checking' => _checking(),
          'result' => _result(),
          _ => _pick(),
        },
      ),
    );
  }

  Widget _pick() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(Icons.videocam_outlined, 'سجّل من الكاميرا', 'أقصى مدة ٥ دقائق', _pickCamera),
          const SizedBox(height: 10),
          _row(Icons.photo_library_outlined, 'اختار من المعرض', 'أي مدة لحد ٢٤ ميجا', _pickGallery),
          const SizedBox(height: 18),
          Text(
            'هنفحص الفيديو قبل النشر: كلام غير مناسب، موسيقى أو أغاني، ومشاهد غير محتشمة. الفيديوهات اللي مش واضحة بتروح للمراجعة.',
            style: t(11.5, color: C.muted, h: 1.7),
          ),
          if (error != null) ...[
            const SizedBox(height: 14),
            Text(error!, style: t(12, color: C.danger)),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String sub, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.hair),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: C.text.withValues(alpha: 0.9)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t(14, w: FontWeight.w500)),
                  const SizedBox(height: 3),
                  Text(sub, style: t(11.5, color: C.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded, size: 18, color: C.muted.withValues(alpha: 0.7)),
          ],
        ),
      ),
    );
  }

  Widget _meta() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_vc != null && _vc!.value.isInitialized)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  RepaintBoundary(
                    key: _boundKey,
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox(
                          width: _vc!.value.size.width,
                          height: _vc!.value.size.height,
                          child: VideoPlayer(_vc!),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                      child: Text(clock(durationSec), style: t(10.5, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          TextField(controller: _title, maxLength: 80, style: t(14), decoration: _deco('العنوان')),
          TextField(controller: _desc, maxLines: 3, maxLength: 240, style: t(13.5), decoration: _deco('الوصف (اختياري)')),
          TextField(controller: _tags, style: t(13.5), decoration: _deco('هاشتاجات (اختياري)')),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!, style: t(12, color: C.danger)),
          ],
          const SizedBox(height: 18),
          PrimaryButton(label: 'انشر', expand: true, onTap: _publish),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                step = 'pick';
                videoPath = null;
                thumb = [];
                error = null;
              }),
              child: Text('اختار فيديو تاني', style: t(12, color: C.muted)),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: t(12.5, color: C.muted),
        filled: true,
        fillColor: C.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.hair)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: C.gold.withValues(alpha: 0.45))),
      );

  Widget _checking() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 1.8, color: C.muted)),
          const SizedBox(height: 20),
          Text(progress.isEmpty ? 'جاري فحص الفيديو…' : progress, style: t(14, w: FontWeight.w500)),
          const SizedBox(height: 6),
          Text('بنتأكد من الصوت والكلام والمشهد', style: t(12, color: C.muted)),
        ],
      ),
    );
  }

  Widget _result() {
    final approved = status == 'approved';
    final pending = status == 'pending';
    final icon = approved ? Icons.check_rounded : (pending ? Icons.schedule_rounded : Icons.close_rounded);
    final color = approved ? const Color(0xFF7FBF9B) : (pending ? C.goldSoft : C.danger);
    final title = approved ? 'تم الفحص بنجاح' : (pending ? 'الفيديو في المراجعة' : 'الفيديو عليه مشكلة');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 30),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: 0.5))),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(height: 20),
          Text(title, style: t(18, w: FontWeight.w600)),
          const SizedBox(height: 12),
          ...reasons.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(r, textAlign: TextAlign.center, style: t(12.5, color: C.muted, h: 1.6)),
              )),
          const SizedBox(height: 22),
          PrimaryButton(label: approved ? 'تم' : 'رجوع', expand: true, onTap: () => Navigator.of(context).pop()),
          if (!approved) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() {
                step = 'meta';
                reasons = [];
                status = '';
              }),
              child: Text('جرّب فيديو تاني', style: t(12, color: C.muted)),
            ),
          ],
        ],
      ),
    );
  }
}

class CameraRecordScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraRecordScreen({super.key, required this.camera});

  @override
  State<CameraRecordScreen> createState() => _CameraRecordScreenState();
}

class _CameraRecordScreenState extends State<CameraRecordScreen> {
  CameraController? _c;
  bool _ready = false;
  bool _recording = false;
  int _secs = 0;
  Timer? _timer;
  String? _err;
  static const int maxSecs = 300;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final c = CameraController(widget.camera, ResolutionPreset.medium, enableAudio: true);
    _c = c;
    try {
      await c.initialize();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _err = 'مش قادر أشغّل الكاميرا — اتأكد من الأذونات');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final c = _c;
    if (c == null || !_ready) return;
    if (_recording) {
      _timer?.cancel();
      try {
        final f = await c.stopVideoRecording();
        if (mounted) Navigator.of(context).pop(f.path);
      } catch (_) {
        if (mounted) setState(() => _recording = false);
      }
      return;
    }
    try {
      await c.startVideoRecording();
      setState(() {
        _recording = true;
        _secs = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
        if (!mounted) return;
        setState(() => _secs++);
        if (_secs >= maxSecs) {
          t.cancel();
          try {
            final f = await c.stopVideoRecording();
            if (mounted) Navigator.of(context).pop(f.path);
          } catch (_) {}
        }
      });
    } catch (_) {
      setState(() => _err = 'مش قادر أبدأ التسجيل');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_ready && _c != null)
            Center(child: CameraPreview(_c!))
          else
            Center(
              child: _err != null
                  ? Text(_err!, style: t(13))
                  : const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.muted)),
            ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _recording ? const Color(0xFFFF6B6B) : Colors.white24),
                        ),
                        child: Text('${clock(_secs)} / ${clock(maxSecs)}', style: t(12, w: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: GestureDetector(
                    onTap: _toggle,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5)),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: _recording ? 26 : 54,
                          height: _recording ? 26 : 54,
                          decoration: BoxDecoration(
                            color: _recording ? const Color(0xFFFF4D4D) : Colors.white,
                            borderRadius: BorderRadius.circular(_recording ? 6 : 40),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
