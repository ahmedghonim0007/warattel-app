import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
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
  VideoPlayerController? _vc;
  final GlobalKey _boundKey = GlobalKey();
  bool _capturing = false;
  String? error;

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();
  String kind = 'tilawa';

  String status = '';
  List<String> reasons = [];
  String progress = '';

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
    } catch (e) {
      setState(() => error = 'مش قادر أفتح الكاميرا: تأكد من إذن الكاميرا والميكروفون');
    }
  }

  Future<void> _pickGallery() async {
    try {
      final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (f != null) await _prepare(f.path);
    } catch (e) {
      setState(() => error = 'مش قادر أفتح المعرض');
    }
  }

  Future<void> _prepare(String path) async {
    setState(() {
      error = null;
      progress = 'بنجهّز المقطع…';
    });
    final f = File(path);
    final size = await f.length();
    if (size > 24 * 1024 * 1024) {
      setState(() {
        error = 'المقطع حجمه أكبر من ٢٤ ميجا. اختار مقطع أقصر أو جودة أقل.';
        progress = '';
      });
      return;
    }
    var dur = 0;
    try {
      final c = VideoPlayerController.file(f);
      await c.initialize();
      dur = c.value.duration.inSeconds;
      await c.dispose();
    } catch (_) {}
    try {
      await _vc?.dispose();
      final vc = VideoPlayerController.file(File(path));
      await vc.initialize();
      _vc = vc;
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
        final target = vc.value.duration.inMilliseconds > 1200
            ? const Duration(milliseconds: 900)
            : Duration.zero;
        await vc.seekTo(target);
        await vc.pause();
        await Future.delayed(const Duration(milliseconds: 420));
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
        kind: kind,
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
      backgroundColor: C.bg0,
      appBar: AppBar(
        backgroundColor: C.bg0,
        elevation: 0,
        title: Text(
          step == 'pick' ? 'ارفع موهبتك' : (step == 'meta' ? 'تفاصيل المقطع' : 'فحص المقطع'),
          style: taj(16, w: FontWeight.w700),
        ),
        iconTheme: const IconThemeData(color: C.goldLite),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBgGrad),
        child: SafeArea(
          top: false,
          child: switch (step) {
            'meta' => _meta(),
            'checking' => _checking(),
            'result' => _result(),
            _ => _pick(),
          },
        ),
      ),
    );
  }

  Widget _pick() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(
            icon: Icons.videocam_rounded,
            title: 'سجّل من الكاميرا',
            sub: 'أقصى مدة ٥ دقائق',
            onTap: _pickCamera,
          ),
          const SizedBox(height: 14),
          _card(
            icon: Icons.file_upload_outlined,
            title: 'اختار من المعرض',
            sub: 'أي مدة لحد ٢٤ ميجا',
            onTap: _pickGallery,
          ),
          const SizedBox(height: 18),
          Text(
            'هنفحص المقطع قبل النشر: كلام غير مناسب، موسيقى أو أغاني، ومشاهد غير محتشمة. المقاطع اللي مش واضحة بتروح للمراجعة ومبتنشرش لوحدها.',
            style: taj(11.5, color: C.muted, h: 1.7),
          ),
          if (error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x33FF6B6B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x55FF6B6B)),
              ),
              child: Text(error!, style: taj(12, color: const Color(0xFFFFD9D9))),
            ),
          ],
        ],
      ),
    );
  }

  Widget _card({required IconData icon, required String title, required String sub, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: C.gold.withValues(alpha: 0.05),
          border: Border.all(color: C.gold.withValues(alpha: 0.42), width: 1.2),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: C.goldLite),
            const SizedBox(height: 10),
            Text(title, style: taj(15, w: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(sub, style: taj(11.5, color: C.muted)),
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
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  RepaintBoundary(
                    key: _boundKey,
                    child: SizedBox(
                      height: 190,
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
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                      child: Text(clock(durationSec), style: taj(10.5, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            maxLength: 80,
            style: taj(14, color: C.cream),
            decoration: _deco('عنوان المقطع — مثال: تلاوة سورة الرحمن'),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _desc,
            maxLines: 3,
            maxLength: 240,
            style: taj(13.5, color: C.cream),
            decoration: _deco('وصف قصير (اختياري)'),
          ),
          TextField(
            controller: _tags,
            style: taj(13.5, color: C.cream),
            decoration: _deco('هاشتاجات — مثال: تلاوة قرآن رحمن'),
          ),
          const SizedBox(height: 14),
          Text('نوع المقطع', style: taj(12.5, color: C.goldLite, w: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _kindChip('تلاوة', 'tilawa'),
              _kindChip('ابتهال', 'ibtihal'),
              _kindChip('أذان', 'adhan'),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: taj(12, color: const Color(0xFFFFB4B4))),
          ],
          const SizedBox(height: 20),
          GoldButton(label: 'انشر المقطع', icon: Icons.publish_rounded, expand: true, height: 52, onTap: _publish),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                step = 'pick';
                videoPath = null;
                thumb = [];
                error = null;
              }),
              child: Text('اختار مقطع تاني', style: taj(12, color: C.muted)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kindChip(String label, String key) {
    final active = kind == key;
    return GestureDetector(
      onTap: () => setState(() => kind = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: active ? kGoldGrad : null,
          color: active ? null : Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: C.gold.withValues(alpha: active ? 0.9 : 0.3)),
        ),
        child: Text(
          label,
          style: taj(12.5, color: active ? const Color(0xFF1A1508) : C.goldLite, w: FontWeight.w700),
        ),
      ),
    );
  }

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: taj(12.5, color: C.muted.withValues(alpha: 0.85)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: C.gold.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: C.gold.withValues(alpha: 0.65)),
        ),
      );

  Widget _checking() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 54,
            height: 54,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: C.gold),
          ),
          const SizedBox(height: 22),
          Text(progress.isEmpty ? 'جاري فحص الفيديو…' : progress, style: amiri(20)),
          const SizedBox(height: 8),
          Text(
            'بنتأكد من الصوت والكلام والمشهد قبل النشر',
            style: taj(12, color: C.muted),
          ),
        ],
      ),
    );
  }

  Widget _result() {
    final approved = status == 'approved';
    final pending = status == 'pending';
    final icon = approved ? Icons.verified_rounded : (pending ? Icons.hourglass_top_rounded : Icons.close_rounded);
    final color = approved ? C.goldLite : (pending ? const Color(0xFFE9C46A) : const Color(0xFFFF8A8A));
    final title = approved ? 'تم الفحص بنجاح' : (pending ? 'المقطع في المراجعة' : 'الفيديو عليه مشكلة');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 40, 22, 30),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color.withValues(alpha: 0.6), width: 1.4),
            ),
            child: Icon(icon, size: 42, color: color),
          ),
          const SizedBox(height: 20),
          Text(title, style: amiri(24), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ...reasons.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ' + r, textAlign: TextAlign.center, style: taj(12.5, color: C.muted, h: 1.6)),
              )),
          const SizedBox(height: 24),
          if (approved)
            GoldButton(
              label: 'شوف مقطعي',
              icon: Icons.play_arrow_rounded,
              expand: true,
              onTap: () => Navigator.of(context).pop(),
            )
          else
            GoldButton(
              label: 'رجوع',
              expand: true,
              onTap: () => Navigator.of(context).pop(),
            ),
          if (!approved) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => setState(() {
                step = 'meta';
                reasons = [];
                status = '';
              }),
              child: Text(pending ? 'تمام، هستنى المراجعة' : 'أعد المحاولة بمقطع تاني', style: taj(12, color: C.muted)),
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
    } catch (e) {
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
                  ? Text(_err!, style: taj(13, color: C.cream))
                  : const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: C.gold)),
            ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black45),
                          child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _recording ? const Color(0xFFFF6B6B) : C.gold.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          '${clock(_secs)} / ${clock(maxSecs)}',
                          style: taj(12.5, color: Colors.white, w: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 26),
                  child: GestureDetector(
                    onTap: _toggle,
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: _recording ? 28 : 60,
                          height: _recording ? 28 : 60,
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
