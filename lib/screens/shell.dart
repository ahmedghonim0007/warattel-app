import 'dart:async';
import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../ui/add_sheet.dart';
import '../ui/feed_screen.dart';
import '../ui/nav.dart';
import '../ui/talents_screen.dart';
import 'profile_screen.dart';
import 'home_main.dart';
import 'notifications_screen.dart';
import 'pre_live_screen.dart';
import 'search_screen.dart';
import 'upload_screen.dart';

class Shell extends StatefulWidget {
  final AppState app;
  final int initialIndex;
  const Shell({super.key, required this.app, this.initialIndex = 0});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int index = widget.initialIndex;
  bool addOpen = false;
  Timer? _unreadTimer;

  @override
  void initState() {
    super.initState();
    widget.app.refreshUnread();
    _unreadTimer = Timer.periodic(const Duration(seconds: 45), (_) => widget.app.refreshUnread());
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    super.dispose();
  }

  void _go(int i) {
    if (i == index && i == 0) {
      widget.app.refreshFeed();
      return;
    }
    setState(() {
      index = i;
      addOpen = false;
    });
  }

  Future<void> _openUpload({String? initial}) async {
    setState(() => addOpen = false);
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => UploadScreen(app: widget.app, initial: initial),
    ));
    widget.app.refreshFeed();
    widget.app.refreshProfile();
  }

  void _openSearch() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen(app: widget.app)));
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.app.tokForPlatform(Theme.of(context).brightness);
    final pages = [
      HomeMain(app: widget.app, tok: tok, onGo: _go, onSearch: _openSearch),
      ReelsScreen(app: widget.app, tok: tok, onSearch: _openSearch, visible: index == 1),
      TalentsScreen(app: widget.app, tok: tok),
      NotificationsScreen(app: widget.app, tok: tok),
      ProfileScreen(app: widget.app, tok: tok, onUpload: () => _openUpload()),
    ];
    final pageIndex = switch (index) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 4,
    };
    return Scaffold(
      backgroundColor: tok.bg,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(child: IndexedStack(index: pageIndex, children: pages)),
          if (addOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => addOpen = false),
                child: const SheetScrim(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AddSheet(
                tok: tok,
                onCamera: () => _openUpload(initial: 'camera'),
                onGallery: () => _openUpload(initial: 'gallery'),
                onLive: () {
                  setState(() => addOpen = false);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PreLiveScreen(app: widget.app, tok: tok),
                  ));
                },
                onClose: () => setState(() => addOpen = false),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: WNav(
        tok: tok,
        index: index,
        addOpen: addOpen,
        onAdd: () => setState(() => addOpen = !addOpen),
        onTap: (i) => _go(i),
        avatarUrl: (widget.app.me?['avatar'] ?? '').toString(),
        badge: widget.app.unread,
      ),
    );
  }
}
