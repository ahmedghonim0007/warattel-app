import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'api.dart';

/// طبقة الصوت والصورة للغرفة: كل مشارك بيفتح اتصال مباشر مع اللي معاه في الغرفة،
/// والإشارات بتمر عن طريق الـWorker. مجاني بالكامل — STUN بس من غير أي خدمة مدفوعة.
class LiveRtc {
  LiveRtc({required this.myId, required this.hostId, required this.withVideo});

  final String myId;
  final String hostId;
  final bool withVideo;

  MediaStream? local;
  final Map<String, RTCPeerConnection> peers = {};
  final Map<String, MediaStream> remote = {};

  void Function()? onUpdate;

  int _since = 0;
  Timer? _poll;
  bool _started = false;

  static const List<Map<String, dynamic>> _ice = [
    {'urls': 'stun:stun.cloudflare.com:3478'},
    {'urls': 'stun:stun.l.google.com:19302'},
  ];

  Future<void> start() async {
    if (_started) return;
    _started = true;
    local = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': withVideo
          ? {'facingMode': 'user', 'width': {'ideal': 640}, 'height': {'ideal': 360}, 'frameRate': {'ideal': 15}}
          : false,
    });
    onUpdate?.call();
    _poll = Timer.periodic(const Duration(seconds: 2), (_) => _tick());
  }

  Future<RTCPeerConnection> _peerFor(String peerId) async {
    final existing = peers[peerId];
    if (existing != null) return existing;
    final pc = await createPeerConnection({'iceServers': _ice, 'sdpSemantics': 'unified-plan'});
    peers[peerId] = pc;
    final l = local;
    if (l != null) {
      for (final t in l.getTracks()) {
        await pc.addTrack(t, l);
      }
    }
    pc.onIceCandidate = (c) {
      if (c.candidate == null) return;
      Api.liveSignal(myId, peerId, {'ice': c.candidate, 'mid': c.sdpMid, 'index': c.sdpMLineIndex}).catchError((_) => <String, dynamic>{});
    };
    pc.onTrack = (e) {
      if (e.streams.isNotEmpty) {
        remote[peerId] = e.streams.first;
        onUpdate?.call();
      }
    };
    return pc;
  }

  Future<void> callPeer(String peerId) async {
    try {
      final pc = await _peerFor(peerId);
      final offer = await pc.createOffer();
      await pc.setLocalDescription(offer);
      await Api.liveSignal(myId, peerId, {'offer': offer.sdp, 'type': offer.type, 'video': withVideo});
    } catch (_) {}
  }

  Future<void> _tick() async {
    try {
      final msgs = await Api.liveSignals(myId, _since);
      for (final m in msgs) {
        if (m is! Map) continue;
        final at = (m['at'] is num) ? (m['at'] as num).toInt() : 0;
        if (at > _since) _since = at;
        final from = (m['from'] ?? '').toString();
        final data = m['data'];
        if (from.isEmpty || data is! Map) continue;
        await _handle(from, Map<String, dynamic>.from(data));
      }
    } catch (_) {}
  }

  Future<void> _handle(String from, Map<String, dynamic> data) async {
    try {
      final pc = await _peerFor(from);
      if (data['offer'] != null) {
        await pc.setRemoteDescription(RTCSessionDescription(data['offer'].toString(), 'offer'));
        final answer = await pc.createAnswer();
        await pc.setLocalDescription(answer);
        await Api.liveSignal(myId, from, {'answer': answer.sdp, 'type': answer.type});
      } else if (data['answer'] != null) {
        await pc.setRemoteDescription(RTCSessionDescription(data['answer'].toString(), 'answer'));
      } else if (data['ice'] != null) {
        final c = data['ice'];
        if (c is Map) {
          await pc.addCandidate(RTCIceCandidate(
            c['candidate']?.toString(),
            (c['sdpMid'] ?? data['mid'])?.toString(),
            (c['sdpMLineIndex'] ?? data['index'] ?? 0) as int,
          ));
        }
      }
    } catch (_) {}
  }

  Future<void> switchCamera() async {
    final l = local;
    if (l == null) return;
    final tracks = l.getVideoTracks();
    if (tracks.isEmpty) return;
    try {
      await Helper.switchCamera(tracks.first);
    } catch (_) {}
  }

  void setMic(bool on) {
    final l = local;
    if (l == null) return;
    for (final t in l.getAudioTracks()) {
      t.enabled = on;
    }
  }

  void setRemoteAudio(bool on) {
    for (final stream in remote.values) {
      for (final t in stream.getAudioTracks()) {
        t.enabled = on;
      }
    }
  }

  Future<void> dispose() async {
    _poll?.cancel();
    for (final pc in peers.values) {
      try {
        await pc.close();
      } catch (_) {}
    }
    peers.clear();
    remote.clear();
    try {
      await local?.dispose();
    } catch (_) {}
    local = null;
  }
}
