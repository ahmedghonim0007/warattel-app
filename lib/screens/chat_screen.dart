import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../ui/ic.dart';

/// محادثة بسيطة بين شخصين — نص دلوقتي، وباقي الأنواع بعدين.
class ChatScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  final String peerId;
  final String peerName;
  final String peerAvatar;
  final String initialText;
  const ChatScreen({
    super.key,
    required this.app,
    required this.tok,
    required this.peerId,
    required this.peerName,
    this.peerAvatar = '',
    this.initialText = '',
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  List<dynamic> _items = [];
  bool _busy = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    if (widget.initialText.isNotEmpty) _text.text = widget.initialText;
    _load();
    _poll = Timer.periodic(const Duration(seconds: 8), (_) => _load());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await Api.messages(widget.app.uid, widget.peerId);
      if (mounted) setState(() => _items = list);
    } catch (_) {}
  }

  Future<void> _send() async {
    final v = _text.text.trim();
    if (v.isEmpty) return;
    setState(() => _busy = true);
    try {
      await Api.sendMessage(widget.app.uid, widget.peerId, v);
      _text.clear();
      await _load();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرسالة مبعتهاش، جرّب تاني')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(icon: Wic(Ics.back, size: 18, color: t.text), onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.peerName.isEmpty ? 'رسالة' : widget.peerName, style: wt(13.5, color: t.text, w: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _items.isEmpty
                  ? Center(child: Text('ابعت أول رسالة', style: wt(12, color: t.muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      itemCount: _items.length,
                      itemBuilder: (ctx, i) {
                        final m = _items[i] is Map ? _items[i] as Map : {};
                        final mine = (m['from'] ?? '') == widget.app.uid;
                        return Align(
                          alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                            decoration: BoxDecoration(
                              color: mine ? t.green : t.surface2,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              (m['text'] ?? '').toString(),
                              style: wt(12.5, color: mine ? Colors.white : t.text, h: 1.5),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.hair))),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      decoration: BoxDecoration(
                        color: t.surface2,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: t.hair),
                      ),
                      child: TextField(
                        controller: _text,
                        style: wt(12.5, color: t.text),
                        cursorColor: t.green,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'اكتب رسالة…',
                          hintStyle: wt(12, color: t.dim),
                          contentPadding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _busy ? null : _send,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(20)),
                      child: Center(child: Wic(Ics.share, size: 17, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
