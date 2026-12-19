import 'dart:async';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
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
  bool _micOn = true;
  int _requests = 0;
  bool _wantsJoin = false;
  bool _speakerOn = true;
  VideoPlayerController? _audioPlayer;
  String _audioUrl = '';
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
    _audioPlayer?.dispose();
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
      if (widget.isHost) {
        try {
          final rq = await Api.liveRequests(widget.hostId);
          if (mounted) setState(() => _requests = rq.length);
        } catch (_) {}
      }
      final d = await Api.liveState(userId: widget.hostId);
      if (!mounted) return;
      final l = d['live'];
      final aud = (l is Map) ? l['audio'] : null;
      final audUrl = (aud is Map) ? (aud['url'] ?? '').toString() : '';
      if (audUrl != _audioUrl) {
        _audioUrl = audUrl;
        await _playAudio(audUrl);
      }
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
    final me = members.firstWhere((m) => (m['userId'] ?? '') == widget.app.uid, orElse: () => const {});
    if (me['muted'] == true && _micOn) {
      _micOn = false;
      _rtc?.setMic(false);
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

  Future<void> _playAudio(String url) async {
    try {
      await _audioPlayer?.dispose();
      _audioPlayer = null;
      if (url.isEmpty) {
        if (mounted) setState(() {});
        return;
      }
      final full = url.startsWith('http') ? url : kBase + url;
      final c = VideoPlayerController.networkUrl(Uri.parse(full));
      await c.initialize();
      await c.setVolume(_speakerOn ? 1 : 0);
      await c.play();
      _audioPlayer = c;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _pickAudio() async {
    try {
      final res = await FilePicker.pickFiles(type: FileType.audio);
      if (res.isEmpty) return;
      final f = res.first;
      final bytes = await f.xFile.readAsBytes();
      final url = await Api.liveAudioUpload(bytes, f.name, widget.app.uid);
      await Api.liveAudioPlay(widget.app.uid, url, f.name);
      await _tick();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('الصوت مفتحش: ${e.toString().replaceFirst('ApiError: ', '')}')));
      }
    }
  }

  Future<void> _stopAudio() async {
    try {
      await Api.liveAudioStop(widget.app.uid);
      await _tick();
    } catch (_) {}
  }

  Future<void> _toggleMic() async {
    setState(() => _micOn = !_micOn);
    _rtc?.setMic(_micOn);
  }

  Future<void> _switchVideoMode() async {
    final my = members.firstWhere((m) => (m['userId'] ?? '') == widget.app.uid, orElse: () => const {});
    final cur = (my['role'] ?? (widget.isHost ? 'video' : 'audio')).toString();
    final next = cur == 'video' ? 'audio' : 'video';
    try {
      final r = await Api.liveMode(widget.hostId, widget.app.uid, next);
      if (r['error'] == 'video_full' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('٤ أشخاص بالفيديو بالفعل')));
      }
      await _tick();
    } catch (_) {}
  }

  Future<void> _askJoin() async {
    try {
      await Api.liveRequest(widget.app.uid, widget.hostId, 'audio');
      if (mounted) setState(() => _wantsJoin = true);
    } catch (_) {}
  }

  Future<void> _openRequests() async {
    final t = widget.tok;
    final list = await Api.liveRequests(widget.hostId);
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Row(
                children: [
                  Text('الطلبات', style: wt(13.5, color: t.text, w: FontWeight.w700)),
                  const Spacer(),
                  Text('${list.length}', style: wt(12, color: t.muted)),
                ],
              ),
            ),
            if (list.isEmpty)
              Padding(padding: const EdgeInsets.all(18), child: Text('مفيش طلبات دلوقتي', style: wt(12, color: t.muted)))
            else
              for (final r in list.whereType<Map>())
                ListTile(
                  title: Text((r['name'] ?? '').toString(), style: wt(12.5, color: t.text)),
                  subtitle: Text((r['role'] ?? '') == 'video' ? 'طالب كاميرا' : 'طالب صوت', style: wt(10.5, color: t.muted)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await Api.liveApprove(widget.hostId, (r['userId'] ?? '').toString(), 'audio');
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          await _tick();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(10)),
                          child: Text('قبول', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleGuestMute(Map m) async {
    final id = (m['userId'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await Api.liveMute(widget.hostId, id, !(m['muted'] == true));
      await _tick();
    } catch (_) {}
  }

  Future<void> _removeGuest(String userId) async {
    try {
      await Api.liveRemove(widget.hostId, userId);
      await _tick();
    } catch (_) {}
  }

  Future<void> _invite() async {
    final t = widget.tok;
    List<dynamic> lives = [];
    try {
      lives = await Api.liveActive();
    } catch (_) {}
    if (!mounted) return;
    final others = lives.whereType<Map>().where((l) => (l['userId'] ?? '') != widget.hostId).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('ضيف حد للبث', style: wt(13.5, color: t.text, w: FontWeight.w700)),
              ),
            ),
            if (others.isEmpty)
              Padding(padding: const EdgeInsets.all(18), child: Text('مفيش حد بيبث دلوقتي', style: wt(12, color: t.muted)))
            else
              for (final l in others)
                ListTile(
                  leading: const Wic(Ics.person, size: 18, color: Colors.grey),
                  title: Text((l['name'] ?? '').toString(), style: wt(12.5, color: t.text)),
                  subtitle: Text((l['title'] ?? '').toString(), style: wt(10.5, color: t.muted)),
                  trailing: Text('دعوة', style: wt(11.5, color: t.green, w: FontWeight.w700)),
                  onTap: () async {
                    await Api.liveApprove(widget.hostId, (l['userId'] ?? '').toString(), 'video');
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    await _tick();
                  },
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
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
    final videos = members.where((m) => (m['role'] ?? '') == 'video').toList();
    final audios = members.where((m) => (m['role'] ?? '') == 'audio').toList();
    Map spotlight = {};
    if (videos.isNotEmpty) {
      spotlight = videos.firstWhere((m) => (m['userId'] ?? '') == widget.hostId, orElse: () => videos.first);
    }
    final side = [...videos.where((m) => m != spotlight), ...audios];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: spotlight.isEmpty
                ? Container(
                    color: const Color(0xFF101614),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wic(widget.isHost ? Ics.camera : Ics.play, size: 40, color: Colors.white24),
                          const SizedBox(height: 10),
                          Text(widget.isHost ? 'شغّل الكاميرا عشان تبان للناس' : 'الفيديو المباشر هنا', style: wt(12, color: Colors.white38)),
                          if (!live) ...[
                            const SizedBox(height: 8),
                            Text('البث اتقفل', style: wt(12, color: const Color(0xFFFF8A8A))),
                          ],
                        ],
                      ),
                    ),
                  )
                : _videoFor(spotlight, big: true),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            left: 10,
            right: 10,
            child: _topBar(t),
          ),
          if (side.isNotEmpty)
            Positioned(
              top: MediaQuery.of(context).padding.top + 64,
              right: 8,
              child: Column(
                children: [
                  for (final m in side.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        width: 78,
                        height: 104,
                        child: Stack(
                          children: [
                            Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: _tile(m))),
                            if (widget.isHost && (m['role'] ?? '') != 'viewer')
                              Positioned(
                                top: 2,
                                left: 2,
                                child: GestureDetector(
                                  onTap: () => _removeGuest((m['userId'] ?? '').toString()),
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(9)),
                                    child: const Center(child: Wic(Ics.close, size: 10, color: Colors.white)),
                                  ),
                                ),
                              ),
                            if (widget.isHost && (m['role'] ?? '') != 'viewer')
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => _toggleGuestMute(m),
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: (m['muted'] == true) ? const Color(0xFFE53935) : Colors.black54,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(child: Wic((m['muted'] == true) ? Ics.close : Ics.audio, size: 11, color: Colors.white)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              children: [
                SizedBox(
                  height: 120,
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
                _controls(t),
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

  Widget _topBar(Tok t) {
    return Row(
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
        GestureDetector(
          onTap: () {
            setState(() => _speakerOn = !_speakerOn);
            _rtc?.setRemoteAudio(_speakerOn);
            _audioPlayer?.setVolume(_speakerOn ? 1 : 0);
          },
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 2),
            child: Wic(_speakerOn ? Ics.audio : Ics.close, size: 16, color: _speakerOn ? Colors.white70 : const Color(0xFFFF8A8A)),
          ),
        ),
        const SizedBox(width: 6),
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
    );
  }

  Widget _round(Ico ico, VoidCallback? onTap, {Color? bg, bool on = false}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: bg ?? Colors.white.withValues(alpha: on ? 0.28 : 0.14),
          shape: BoxShape.circle,
        ),
        child: Center(child: Wic(ico, size: 17, color: Colors.white)),
      ),
    );
  }

  Widget _controls(Tok t) {
    if (widget.isHost) {
      final my = members.firstWhere((m) => (m['userId'] ?? '') == widget.app.uid, orElse: () => const {});
      final isVideo = (my['role'] ?? 'video') == 'video';
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (isVideo) _round(Ics.flip, _rtc?.switchCamera),
            GestureDetector(
              onTap: _toggleMic,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 40,
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: _micOn ? Colors.white.withValues(alpha: 0.14) : const Color(0xFFE53935),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Wic(_micOn ? Ics.audio : Ics.close, size: 15, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(_micOn ? 'الميك شغال' : 'الميك مقفول', style: wt(11, color: Colors.white, w: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            _round(isVideo ? Ics.camera : Ics.audio, _switchVideoMode),
            _audioUrl.isEmpty
                ? _round(Ics.audio, _pickAudio)
                : GestureDetector(
                    onTap: _stopAudio,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          const Wic(Ics.play, size: 13, color: Colors.white),
                          const SizedBox(width: 6),
                          Text('بيتشغل', style: wt(11, color: Colors.white, w: FontWeight.w600)),
                          const SizedBox(width: 6),
                          const Wic(Ics.close, size: 12, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
            _round(Ics.person, _openRequests, on: _requests > 0),
            if (_requests > 0)
              Text('$_requests', style: wt(11, color: Colors.white, w: FontWeight.w700)),
            _round(Ics.plus, _invite),
            GestureDetector(
              onTap: _endLive,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 40,
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(20)),
                child: Center(child: Text('إنهاء', style: wt(12, color: Colors.white, w: FontWeight.w700))),
              ),
            ),
          ],
        ),
      );
    }
    if (myRole == 'viewer') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: _wantsJoin ? null : _askJoin,
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(color: _wantsJoin ? Colors.white24 : t.green, borderRadius: BorderRadius.circular(20)),
              child: Text(_wantsJoin ? 'طلبك اتبعت' : 'طلب الانضمام', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
            ),
          ),
        ],
      );
    }
    return const SizedBox(height: 8);
  }
}
