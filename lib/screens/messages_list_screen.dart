import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../ui/ic.dart';
import 'chat_screen.dart';

/// قايمة الرسايل — كل اللي بعتولك رسايل، ومن هنا بتفتح محادثة مع أي حد فيهم.
class MessagesListScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  const MessagesListScreen({super.key, required this.app, this.tok = tokGreen});

  @override
  State<MessagesListScreen> createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends State<MessagesListScreen> {
  List<Map> chats = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final d = await Api.inbox(widget.app.uid);
      final list = d['chats'] is List ? d['chats'] as List : const [];
      final rows = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      final unread = (d['unread'] is num) ? (d['unread'] as num).toInt() : 0;
      widget.app.setUnread(unread);
      if (!mounted) return;
      setState(() {
        chats = rows;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'مش قادرين نجيب الرسايل';
        loading = false;
      });
    }
  }

  Future<void> _open(Map c) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(
        app: widget.app,
        tok: widget.tok,
        peerId: (c['userId'] ?? '').toString(),
        peerName: (c['name'] ?? '').toString(),
        peerAvatar: (c['picture'] ?? '').toString(),
      ),
    ));
    await load();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    return Scaffold(
      backgroundColor: t.bg,
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                    child: Center(child: Wic(Ics.back, size: 18, color: t.text)),
                  ),
                ),
                const Spacer(),
                Text('الرسائل', style: wt(16, color: t.text, w: FontWeight.w700)),
                const Spacer(),
                const SizedBox(width: 34),
              ],
            ),
          ),
          Expanded(child: _body(t)),
        ],
      ),
    );
  }

  Widget _body(Tok t) {
    if (loading) {
      return Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: t.muted)));
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, style: wt(12.5, color: t.muted)),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: load,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.hair)),
                child: Text('حاول تاني', style: wt(12, color: t.text, w: FontWeight.w500)),
              ),
            ),
          ],
        ),
      );
    }
    if (chats.isEmpty) {
      return Center(child: Text('مفيش رسايل لسه', style: wt(12.5, color: t.muted)));
    }
    return RefreshIndicator(
      color: t.green,
      backgroundColor: t.surface,
      onRefresh: load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: chats.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: t.hair, indent: 66),
        itemBuilder: (_, i) {
          final c = chats[i];
          final unread = ((c['unread'] ?? 0) as num).toInt();
          final pic = (c['picture'] ?? '').toString();
          final url = pic.isEmpty ? '' : (pic.startsWith('http') ? pic : kBase + pic);
          return InkWell(
            onTap: () => _open(c),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: t.surface2),
                    clipBehavior: Clip.antiAlias,
                    child: url.isEmpty
                        ? Center(child: Wic(Ics.person, size: 20, color: t.muted))
                        : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Wic(Ics.person, size: 20, color: t.muted))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (c['name'] ?? '').toString().isEmpty ? 'موهبة' : (c['name'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: wt(13, color: t.text, w: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          (c['text'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: wt(11.5, color: unread > 0 ? t.text : t.muted),
                        ),
                      ],
                    ),
                  ),
                  if (unread > 0)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      constraints: const BoxConstraints(minWidth: 18),
                      decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(10)),
                      child: Text('$unread', textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700, height: 1.3)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
