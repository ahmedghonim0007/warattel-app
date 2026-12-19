import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../widgets/reel_card.dart';
import '../design/icons.dart';
import '../features.dart';

class HomeScreen extends StatelessWidget {
  final AppState app;
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  final VoidCallback onSearch;
  final VoidCallback onLive;
  final Tok tok;
  const HomeScreen({
    super.key,
    required this.app,
    required this.onUpload,
    required this.onExplore,
    required this.onSearch,
    required this.onLive,
    this.tok = tokGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(),
            Expanded(child: _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Row(
        children: [
          Wordmark(tok: tok, size: 19),
          const SizedBox(width: 14),
          _tab('لك', 'foryou'),
          const SizedBox(width: 14),
          _tab('متابعة', 'following'),
          const Spacer(),
          if (kLiveEnabled) ...[
            _iconLabel(WGlyph.live, 'مباشر', onLive),
            const SizedBox(width: 14),
          ],
          _iconLabel(WGlyph.search, 'عدسة البحث', onSearch),
        ],
      ),
    );
  }

  Widget _tab(String label, String key) {
    final active = app.tab == key;
    return GestureDetector(
      onTap: () => app.setTab(key),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            label,
            style: wt(12.5, color: active ? tok.text : tok.muted, w: active ? FontWeight.w700 : FontWeight.w500),
          ),
          const SizedBox(height: 3),
          Container(width: active ? 18 : 0, height: 2, color: tok.gold),
        ],
      ),
    );
  }

  Widget _iconLabel(WGlyph icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          WIcon(icon, size: 19, color: tok.text),
          const SizedBox(height: 2),
          Text(label, style: wt(7.5, color: tok.muted)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (app.loading && app.posts.isEmpty) {
      return Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.8, color: tok.muted)),
      );
    }
    if (app.posts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 40, 18, 60),
        child: Center(
          child: EmptyState(
            tok: tok,
            icon: WGlyph.camera,
            title: app.tab == 'following' ? 'مفيش فيديوهات من اللي بتتابعهم' : 'لسه مفيش فيديوهات',
            subtitle: app.tab == 'following'
                ? 'تابع المواهب اللي بتحبها وهتلاقي فيديوهاتهم هنا.'
                : 'كون أول واحد ينزل موهبته على ورتّل.',
            action: Column(
              children: [
                WPrimaryButton(label: 'ارفع فيديو', tok: tok, icon: WGlyph.camera, onTap: onUpload, height: 40, size: 11.5),
                const SizedBox(height: 8),
                WPrimaryButton(label: 'استكشف', tok: tok, outline: true, onTap: onExplore, height: 38, size: 11),
              ],
            ),
          ),
        ),
      );
    }
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: app.posts.length,
      itemBuilder: (ctx, i) {
        final post = app.posts[i];
        if (post is! Map) return const SizedBox.shrink();
        return ReelCard(post: Map<String, dynamic>.from(post), app: app, active: true, tok: tok);
      },
    );
  }
}
