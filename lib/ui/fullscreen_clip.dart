import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../api.dart';
import '../design/tokens.dart';

/// الفيديو على الشاشة كلها — بيلف الموبايل أفقي وبيرجع رأسي لما تقفل.
class FullscreenClip extends StatefulWidget {
  final String videoUrl;
  final double startAt;
  const FullscreenClip({super.key, required this.videoUrl, this.startAt = 0});

  @override
  State<FullscreenClip> createState() => _FullscreenClipState();
}

class _FullscreenClipState extends State<FullscreenClip> {
  VideoPlayerController? _c;
  bool _ready = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _load();
  }

  Future<void> _load() async {
    final v = widget.videoUrl;
    if (v.isEmpty) return;
    final c = VideoPlayerController.networkUrl(Uri.parse(v.startsWith('http') ? v : kBase + v));
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      final ms = widget.startAt.round();
      if (ms > 0 && ms < c.value.duration.inMilliseconds) {
        await c.seekTo(Duration(milliseconds: ms));
      }
      await c.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {}
  }

  @override
  void dispose() {
    _c?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggle() {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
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
            else
              const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)),
            Positioned(
              top: 10,
              left: 10,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.fullscreen_exit, size: 15, color: Colors.white),
                        const SizedBox(width: 6),
                        Text('رجوع', style: wt(11.5, color: Colors.white, w: FontWeight.w500, h: 1.2)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_paused && _ready)
              const Center(
                child: Icon(Icons.play_arrow_rounded, size: 64, color: Colors.white70),
              ),
          ],
        ),
      ),
    );
  }
}
