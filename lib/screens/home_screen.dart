import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/reel_card.dart';

class HomeScreen extends StatelessWidget {
  final AppState app;
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  final VoidCallback onSearch;
  final VoidCallback onLive;
  const HomeScreen({
    super.key,
    required this.app,
    required this.onUpload,
    required this.onExplore,
    required this.onSearch,
    required this.onLive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
              child: Row(
                children: [
                  const Wordmark(size: 24),
                  const Spacer(),
                  _icon(Icons.search_rounded, onSearch),
                  const SizedBox(width: 4),
                  _icon(Icons.sensors_rounded, onLive),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _seg('فيديوهات', 'foryou'),
                  const SizedBox(width: 8),
                  _seg('متابعة', 'following'),
                  const Spacer(),
                  if (app.posts.isNotEmpty)
                    Text('${app.posts.length}', style: t(12, color: C.muted)),
                ],
              ),
            ),
            Expanded(child: _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _icon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Icon(icon, size: 21, color: C.text.withValues(alpha: 0.86)),
      ),
    );
  }

  Widget _seg(String label, String key) {
    final active = app.tab == key;
    return GestureDetector(
      onTap: () => app.setTab(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? C.surface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? C.hair : Colors.transparent),
        ),
        child: Text(
          label,
          style: t(13, color: active ? C.text : C.muted, w: active ? FontWeight.w600 : FontWeight.w400),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (app.loading && app.posts.isEmpty) {
      return const Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.8, color: C.muted)),
      );
    }
    if (app.posts.isEmpty) {
      return _Empty(onUpload: onUpload, onExplore: onExplore, following: app.tab == 'following', onRetry: app.refreshFeed);
    }
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: app.posts.length,
      itemBuilder: (ctx, i) {
        final post = app.posts[i];
        if (post is! Map) return const SizedBox.shrink();
        return ReelCard(post: Map<String, dynamic>.from(post), app: app, active: true);
      },
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  final bool following;
  final Future<void> Function() onRetry;
  const _Empty({required this.onUpload, required this.onExplore, required this.following, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: C.hair),
              ),
              child: Icon(Icons.videocam_outlined, size: 30, color: C.muted.withValues(alpha: 0.9)),
            ),
            const SizedBox(height: 24),
            Text(
              following ? 'مفيش فيديوهات من اللي بتتابعهم' : 'لسه مفيش فيديوهات',
              textAlign: TextAlign.center,
              style: t(19, w: FontWeight.w600, h: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              following ? 'تابع المواهب اللي بتحبها وهتلاقي فيديوهاتهم هنا.' : 'كون أول واحد ينزل موهبته على ورتّل.',
              textAlign: TextAlign.center,
              style: t(13, color: C.muted, h: 1.7),
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'ارفع فيديو', icon: Icons.add_rounded, onTap: onUpload),
            const SizedBox(height: 10),
            GhostButton(label: 'استكشف', onTap: onExplore),
            if (following) ...[
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => onRetry(),
                child: Text('تحديث', style: t(12.5, color: C.muted)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
