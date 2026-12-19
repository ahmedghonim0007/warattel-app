import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../ui/notifications_view.dart';
import '../ui/post_viewer.dart';
import 'chat_screen.dart';
import 'messages_list_screen.dart';
import 'people_list_page.dart';
import 'person_page.dart';

/// الإشعارات — نشاط حقيقي من الخادم: تعليقات على مقاطعي، إعجابات، وحفظ، ومتابعين جدد.
class NotificationsScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  const NotificationsScreen({super.key, required this.app, this.tok = tokGreen});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotifItem> items = [];
  List<Map> chats = [];
  int unreadMessages = 0;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  final Map<NotifItem, List<String>> _ids = {};

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final d = await Api.notifs(widget.app.uid);
      final raw = d['items'] is List ? d['items'] as List : const [];
      final rows = raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      final out = <NotifItem>[];
      _ids.clear();
      // تجميع اللي عملوا نفس الحاجة على نفس الفيديو
      final groups = <String, List<Map>>{};
      final order = <String>[];
      for (final r in rows) {
        final key = '${r['kind']}|${r['postId']}';
        if (!groups.containsKey(key)) {
          groups[key] = [];
          order.add(key);
        }
        groups[key]!.add(r);
      }
      for (final key in order) {
        final g = groups[key]!;
        final first = g.first;
        final kind = (first['kind'] ?? '').toString();
        final name = (first['name'] ?? '').toString().isEmpty ? 'موهبة' : (first['name'] ?? '').toString();
        final extra = g.length > 1 ? ' و${g.length - 1} ${g.length - 1 == 1 ? 'آخر' : 'آخرين'}' : '';
        Map<String, dynamic>? post;
        final pid = (first['postId'] ?? '').toString();
        for (final p in widget.app.myPosts) {
          if (p is Map && pid.isNotEmpty && p['id'].toString() == pid) post = Map<String, dynamic>.from(p);
        }
        final item = NotifItem(
          kind: switch (kind) {
            'like' => NotifKind.like,
            'comment' => NotifKind.comment,
            'save' => NotifKind.save,
            _ => NotifKind.follow,
          },
          name: '$name$extra',
          handle: (first['handle'] ?? '').toString(),
          avatar: (first['picture'] ?? '').toString(),
          text: (first['text'] ?? '').toString(),
          thumb: (first['thumb'] ?? first['postThumb'] ?? '').toString(),
          post: post,
          at: (first['at'] is num) ? (first['at'] as num).toInt() : 0,
        );
        _ids[item] = g.map((e) => (e['id'] ?? '').toString()).where((e) => e.isNotEmpty).toList();
        out.add(item);
      }
      if (!mounted) return;
      setState(() {
        items = out;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'مش قادرين نجيب الإشعارات';
        loading = false;
      });
    }
  }

  Future<void> _markSeen(NotifItem n) async {
    final ids = _ids[n] ?? const <String>[];
    if (ids.isEmpty) return;
    try {
      await Api.notifsSeen(widget.app.uid, ids: ids);
    } catch (_) {}
  }

  Future<void> _markAll() async {
    try {
      await Api.notifsSeen(widget.app.uid, all: true);
      await load();
    } catch (_) {}
  }

  void _open(NotifItem n) {
    _markSeen(n);
    if (n.kind == NotifKind.follow) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PeopleListPage(
          app: widget.app,
          kind: PeopleKind.followers,
          handle: widget.app.handle,
          tok: widget.tok,
        ),
      ));
      return;
    }
    if (n.post != null) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PostViewer(app: widget.app, post: n.post!, tok: widget.tok),
      ));
      return;
    }
    if (n.handle.isNotEmpty) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PersonPageScreen(app: widget.app, handle: n.handle, tok: widget.tok),
      ));
    }
  }

  Future<void> _followBack(NotifItem n) async {
    if (n.handle.isEmpty) return;
    try {
      await Api.follow(widget.app.uid, n.handle);
      if (mounted) setState(() => items = List.of(items)..remove(n));
    } catch (_) {}
  }

  Future<void> _openChat(Map chat) async {
    final id = (chat['userId'] ?? '').toString();
    if (id.isEmpty) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(
        app: widget.app,
        tok: widget.tok,
        peerId: id,
        peerName: (chat['name'] ?? '').toString(),
        peerAvatar: (chat['picture'] ?? '').toString(),
      ),
    ));
    await load();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationsView(
      tok: widget.tok,
      items: items,
      loading: loading,
      error: error,
      onRetry: load,
      onOpen: _open,
      onFollowBack: _followBack,
      chats: chats,
      unreadMessages: unreadMessages,
      onOpenChat: _openChat,
      onMarkAll: _markAll,
      onOpenInbox: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MessagesListScreen(app: widget.app, tok: widget.tok),
      )).then((_) => load()),
    );
  }
}
