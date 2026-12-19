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
import '../design/icons.dart';
import '../ui/ic.dart';

class UploadScreen extends StatefulWidget {
  final AppState app;
  /// 'camera' أو 'gallery' — يبدأ على طول من غير شاشة الاختيار.
  final String? initial;
  /// للاختبارات فقط: يبدأ على خطوة معيّنة وبمعاينة بديلة.
  final String? debugStep;
  final Widget? debugPreview;
  const UploadScreen({super.key, required this.app, this.initial, this.debugStep, this.debugPreview});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  String step = 'pick';
  String? videoPath;
  int durationSec = 0;
  List<int> thumb = [];
  double skin = 0;
  List<int>? coverOverride;
  String visibility = 'all';
  String? error;
  String kind = 'tilawa';

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();

  String status = '';
  List<String> reasons = [];
  String progress = '';
  double? uploadPct;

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
  void initState() {
    super.initState();
    if (widget.debugStep != null) step = widget.debugStep!;
    final i = widget.initial;
    if (i == 'camera' || i == 'gallery') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        i == 'camera' ? _pickCamera() : _pickGallery();
      });
    }
  }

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
      final res = await Navigator.of(context).push<Object>(MaterialPageRoute(
        builder: (_) => CameraRecordScreen(camera: cams.first),
      ));
      String? path;
      if (res is String) {
        path = res;
      } else if (res is Map) {
        path = res['path']?.toString();
        final k = res['kind']?.toString();
        if (k != null && k.isNotEmpty) kind = k;
      }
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

  Future<void> _pickCover() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1080);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      setState(() => coverOverride = bytes);
    } catch (_) {
      if (mounted) setState(() => error = 'مش قادر أفتح المعرض');
    }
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

  String _captionTitle(String k) {
    if (_title.text.trim().isNotEmpty) return _title.text.trim();
    final d = _cleanDesc;
    if (d.isEmpty) return _kindLabel(k);
    return d.length > 42 ? d.substring(0, 42) : d;
  }

  String _kindLabel(String k) => switch (k) {
        'adhan' => 'أذان',
        'ibtihal' => 'ابتهال',
        'inshuda' => 'إنشاد',
        _ => 'تلاوة',
      };

  Future<void> _publish() async {
    if (videoPath == null) return;
    setState(() {
      error = null;
      uploadPct = 0;
      progress = 'جاري الرفع…';
    });
    try {
      final res = await Api.upload(
        userId: widget.app.uid,
        videoPath: videoPath!,
        title: _captionTitle(kind),
        desc: _cleanDesc,
        tags: _parsedTags.join(' '),
        kind: kind,
        durationSec: durationSec,
        thumbBytes: coverOverride ?? thumb,
        visibility: visibility,
        audioB64: '',
        rms: 0,
        skin: 0,
        onProgress: (p) {
          if (mounted) setState(() => uploadPct = p);
        },
      );
      final p = res['post'];
      if (p is Map) {
        widget.app.pushPost(Map<String, dynamic>.from(p));
        if (mounted) {
          setState(() => uploadPct = null);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نشر الفيديو')));
          Navigator.of(context).pop(true);
        }
        return;
      }
      setState(() {
        uploadPct = null;
        error = (res['error'] ?? 'الرفع مكملش — جرب تاني').toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        uploadPct = null;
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
        bottom: false,
        child: step == 'meta'
            ? _meta(t)
            : Column(children: [_topBar(t, 'ارفع فيديو'), Expanded(child: _pick(t))]),
      ),
    );
  }

  Widget _topBar(Tok t, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
              child: Center(child: Wic(Ics.close, size: 14, color: t.muted, stroke: 2.0)),
            ),
          ),
          const Spacer(),
          Text(title, style: wt(15, color: t.text, w: FontWeight.w600, h: 1.2)),
          const Spacer(),
          const SizedBox(width: 30),
        ],
      ),
    );
  }

  Widget _pick(Tok t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pickRow(t, Ics.camera, 'تصوير فيديو', _pickCamera),
          const SizedBox(height: 9),
          _pickRow(t, Ics.gallery, 'رفع من المعرض', _pickGallery),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: wt(11, color: t.danger)),
          ],
        ],
      ),
    );
  }

  Widget _pickRow(Tok t, Ico ico, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: t.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.hair),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: t.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
              child: Center(child: Wic(ico, size: 21, color: t.green)),
            ),
            const SizedBox(width: 13),
            Expanded(child: Text(label, style: wt(14, color: t.text, w: FontWeight.w600, h: 1.2))),
          ],
        ),
      ),
    );
  }

  Widget _meta(Tok t) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                    child: Center(child: Wic(Ics.close, size: 14, color: t.muted, stroke: 2.0)),
                  ),
                ),
                const Spacer(),
                Text('فيديو جديد', style: wt(15, color: t.text, w: FontWeight.w600, h: 1.2)),
                const Spacer(),
                SizedBox(
                  width: 44,
                  child: Text('مسودة', textAlign: TextAlign.left, maxLines: 1, style: wt(12.5, color: t.muted, w: FontWeight.w500, h: 1.2)),
                ),
              ],
            ),
          ),
        ),
        if (uploadPct != null) _uploadBar(t),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _preview(t),
              const SizedBox(height: 14),
              _caption(t),
              const SizedBox(height: 16),
              _kindRow(t),
              const SizedBox(height: 16),
              _visibilityRow(t),
              if (error != null) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(error!, style: wt(11, color: t.danger)),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              stops: const [0.62, 1],
              colors: [t.bg, t.bg.withValues(alpha: 0.85)],
            ),
          ),
          child: GestureDetector(
            onTap: _publish,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: t.green,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: t.green.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 8))],
              ),
              child: Center(
                child: Text('نشر', style: wt(14, color: const Color(0xFF04150F), w: FontWeight.w600, h: 1.2)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _uploadBar(Tok t) {
    final pct = ((uploadPct ?? 0) * 100).clamp(0, 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('جاري الرفع', style: wt(11.5, color: t.text, w: FontWeight.w600, h: 1.2)),
              const Spacer(),
              Text('$pct%', style: wt(11.5, color: t.green, w: FontWeight.w600, h: 1.2)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  Container(color: t.surface2),
                  FractionallySizedBox(
                    widthFactor: (uploadPct ?? 0).clamp(0.0, 1.0),
                    child: Container(color: t.green),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(Tok t) {
    final vc = _vc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 296,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.hair),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (coverOverride != null)
                Image.memory(Uint8List.fromList(coverOverride!), fit: BoxFit.cover)
              else if (widget.debugPreview != null)
                widget.debugPreview!
              else if (vc != null && vc.value.isInitialized)
                RepaintBoundary(
                  key: _boundKey,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.5),
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: vc.value.size.width,
                      height: vc.value.size.height,
                      child: VideoPlayer(vc),
                    ),
                  ),
                )
              else
                ColoredBox(color: t.surface2),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0, 0.45],
                    colors: [Color(0x8C000000), Color(0x00000000)],
                  ),
                ),
              ),
              Center(
                child: GestureDetector(
                  onTap: _openPreview,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.34), shape: BoxShape.circle),
                    child: const Center(child: Wic(Ics.play, size: 16, color: Colors.white)),
                  ),
                ),
              ),
              Positioned(
                bottom: 9,
                left: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(7)),
                  child: Text(clock(durationSec), style: wt(10.5, color: Colors.white, w: FontWeight.w600, h: 1.2)),
                ),
              ),
              Positioned(
                bottom: 9,
                right: 9,
                child: GestureDetector(
                  onTap: _pickCover,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(7)),
                    child: Row(
                      children: [
                        const Wic(Ics.gallery, size: 12, color: Colors.white),
                        const SizedBox(width: 5),
                        Text('تغيير الغلاف', style: wt(10.5, color: Colors.white, w: FontWeight.w500, h: 1.2)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> get _parsedTags {
    final words = _desc.text.split(RegExp(r'\s+'));
    return words.where((w) => w.startsWith('#') && w.length > 1).map((w) => w.substring(1)).toList();
  }

  String get _cleanDesc {
    final words = _desc.text.split(RegExp(r'\s+'));
    return words.where((w) => !(w.startsWith('#') && w.length > 1)).join(' ').trim();
  }

  Widget _caption(Tok t) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.hair),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 34,
            child: TextField(
              controller: _desc,
              maxLength: 150,
              maxLines: 1,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              style: wt(12.5, color: t.text, h: 1.3),
              cursorColor: t.green,
              decoration: InputDecoration(
                isDense: true,
                counterText: '',
                border: InputBorder.none,
                hintText: 'اكتب وصفاً…',
                hintStyle: wt(12.5, color: t.dim, h: 1.3),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _parsedTags
                      .take(3)
                      .map((tag) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.green.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('#$tag', style: wt(10.5, color: t.green, w: FontWeight.w500, h: 1.2)),
                          ))
                      .toList(),
                ),
              ),
              Text('${_desc.text.length}/150', style: wt(10, color: t.dim, h: 1.2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kindRow(Tok t) {
    const kinds = <(String, String)>[
      ('tilawa', 'تلاوة'),
      ('inshuda', 'إنشاد'),
      ('ibtihal', 'ابتهال'),
      ('adhan', 'أذان'),
      ('other', 'أخرى'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(width: 38, child: Text('النوع', style: wt(11, color: t.muted, h: 1.2))),
          const SizedBox(width: 9),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...kinds.map((k) {
            final on = kind == k.$1;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: GestureDetector(
                onTap: () => setState(() => kind = k.$1),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: on ? t.green.withValues(alpha: 0.13) : t.surface2,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: on ? t.green.withValues(alpha: 0.35) : t.hair),
                  ),
                  child: Center(
                    child: Text(
                      k.$2,
                      style: wt(12, color: on ? t.green : t.muted, w: on ? FontWeight.w600 : FontWeight.w500, h: 1.2),
                    ),
                  ),
                ),
              ),
            );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool commentsOn = true;
  bool downloadsOn = false;

  Widget _visibilityRow(Tok t) {
    final label = switch (visibility) {
      'followers' => 'المتابعين فقط',
      'private' => 'أنا فقط',
      _ => 'الجميع',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => _pickVisibility(t),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          height: 52,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.hair),
          ),
          child: Row(
            children: [
              Wic(Ics.eye, size: 18, color: t.muted),
              const SizedBox(width: 11),
              Expanded(child: Text('من يشاهد', style: wt(12.5, color: t.text, w: FontWeight.w500, h: 1.2))),
              Text(label, style: wt(12, color: t.muted, h: 1.2)),
              const SizedBox(width: 6),
              Wic(Ics.chev, size: 15, color: t.muted, stroke: 1.9),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickVisibility(Tok t) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in [('all', 'الجميع'), ('followers', 'المتابعين فقط'), ('private', 'أنا فقط')])
              ListTile(
                title: Text(o.$2, style: wt(13.5, color: t.text, w: FontWeight.w500)),
                trailing: visibility == o.$1 ? Wic(Ics.check, size: 16, color: t.green) : null,
                onTap: () => Navigator.of(ctx).pop(o.$1),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => visibility = picked);
  }

  Widget _settings(Tok t) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.hair),
      ),
      child: Column(
        children: [
          _settingRow(t, Ics.eye, 'من يشاهد', trailing: Text('الجميع', style: wt(12, color: t.muted, h: 1.2))),
          _settingRow(t, Ics.comment, 'التعليقات', divider: true, trailing: _toggle(t, commentsOn, () => setState(() => commentsOn = !commentsOn))),
          _settingRow(t, Ics.download, 'السماح بالتنزيل', trailing: _toggle(t, downloadsOn, () => setState(() => downloadsOn = !downloadsOn))),
        ],
      ),
    );
  }

  Widget _settingRow(Tok t, Ico ico, String label, {Widget? trailing, bool divider = false}) {
    return Container(
      height: 48,
      decoration: divider ? BoxDecoration(border: Border(bottom: BorderSide(color: t.hair))) : null,
      child: Row(
        children: [
          Wic(ico, size: 18, color: t.muted),
          const SizedBox(width: 11),
          Expanded(child: Text(label, style: wt(12.5, color: t.text, w: FontWeight.w500, h: 1.2))),
          if (trailing != null) trailing,
          const SizedBox(width: 6),
          Wic(Ics.chev, size: 15, color: t.muted, stroke: 1.9),
        ],
      ),
    );
  }

  Widget _toggle(Tok t, bool on, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          width: 36,
          height: 21,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: on ? t.green : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: on ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: [
              Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(color: on ? const Color(0xFF04150F) : const Color(0xFF8E9F96), shape: BoxShape.circle),
              ),
            ],
          ),
        ),
      ),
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
    final icon = approved ? WGlyph.check : (pending ? WGlyph.clock : WGlyph.close);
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
            child: WIcon(icon, size: 28, color: color),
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
                    child: WIcon(WGlyph.close, size: 20, color: Colors.white),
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
                          child: WIcon(
                            v.isPlaying ? WGlyph.pause : WGlyph.play,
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
  final CameraDescription? camera;
  /// للاختبارات فقط: معاينة بديلة بدل بث الكاميرا.
  static Widget? debugPreview;
  const CameraRecordScreen({super.key, this.camera});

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
  String _kind = 'tilawa';
  bool _torch = false;

  Future<void> _toggleFlash() async {
    final c = _c;
    if (c == null) return;
    try {
      final next = !_torch;
      await c.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torch = next);
    } catch (_) {}
  }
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
      _cameras = widget.camera == null ? const [] : <CameraDescription>[widget.camera!];
    }
    if (_cameras.isEmpty && widget.camera != null) _cameras = <CameraDescription>[widget.camera!];
    _lens = widget.camera ?? (_cameras.isEmpty ? null : _cameras.first);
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
      // لو العدسة دي فشلت (أمامية غالباً) نجرّب التانية قبل ما نستسلم
      final alt = _cameras.where((e) => e.lensDirection != lens.lensDirection).toList();
      if (alt.isNotEmpty) {
        try {
          final c2 = CameraController(alt.first, ResolutionPreset.medium, enableAudio: true);
          await c2.initialize();
          if (!mounted) {
            await c2.dispose();
            return;
          }
          setState(() {
            _c = c2;
            _lens = alt.first;
            _ready = true;
            _err = null;
          });
          return;
        } catch (_) {}
      }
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
      if (mounted) Navigator.of(context).pop<Object>(null);
      return;
    }
    if (_segments.length == 1) {
      if (mounted) Navigator.of(context).pop<Object>({'path': _segments.first, 'kind': _kind});
      return;
    }
    final merged = await _merge();
    if (mounted) Navigator.of(context).pop<Object>({'path': merged ?? _segments.last, 'kind': _kind});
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
    final t = tokFor(WTheme.green);
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (CameraRecordScreen.debugPreview != null)
            CameraRecordScreen.debugPreview!
          else if (_ready && _c != null)
            _preview()
          else
            const ColoredBox(color: Color(0xFF0B0F0D)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                stops: [0, 0.26, 0.6, 1],
                colors: [Color(0xDB030504), Color(0x1A030504), Color(0x00030504), Color(0x80030504)],
              ),
            ),
          ),
          if (!_ready && _err != null)
            Center(child: Text(_err!, style: wt(13, color: Colors.white))),
          if (_finishing)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.white70)),
            ),

          // أزرار فوق
          Positioned(
            top: top + 8,
            right: 14,
            left: 14,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: _round(32, Ics.close, 15),
                ),
                const Spacer(),
                GestureDetector(onTap: _toggleFlash, behavior: HitTestBehavior.opaque, child: _round(32, Ics.flash, 16, active: _torch)),
              ],
            ),
          ),

          // كبسولة التسجيل
          Positioned(
            top: top + 14,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.32), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      clock(_secs),
                      style: wt(11.5, color: Colors.white, w: FontWeight.w600, h: 1.2).copyWith(letterSpacing: 0.4),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _recording ? const Color(0xFFFF4D4D) : Colors.white.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // تحت: الأنواع + زرار التسجيل
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chip('تلاوة', 'tilawa'),
                      const SizedBox(width: 8),
                      _chip('إنشاد', 'inshuda'),
                      const SizedBox(width: 8),
                      _chip('ابتهال', 'ibtihal'),
                      const SizedBox(width: 8),
                      _chip('أذان', 'adhan'),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _pickFromCameraGallery,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: t.surface2,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                          ),
                          child: const Center(child: Wic(Ics.gallery, size: 19, color: Colors.white)),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _toggle,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.92), width: 3),
                          ),
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: _recording ? 26 : 56,
                              height: _recording ? 26 : 56,
                              decoration: BoxDecoration(
                                color: _recording ? const Color(0xFFFF4D4D) : t.green,
                                borderRadius: BorderRadius.circular(_recording ? 6 : 40),
                                boxShadow: _recording
                                    ? null
                                    : [BoxShadow(color: t.green.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _flip,
                        behavior: HitTestBehavior.opaque,
                        child: _round(42, Ics.flip, 20, filled: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// معاينة الكاميرا: بتتقدّم على الشاشة صح، والكاميرا الأمامية بتتعرض معكوسة زي السيلفي.
  Widget _preview() {
    final c = _c;
    if (c == null) return const ColoredBox(color: Color(0xFF0B0F0D));
    final size = c.value.previewSize;
    final w = (size == null || size.width <= 0) ? 720.0 : size.width;
    final h = (size == null || size.height <= 0) ? 1280.0 : size.height;
    final long = w > h ? w : h;
    final short = w > h ? h : w;
    final front = _lens?.lensDirection == CameraLensDirection.front;
    Widget view = CameraPreview(c);
    if (front) {
      view = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
        child: view,
      );
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(width: short, height: long, child: view),
    );
  }

  Widget _round(double size, Ico ico, double iconSize, {bool filled = false, bool active = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFF17C08A) : Colors.black.withValues(alpha: filled ? 0.34 : 0.30),
      ),
      child: Center(child: Wic(ico, size: iconSize, color: active ? const Color(0xFF04150F) : Colors.white)),
    );
  }

  Widget _chip(String label, String key) {
    final on = _kind == key;
    return GestureDetector(
      onTap: () => setState(() => _kind = key),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: on ? Colors.white : const Color(0x800A0E0C),
          borderRadius: BorderRadius.circular(9),
          border: on ? null : Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Center(
          child: Text(
            label,
            style: wt(12.5, color: on ? const Color(0xFF0B0F0D) : Colors.white.withValues(alpha: 0.82), w: on ? FontWeight.w600 : FontWeight.w500, h: 1.2),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFromCameraGallery() async {
    try {
      final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (f != null && mounted) Navigator.of(context).pop(f.path);
    } catch (_) {}
  }
}
