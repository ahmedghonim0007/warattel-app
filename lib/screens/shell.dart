import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'more_screens.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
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
    final pages = [
      HomeScreen(app: widget.app, onUpload: _openUpload, onExplore: () => _go(1), onSearch: _openSearch, onLive: _openLive),
      ExploreScreen(app: widget.app),
      SavedScreen(app: widget.app),
      ProfileScreen(app: widget.app, onUpload: _openUpload),
    ];
    return Scaffold(
      backgroundColor: C.bg,
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: _NavBar(index: index, onSelect: _go, onCamera: _openUpload),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final void Function(int) onSelect;
  final VoidCallback onCamera;
  const _NavBar({required this.index, required this.onSelect, required this.onCamera});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.bg,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Column(
            children: [
              Container(height: 1, color: C.hair),
              Expanded(
                child: Row(
                  children: [
                    _item(0, Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
                    _item(1, Icons.explore_outlined, Icons.explore_rounded, 'استكشاف'),
                    _center(),
                    _item(2, Icons.bookmark_border_rounded, Icons.bookmark_rounded, 'محفوظات'),
                    _item(3, Icons.person_outline_rounded, Icons.person_rounded, 'ملفي'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon, IconData activeIcon, String label) {
    final active = index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 21, color: active ? C.text : C.muted),
            const SizedBox(height: 4),
            Text(label, style: t(10, color: active ? C.text : C.muted, w: active ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _center() {
    return Expanded(
      child: GestureDetector(
        onTap: onCamera,
        child: Center(
          child: Container(
            width: 44,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF16342B),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: C.gold.withValues(alpha: 0.35)),
            ),
            child: const Icon(Icons.add_rounded, size: 20, color: C.text),
          ),
        ),
      ),
    );
  }
}
