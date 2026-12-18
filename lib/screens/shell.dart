import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/screens.dart' hide ExploreScreen;
import '../design/tokens.dart';
import '../store.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'more_screens.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'upload_screen.dart';

class Shell extends StatefulWidget {
  final AppState app;
  const Shell({super.key, required this.app});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  void _go(int i) => setState(() => index = i);

  Future<void> _openUpload() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => UploadScreen(app: widget.app)));
    widget.app.refreshFeed();
    widget.app.refreshProfile();
  }

  void _openSearch() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen(app: widget.app)));
  }

  void _openLive() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LiveScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(widget.app.theme, platform: Theme.of(context).brightness);
    final pages = [
      HomeScreen(
        app: widget.app,
        tok: tok,
        onUpload: _openUpload,
        onExplore: () => _go(1),
        onSearch: _openSearch,
        onLive: _openLive,
      ),
      ExploreScreen(app: widget.app, tok: tok),
      _CompetitionsTab(tok: tok),
      ProfileScreen(app: widget.app, tok: tok, onUpload: _openUpload),
    ];
    return Scaffold(
      backgroundColor: tok.bg,
      body: IndexedStack(index: index > 1 ? index - 1 : index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: WBottomBar(
          tok: tok,
          index: index,
          onTap: (i) => i == 2 ? _openUpload() : _go(i),
          onMic: _openUpload,
        ),
      ),
    );
  }
}

class _CompetitionsTab extends StatelessWidget {
  final Tok tok;
  const _CompetitionsTab({required this.tok});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CompetitionsScreenUI(tok: tok),
    );
  }
}
