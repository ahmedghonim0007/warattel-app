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

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    // رسائل واردة
    try {
      final d = await Api.inbox(widget.app.uid);
      final list = d['chats'] is List ? d['chats'] as List : const [];
      chats = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      unreadMessages = (d['unread'] is num) ? (d['unread'] as num).toInt() : 0;
      widget.app.setUnread(unreadMessages);
    } catch (_) {}

    final handle = widget.app.handle;
    final out = <NotifItem>[];
    try {
      // متابعين جدد
      if (handle.isNotEmpty) {
        try {
          final d = await Api.followers(handle, viewerId: widget.app.uid);
          final users = d['users'] is List ? d['users'] as List : (d['followers'] is List ? d['followers'] as List : const []);
          for (final u in users) {
            if (u is! Map) continue;
            out.add(NotifItem(
              kind: NotifKind.follow,
              name: (u['name'] ?? '').toString(),
              handle: (u['handle'] ?? '').toString(),
              avatar: (u['avatar'] ?? '').toString(),
            ));
          }
        } catch (_) {}

        // إعجابات
        try {
          final d = await Api.likers(handle);
          final users = d['users'] is List ? d['users'] as List : const [];
          for (final u in users) {
            if (u is! Map) continue;
            final pid = (u['post'] ?? u['postId'] ?? '').toString();
            Map<String, dynamic>? post;
            for (final p in widget.app.myPosts) {
              if (p is Map && pid.isNotEmpty && p['id'].toString() == pid) {
                post = Map<String, dynamic>.from(p);
              }
            }
            out.add(NotifItem(
              kind: NotifKind.like,
              name: (u['name'] ?? '').toString(),
              handle: (u['handle'] ?? '').toString(),
              avatar: (u['avatar'] ?? '').toString(),
              thumb: (post?['thumb'] ?? '').toString(),
              post: post,
              at: (u['at'] is num) ? (u['at'] as num).toInt() : 0,
            ));
          }
        } catch (_) {}
      }

      // تعليقات على مقاطعي
      final posts = widget.app.myPosts.whereType<Map>().take(12).toList();
      for (final p in posts) {
        try {
          final list = await widget.app.comments(p);
          for (final c in list) {
            if (c is! Map) continue;
            final a = (c['author'] is Map) ? c['author'] as Map : const {};
            out.add(NotifItem(
              kind: NotifKind.comment,
              name: (a['name'] ?? '').toString(),
              handle: (a['handle'] ?? '').toString(),
              avatar: (a['avatar'] ?? '').toString(),
              text: (c['text'] ?? '').toString(),
              thumb: (p['thumb'] ?? '').toString(),
              post: Map<String, dynamic>.from(p),
              at: (c['at'] is num) ? (c['at'] as num).toInt() : 0,
            ));
          }
        } catch (_) {}
      }

      out.sort((a, b) => b.at.compareTo(a.at));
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

  void _open(NotifItem n) {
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
      onOpenInbox: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MessagesListScreen(app: widget.app, tok: widget.tok),
      )).then((_) => load()),
    );
  }
}
