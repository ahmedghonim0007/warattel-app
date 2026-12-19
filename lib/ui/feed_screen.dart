import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../widgets/reel_card.dart';
import 'ic.dart';

/// شاشة الفيديوهات (الريلز) — فيديو كامل الشاشة + تابين فوق + زر بحث.
class ReelsScreen extends StatelessWidget {
  final AppState app;
  final Tok tok;
  final VoidCallback onSearch;
  final bool visible;
  const ReelsScreen({super.key, required this.app, required this.tok, required this.onSearch, this.visible = true});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _body(visible),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(bottom: false, child: _header()),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 220) app.refreshFeed();
      },
      child: _headerRow(),
    );
  }

  Widget _headerRow() {
    return SizedBox(
      height: 40,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _tab('لك', 'foryou'),
                  const SizedBox(width: 22),
                  _tab('أتابعه', 'following'),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 2,
            child: GestureDetector(
              onTap: onSearch,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: 20,
                child: Wic(Ics.search, size: 20, color: Colors.white.withValues(alpha: 0.92), stroke: 1.9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String label, String key) {
    final on = app.tab == key;
    return GestureDetector(
      onTap: () => app.setTab(key),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: on
                ? wt(14.5, color: Colors.white, w: FontWeight.w600, h: 1.2)
                : wt(13, color: Colors.white.withValues(alpha: 0.62), w: FontWeight.w500, h: 1.2),
          ),
          const SizedBox(height: 5),
          Container(
            width: on ? 24 : 0,
            height: 2,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      ),
    );
  }

  Widget _body(bool visible) {
    if (app.posts.isEmpty) {
      return Center(
        child: app.loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 1.6, color: Colors.white.withValues(alpha: 0.5)),
              )
            : Text('لسه مفيش فيديوهات', style: wt(13, color: Colors.white.withValues(alpha: 0.55))),
      );
    }
    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: const Color(0xFF1A1A1A),
      onRefresh: () => app.refreshFeed(),
      child: PageView.builder(
      scrollDirection: Axis.vertical,
      physics: const BouncingScrollPhysics(),
      itemCount: app.posts.length,
      itemBuilder: (ctx, i) {
        final post = app.posts[i];
        if (post is! Map) return const SizedBox.shrink();
        return ReelCard(post: Map<String, dynamic>.from(post), app: app, active: visible, tok: tok);
      },
      ),
    );
  }
}
