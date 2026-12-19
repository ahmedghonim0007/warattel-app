import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../live_rtc.dart';
import '../store.dart';
import '../util.dart';
import '../ui/ic.dart';

/// شاشة البث المباشر — للمذيع وللمشاهد. المساحة الوسطى للفيديو (طبقة الوسائط)
/// والتعليقات وعدّاد المشاهدين شغالين من السيرفر.
class LiveStreamScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  final String hostId;
  final String hostName;
  final String hostPicture;
  final String title;
  final bool isHost;
  final bool autoPoll;
  final List<Map> debugMembers;
  const LiveStreamScreen({
    super.key,
    required this.app,
    required this.hostId,
    this.hostName = '',
    this.hostPicture = '',
    this.title = '',
    this.isHost = false,
    this.autoPoll = true,
    this.debugMembers = const [],
    this.tok = tokGreen,
  });

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  final _text = TextEditingController();
  List<Map> comments = [];
  List<Map> members = [];
  String myRole = 'viewer';
  LiveRtc? _rtc;
  final Set<String> _called = {};
  int viewers = 0;
  bool live = true;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    if (widget.debugMembers.isNotEmpty) {
      members = widget.debugMembers;
      viewers = widget.debugMembers.length + 6;
    }
    if (widget.autoPoll) {
      _poll = Timer.periodic(const Duration(seconds: 4), (_) => _tick());
      _tick();
    }
  }

  @override
  void dispose() {
    _rtc?.dispose();
    for (final r in _renderers.values) {
      r.dispose();
    }
    _poll?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _tick() async {
    if (!mounted) return;
    try {
      if (!widget.isHost && myRole == 'viewer') {
        final j = await Api.liveJoin(widget.app.uid, widget.hostId);
        myRole = (j['role'] ?? 'viewer').toString();
      }
      final d = await Api.liveState(userId: widget.hostId);
      if (!mounted) return;
      final l = d['live'];
      setState(() {
        live = l != null;
        viewers = (d['viewers'] is num) ? (d['viewers'] as num).toInt() : 0;
        final mem = d['members'] is List ? d['members'] as List : const [];
        members = mem.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        _syncRtc();
        final list = d['comments'] is List ? d['comments'] as List : const [];
        comments = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } catch (_) {}
  }

  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    _text.clear();
    try {
      await Api.liveComment(widget.app.uid, widget.hostId, t);
      await _tick();
    } catch (_) {}
  }

  Future<void> _syncRtc() async {
    final uid = widget.app.uid;
    if (uid.isEmpty) return;
    final my = members.firstWhere((m) => (m['userId'] ?? '') == uid, orElse: () => const {});
    final role = widget.isHost ? 'video' : ((my['role'] ?? myRole).toString());
    if (role != 'video' && role != 'audio') return;
    if (_rtc == null) {
      _rtc = LiveRtc(myId: uid, hostId: widget.hostId, withVideo: role == 'video');
      _rtc!.onUpdate = () {
        if (mounted) setState(() {});
      };
      await _rtc!.start();
      if (mounted) setState(() {});
    }
    for (final m in members) {
      final id = (m['userId'] ?? '').toString();
      final r = (m['role'] ?? '').toString();
      if (id.isEmpty || id == uid) continue;
      if (r != 'video' && r != 'audio') continue;
      if (_called.contains(id)) continue;
      _called.add(id);
      _rtc!.callPeer(id);
    }
  }

  Future<void> _joinAs(String role) async {
    try {
      final j = await Api.liveJoin(widget.app.uid, widget.hostId);
      if (!mounted) return;
      setState(() => myRole = (j['role'] ?? role).toString());
      if ((j['role'] ?? '') != role) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(role == 'video' ? 'الفيديو كامل (٤ أشخاص) — دخلت بالصوت' : 'الصوت كامل (١٠ أشخاص) — دخلت كمشاهد'),
        ));
      }
      await _tick();
    } catch (_) {}
  }

  Future<void> _endLive() async {
    try {
      await Api.liveEnd(widget.app.uid);
    } catch (_) {}
    if (mounted) Navigator.of(context).maybePop();
  }

  final Map<String, RTCVideoRenderer> _renderers = {};

  void _ensureRenderer(String uid) {
    final stream = (uid == widget.app.uid) ? _rtc?.local : _rtc?.remote[uid];
    if (stream == null) return;
    if (stream.getVideoTracks().isEmpty) return;
    final r = _renderers[uid];
    if (r == null) {
      final nr = RTCVideoRenderer();
      nr.initialize().then((_) {
        nr.srcObject = stream;
        if (mounted) setState(() {});
      }).catchError((_) {});
      _renderers[uid] = nr;
    } else if (r.srcObject != stream) {
      r.srcObject = stream;
    }
  }

  Widget _videoFor(Map m, {bool big = false}) {
    final uid = (m['userId'] ?? '').toString();
    final role = (m['role'] ?? '').toString();
    final pic = (m['picture'] ?? '').toString();
    final url = pic.isEmpty ? '' : (pic.startsWith('http') ? pic : kBase + pic);
    if (role == 'video' && uid.isNotEmpty) {
      _ensureRenderer(uid);
      final r = _renderers[uid];
      if (r != null && r.srcObject != null) {
        return RTCVideoView(
          r,
          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
          mirror: uid == widget.app.uid,
        );
      }
    }
    if (url.isEmpty) return Center(child: Wic(Ics.person, size: big ? 40 : 26, color: Colors.white24));
    return Opacity(opacity: 0.5, child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()));
  }

  Widget _tile(Map m, {bool big = false}) {
    final role = (m['role'] ?? '').toString();
    final pic = (m['picture'] ?? '').toString();
    final url = pic.isEmpty ? '' : (pic.startsWith('http') ? pic : kBase + pic);
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: const Color(0xFF101614), borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _videoFor(m, big: big),
          Positioned(
            bottom: 6,
            right: 6,
            left: 6,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (m['name'] ?? '').toString().isEmpty ? 'موهبة' : (m['name'] ?? '').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: wt(10.5, color: Colors.white, w: FontWeight.w600),
                  ),
                ),
                Wic(role == 'video' ? Ics.camera : Ics.audio, size: 12, color: Colors.white70),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stage(Tok t) {
    final videos = members.where((m) => (m['role'] ?? '') == 'video').toList();
    final audios = members.where((m) => (m['role'] ?? '') == 'audio').toList();
    if (videos.isEmpty) {
      return Container(
        decoration: BoxDecoration(color: const Color(0xFF101614), borderRadius: BorderRadius.circular(14)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wic(widget.isHost ? Ics.camera : Ics.play, size: 34, color: Colors.white24),
              const SizedBox(height: 10),
              Text(widget.isHost ? 'شغّل الكاميرا عشان تبان للناس' : 'الفيديو المباشر هنا', style: wt(12, color: Colors.white38)),
              if (!live) ...[
                const SizedBox(height: 8),
                Text('البث اتقفل', style: wt(12, color: const Color(0xFFFF8A8A))),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: videos.length == 1
              ? _tile(videos.first, big: true)
              : GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 0.78,
                  padding: EdgeInsets.zero,
                  children: [for (final m in videos.take(4)) _tile(m)],
                ),
        ),
        if (audios.isNotEmpty)
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 6),
              children: [
                for (final m in audios)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: const Color(0xFF1D2A25),
                          child: Wic(Ics.person, size: 15, color: Colors.white54),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          (m['name'] ?? '').toString().isEmpty ? 'موهبة' : (m['name'] ?? '').toString(),
                          style: wt(10.5, color: Colors.white70),
                        ),
                        const SizedBox(width: 3),
                        Wic(Ics.audio, size: 11, color: t.green),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (!widget.isHost && myRole == 'viewer')
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => _joinAs('audio'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(20)),
                    child: Text('انضم بالصوت', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _joinAs('video'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                    child: Text('انضم بالكاميرا', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(6)),
                    child: Text('مباشر', style: wt(10.5, color: Colors.white, w: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title.isEmpty ? 'بث مباشر' : widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: wt(13, color: Colors.white, w: FontWeight.w600),
                    ),
                  ),
                  Wic(Ics.eye, size: 15, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text('$viewers', style: wt(12, color: Colors.white70)),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                      child: const Center(child: Wic(Ics.close, size: 15, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _stage(t),
              ),
            ),
            SizedBox(
              height: 150,
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                itemCount: comments.length,
                itemBuilder: (_, i) {
                  final c = comments[comments.length - 1 - i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(text: '${c['name'] ?? ''}  ', style: wt(11.5, color: t.green, w: FontWeight.w700)),
                        TextSpan(text: '${c['text'] ?? ''}', style: wt(11.5, color: Colors.white)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                      child: TextField(
                        controller: _text,
                        style: wt(12, color: Colors.white),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'اكتب تعليق…',
                          hintStyle: wt(12, color: Colors.white38),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: t.green, shape: BoxShape.circle),
                      child: const Center(child: Wic(Ics.share, size: 17, color: Colors.white)),
                    ),
                  ),
                  if (widget.isHost) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _endLive,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(20)),
                        child: Center(child: Text('إنهاء', style: wt(12, color: Colors.white, w: FontWeight.w700))),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
