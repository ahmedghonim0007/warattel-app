import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/tokens.dart';
import '../media.dart';
import '../theme.dart';
import '../store.dart';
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
  String kind = 'tilawa';

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();

  String status = '';
  List<String> reasons = [];
  String progress = '';

  VideoPlayerController? _vc;
  final GlobalKey _boundKey = GlobalKey();
  bool _capturing = false;

  Tok get tok => tokFor(widget.app.theme, platform: Theme.of(context).brightness);

  static const _kinds = <(String, String)>[
    ('tilawa', 'تلاوة'),
    ('ibtihal', 'ابتهال'),
    ('adhan', 'أذان'),
    ('inshuda', 'إنشودة'),
    ('dawai', 'دعوي'),
    ('other', 'أخرى'),
  ];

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
    var finalKind = kind;
    if (kind == 'other') {
      setState(() => progress = 'بنحدد نوع المقطع…');
      try {
        final c = await Api.classify((audio['b64'] ?? '').toString());
        final k = (c['kind'] ?? '').toString();
        if (k.isNotEmpty) finalKind = k;
      } catch (_) {
        finalKind = 'tilawa';
      }
    }
    setState(() => progress = 'جاري فحص الفيديو…');
    try {
      final res = await Api.upload(
        userId: widget.app.uid,
        videoPath: videoPath!,
        title: _title.text.trim(),
        desc: _desc.text.trim(),
        tags: _tags.text.trim(),
        kind: finalKind,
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
    final t = tok;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Icon(Icons.arrow_forward_rounded, size: 18, color: t.text),
                  ),
                  const Spacer(),
                  Text(
                    step == 'meta'
                        ? 'تفاصيل المقطع'
                        : (step == 'pick' ? 'ارفع فيديو' : (step == 'result' ? 'نتيجة الفحص' : 'فحص الفيديو')),
                    style: wt(13, color: t.text, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (step) {
                'meta' => _meta(t),
                'checking' => _checking(t),
                'result' => _result(t),
                _ => _pick(t),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _pick(Tok t) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
      children: [
        GestureDetector(
          onTap: _pickGallery,
          child: Container(
            height: 92,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: t.gold.withValues(alpha: 0.5)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.video_file_outlined, size: 24, color: t.gold),
                const SizedBox(height: 6),
                Text('اختار فيديو من الجهاز', style: wt(10.5, color: t.text, w: FontWeight.w500)),
                const SizedBox(height: 2),
                Text('لحد ٢٤ ميجا', style: wt(8.5, color: t.muted)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _pickCamera,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: t.hair),
            ),
            child: Row(
              children: [
                Icon(Icons.videocam_outlined, size: 16, color: t.gold),
                const SizedBox(width: 6),
                Text('سجّل من الكاميرا', style: wt(10.5, color: t.text)),
                const Spacer(),
                Text('أقصى مدة ٥ دقائق', style: wt(8.5, color: t.muted)),
                const SizedBox(width: 4),
                Icon(Icons.chevron_left_rounded, size: 15, color: t.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.gold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: t.gold.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: t.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'هنفحص الفيديو قبل النشر: كلام غير مناسب، موسيقى أو أغاني، ومشاهد غير محتشمة. الفيديوهات اللي مش واضحة بتروح للمراجعة.',
                  style: wt(9.5, color: t.text.withValues(alpha: 0.9), h: 1.7),
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(error!, style: wt(10, color: t.danger)),
        ],
      ],
    );
  }

  Widget _meta(Tok t) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
      children: [
        if (_vc != null && _vc!.value.isInitialized)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                RepaintBoundary(
                  key: _boundKey,
                  child: SizedBox(
                    height: 170,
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
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                    child: Text(clock(durationSec), style: wt(9, color: Colors.white)),
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _openPreview,
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.45),
                          border: Border.all(color: Colors.white70),
                        ),
                        child: const Icon(Icons.play_arrow_rounded, size: 26, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        _field(t, _title, 'عنوان المقطع'),
        const SizedBox(height: 8),
        _field(t, _desc, 'وصف مختصر (اختياري)', lines: 3),
        const SizedBox(height: 8),
        _field(t, _tags, 'هاشتاجات (اختياري)'),
        const SizedBox(height: 14),
        Text('نوع المقطع', style: wt(11, color: t.text, w: FontWeight.w700)),
        const SizedBox(height: 7),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _kinds
              .map((k) => Padding(
                    padding: const EdgeInsets.only(left: 0),
                    child: GestureDetector(
                      onTap: () => setState(() => kind = k.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: kind == k.$1 ? t.green : t.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: kind == k.$1 ? t.green : t.hair),
                        ),
                        child: Text(
                          k.$2,
                          style: wt(10, color: kind == k.$1 ? Colors.white : t.muted, w: FontWeight.w500),
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.gold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: t.gold.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: t.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'يجب أن يكون المحتوى مناسباً وموثقاً مع تطبيق قواعد النشر في ورتل.',
                  style: wt(9.5, color: t.text.withValues(alpha: 0.9), h: 1.6),
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error!, style: wt(10, color: t.danger)),
        ],
        const SizedBox(height: 14),
        WPrimaryButton(label: 'نشر', tok: t, icon: Icons.send_rounded, onTap: _publish, height: 40),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              step = 'pick';
              videoPath = null;
              thumb = [];
              error = null;
            }),
            child: Text('اختار فيديو تاني', style: wt(10, color: t.muted)),
          ),
        ),
      ],
    );
  }

  void _openPreview() {
    final path = videoPath;
    if (path == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PreviewPage(path: path, tok: tok),
    ));
  }

  Widget _field(Tok t, TextEditingController c, String hint, {int lines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: t.hair),
      ),
      child: TextField(
        controller: c,
        maxLines: lines,
        style: wt(10.5, color: t.text),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: wt(10.5, color: t.muted),
        ),
      ),
    );
  }

  Widget _checking(Tok t) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: t.muted)),
          const SizedBox(height: 16),
          Text(progress.isEmpty ? 'جاري فحص الفيديو…' : progress, style: wt(12, color: t.text, w: FontWeight.w500)),
          const SizedBox(height: 6),
          Text('بنتأكد من الصوت والكلام والمشهد', style: wt(10, color: t.muted)),
        ],
      ),
    );
  }

  Widget _result(Tok t) {
    final approved = status == 'approved';
    final pending = status == 'pending';
    final icon = approved ? Icons.check_rounded : (pending ? Icons.schedule_rounded : Icons.close_rounded);
    final color = approved ? t.green : (pending ? t.gold : t.danger);
    final title = approved ? 'تم الفحص بنجاح' : (pending ? 'الفيديو في المراجعة' : 'الفيديو عليه مشكلة');
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: 0.55))),
            child: Icon(icon, size: 28, color: color),
          ),
        ),
        const SizedBox(height: 16),
        Center(child: Text(title, style: wt(14, color: t.text, w: FontWeight.w700))),
        const SizedBox(height: 10),
        ...reasons.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(r, textAlign: TextAlign.center, style: wt(10.5, color: t.muted, h: 1.7)),
            )),
        const SizedBox(height: 18),
        WPrimaryButton(label: approved ? 'تم' : 'رجوع', tok: t, onTap: () => Navigator.of(context).maybePop(), height: 40),
        if (!approved) ...[
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                step = 'meta';
                reasons = [];
                status = '';
              }),
              child: Text('جرّب فيديو تاني', style: wt(10, color: t.muted)),
            ),
          ),
        ],
      ],
    );
  }
}
/// مشغّل المعاينة: تشغيل وتمرير للأمام والخلف قبل النشر.
class _PreviewPage extends StatefulWidget {
  final String path;
  final Tok tok;
  const _PreviewPage({required this.path, required this.tok});

  @override
  State<_PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<_PreviewPage> {
  VideoPlayerController? _c;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final c = VideoPlayerController.file(File(widget.path));
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      if (!mounted) return;
      setState(() => _ready = true);
      await c.play();
    } catch (_) {}
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    final c = _c;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: const Icon(Icons.close_rounded, size: 20, color: Colors.white),
                  ),
                  const Spacer(),
                  Text('معاينة المقطع', style: wt(12, color: Colors.white, w: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: _ready && c != null
                    ? GestureDetector(
                        onTap: () => setState(() {
                          if (c.value.isPlaying) {
                            c.pause();
                          } else {
                            c.play();
                          }
                        }),
                        child: AspectRatio(
                          aspectRatio: c.value.size.width == 0 ? 9 / 16 : c.value.size.width / c.value.size.height,
                          child: VideoPlayer(c),
                        ),
                      )
                    : const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: Colors.white38)),
              ),
            ),
            if (_ready && c != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: c,
                  builder: (ctx, v, _) {
                    final total = v.duration.inMilliseconds <= 0 ? 1 : v.duration.inMilliseconds;
                    final pos = v.position.inMilliseconds.clamp(0, total);
                    return Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() {
                            if (v.isPlaying) {
                              c.pause();
                            } else {
                              c.play();
                            }
                          }),
                          child: Icon(
                            v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: pos.toDouble(),
                            min: 0,
                            max: total.toDouble(),
                            activeColor: t.gold,
                            inactiveColor: Colors.white24,
                            onChanged: (val) => c.seekTo(Duration(milliseconds: val.round())),
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${clock(pos ~/ 1000)} / ${clock(v.duration.inSeconds)}',
                            style: wt(9, color: Colors.white70),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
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
  CameraDescription? _lens;
  List<CameraDescription> _cameras = const [];
  bool _ready = false;
  bool _recording = false;
  bool _switching = false;
  bool _finishing = false;
  int _secs = 0;
  Timer? _timer;
  String? _err;
  final List<String> _segments = [];
  static const int maxSecs = 300;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    try {
      _cameras = await availableCameras();
    } catch (_) {
      _cameras = <CameraDescription>[widget.camera];
    }
    if (_cameras.isEmpty) _cameras = <CameraDescription>[widget.camera];
    _lens = widget.camera;
    await _open();
  }

  Future<void> _open() async {
    final lens = _lens;
    if (lens == null) return;
    try {
      final c = CameraController(lens, ResolutionPreset.medium, enableAudio: true);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _c = c;
        _ready = true;
        _err = null;
      });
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

  /// يقلب بين الكاميرا الأمامية والخلفية — ولو بيسجل بيقطع الجزء الحالي
  /// ويكمّل على الكاميرا التانية، وبعدين الأجزاء بتتلزق في فيديو واحد.
  Future<void> _flip() async {
    if (_switching || _finishing) return;
    setState(() => _switching = true);
    try {
      final wasRecording = _recording;
      if (wasRecording) {
        try {
          final f = await _c?.stopVideoRecording();
          if (f != null) _segments.add(f.path);
        } catch (_) {}
      }
      final front = _lens?.lensDirection == CameraLensDirection.front;
      final wanted = front ? CameraLensDirection.back : CameraLensDirection.front;
      final next = _cameras.where((e) => e.lensDirection == wanted);
      if (next.isEmpty) {
        if (wasRecording) await _c?.startVideoRecording();
        setState(() => _switching = false);
        return;
      }
      final old = _c;
      _c = null;
      _ready = false;
      setState(() {});
      try {
        await old?.dispose();
      } catch (_) {}
      _lens = next.first;
      await _open();
      if (wasRecording) {
        try {
          await _c?.startVideoRecording();
        } catch (_) {
          if (mounted) setState(() => _recording = false);
        }
      }
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  Future<void> _toggle() async {
    final c = _c;
    if (c == null || !_ready || _switching) return;
    if (_recording) {
      _timer?.cancel();
      setState(() => _recording = false);
      try {
        final f = await c.stopVideoRecording();
        _segments.add(f.path);
      } catch (_) {}
      await _finish();
      return;
    }
    try {
      await c.startVideoRecording();
      setState(() {
        _recording = true;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
        if (!mounted) return;
        setState(() => _secs++);
        if (_secs >= maxSecs) {
          t.cancel();
          setState(() => _recording = false);
          try {
            final f = await c.stopVideoRecording();
            _segments.add(f.path);
          } catch (_) {}
          await _finish();
        }
      });
    } catch (_) {
      setState(() => _err = 'مش قادر أبدأ التسجيل');
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    if (_segments.isEmpty) {
      if (mounted) Navigator.of(context).pop<String>(null);
      return;
    }
    if (_segments.length == 1) {
      if (mounted) Navigator.of(context).pop<String>(_segments.first);
      return;
    }
    final merged = await _merge();
    if (mounted) Navigator.of(context).pop<String>(merged ?? _segments.last);
  }

  Future<String?> _merge() async {
    try {
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final list = File('${dir.path}/warattel_concat_$stamp.txt');
      final out = '${dir.path}/warattel_rec_$stamp.mp4';
      await list.writeAsString(_segments.map((e) => "file '$e'").join('\n'));
      final copy = await FFmpegKit.execute(
        '-y -f concat -safe 0 -i "${list.path}" -c copy "$out"',
      );
      if (ReturnCode.isSuccess(await copy.getReturnCode()) && await File(out).exists()) {
        return out;
      }
      final re = await FFmpegKit.execute(
        '-y -f concat -safe 0 -i "${list.path}" -c:v libx264 -preset veryfast -c:a aac "$out"',
      );
      if (ReturnCode.isSuccess(await re.getReturnCode()) && await File(out).exists()) {
        return out;
      }
      return null;
    } catch (_) {
      return null;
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
          if (_finishing)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.white70)),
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
                if (_segments.isNotEmpty && _recording)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'بيتسجل على ${_segments.length + 1} أجزاء — هيتجمعوا في فيديو واحد',
                      style: t(11, color: Colors.white70),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: _flip,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black45,
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(Icons.cameraswitch_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 26),
                      GestureDetector(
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
                      const SizedBox(width: 26),
                      const SizedBox(width: 46),
                    ],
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
