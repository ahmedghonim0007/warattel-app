import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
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
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => UploadScreen(app: widget.app)),
    );
    widget.app.refreshFeed();
    widget.app.refreshProfile();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(app: widget.app, onUpload: _openUpload, onExplore: () => _go(1)),
      ExploreScreen(app: widget.app),
      SavedScreen(app: widget.app),
      ProfileScreen(app: widget.app, onUpload: _openUpload),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: _NavBar(
        index: index,
        onSelect: _go,
        onCamera: _openUpload,
      ),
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
      decoration: BoxDecoration(
        color: const Color(0xFF061A14),
        border: Border(top: BorderSide(color: C.gold.withValues(alpha: 0.22), width: 1)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 20, offset: const Offset(0, -6))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              _item(0, Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
              _item(1, Icons.explore_outlined, Icons.explore_rounded, 'استكشاف'),
              _camera(),
              _item(2, Icons.bookmark_border_rounded, Icons.bookmark_rounded, 'محفوظات'),
              _item(3, Icons.person_outline_rounded, Icons.person_rounded, 'ملفي'),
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 3,
              width: active ? 20 : 0,
              decoration: BoxDecoration(gradient: kGoldGrad, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(height: 7),
            Icon(active ? activeIcon : icon, size: 21, color: active ? C.goldLite : C.muted.withValues(alpha: 0.85)),
            const SizedBox(height: 3),
            Text(
              label,
              style: taj(10, color: active ? C.goldLite : C.muted.withValues(alpha: 0.85), w: active ? FontWeight.w700 : FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _camera() {
    return Expanded(
      child: GestureDetector(
        onTap: onCamera,
        child: Center(
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF1B5C49), Color(0xFF0B3226)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: C.gold.withValues(alpha: 0.85), width: 1.6),
              boxShadow: [BoxShadow(color: C.gold.withValues(alpha: 0.32), blurRadius: 16, spreadRadius: 1)],
            ),
            child: const Icon(Icons.videocam_rounded, color: C.goldLite, size: 24),
          ),
        ),
      ),
    );
  }
}
