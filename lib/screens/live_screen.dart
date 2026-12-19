import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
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
  const LiveStreamScreen({
    super.key,
    required this.app,
    required this.hostId,
    this.hostName = '',
    this.hostPicture = '',
    this.title = '',
    this.isHost = false,
    this.autoPoll = true,
    this.tok = tokGreen,
  });

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  final _text = TextEditingController();
  List<Map> comments = [];
  int viewers = 0;
  bool live = true;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    if (widget.autoPoll) {
      _poll = Timer.periodic(const Duration(seconds: 4), (_) => _tick());
      _tick();
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _tick() async {
    if (!mounted) return;
    try {
      if (!widget.isHost) await Api.liveJoin(widget.app.uid, widget.hostId);
      final d = await Api.liveState(userId: widget.hostId);
      if (!mounted) return;
      final l = d['live'];
      setState(() {
        live = l != null;
        viewers = (d['viewers'] is num) ? (d['viewers'] as num).toInt() : 0;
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

  Future<void> _endLive() async {
    try {
      await Api.liveEnd(widget.app.uid);
    } catch (_) {}
    if (mounted) Navigator.of(context).maybePop();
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
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: const Color(0xFF101614), borderRadius: BorderRadius.circular(14)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wic(widget.isHost ? Ics.camera : Ics.play, size: 34, color: Colors.white24),
                      const SizedBox(height: 10),
                      Text(
                        widget.isHost ? 'الكاميرا هتشتغل هنا' : 'الفيديو المباشر هنا',
                        style: wt(12, color: Colors.white38),
                      ),
                      if (!live) ...[
                        const SizedBox(height: 8),
                        Text('البث اتقفل', style: wt(12, color: const Color(0xFFFF8A8A))),
                      ],
                    ],
                  ),
                ),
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
