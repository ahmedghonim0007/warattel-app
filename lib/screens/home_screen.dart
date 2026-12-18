import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/reel_card.dart';

class HomeScreen extends StatelessWidget {
  final AppState app;
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  const HomeScreen({super.key, required this.app, required this.onUpload, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: kBgGrad),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(app: app, onExplore: onExplore),
            Expanded(child: _Body(app: app, onUpload: onUpload, onExplore: onExplore)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppState app;
  final VoidCallback onExplore;
  const _Header({required this.app, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Column(
        children: [
          Row(
            children: [
              const Emblem(size: 30),
              const SizedBox(width: 8),
              const GoldText('ورتّل', size: 27),
              const Spacer(),
              _tab('لك', 'foryou'),
              const SizedBox(width: 18),
              _tab('متابعة', 'following'),
              const Spacer(),
              _iconBtn(Icons.sensors_rounded, 'مباشر', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('البث المباشر قريباً على ورتّل'), duration: Duration(seconds: 2)),
                );
              }),
              const SizedBox(width: 4),
              _iconBtn(Icons.search_rounded, 'بحث', onExplore),
            ],
          ),
          const SizedBox(height: 10),
          const Ornament(),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: taj(14.5, color: active ? C.goldLite : C.muted.withValues(alpha: 0.8), w: active ? FontWeight.w700 : FontWeight.w500),
            child: Text(label),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            height: 2.5,
            width: active ? 22 : 0,
            decoration: BoxDecoration(gradient: kGoldGrad, borderRadius: BorderRadius.circular(3)),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: C.goldLite.withValues(alpha: 0.92)),
            const SizedBox(height: 2),
            Text(label, style: taj(8.5, color: C.muted.withValues(alpha: 0.9))),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final AppState app;
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  const _Body({required this.app, required this.onUpload, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    if (app.loading && app.posts.isEmpty) {
      return const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: C.gold)));
    }
    if (app.posts.isEmpty) {
      return _EmptyReels(tab: app.tab, onUpload: onUpload, onExplore: onExplore, error: app.error, onRetry: app.refreshFeed);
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

class _EmptyReels extends StatelessWidget {
  final String tab;
  final VoidCallback onUpload;
  final VoidCallback onExplore;
  final String? error;
  final Future<void> Function() onRetry;
  const _EmptyReels({
    required this.tab,
    required this.onUpload,
    required this.onExplore,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 10, 28, 90),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Color(0xFF14483A), Color(0xFF08201A)]),
                border: Border.all(color: C.gold.withValues(alpha: 0.35), width: 1.2),
                boxShadow: [BoxShadow(color: C.gold.withValues(alpha: 0.12), blurRadius: 30, spreadRadius: 6)],
              ),
              child: Center(
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: C.gold.withValues(alpha: 0.55), width: 1),
                  ),
                  child: const Icon(Icons.videocam_outlined, size: 34, color: C.goldLite),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              tab == 'following' ? 'مفيش مقاطع من اللي بتتابعهم' : 'لسه مفيش مقاطع',
              style: amiri(27, color: C.cream),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              tab == 'following'
                  ? 'تابع المواهب اللي بتحبها وهتلاقي مقاطعهم هنا.'
                  : 'كون أول واحد ينزل موهبته — تلاوة، ابتهال، أو أذان.',
              style: taj(13.5, color: C.muted, h: 1.7),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 26),
            GoldButton(label: 'ارفع موهبتك', icon: Icons.upload_rounded, height: 52, onTap: onUpload),
            const SizedBox(height: 12),
            GhostButton(label: 'استكشف ورتّل', icon: Icons.explore_outlined, onTap: onExplore),
            if (error != null) ...[
              const SizedBox(height: 22),
              TextButton(
                onPressed: () => onRetry(),
                child: Text('مفيش اتصال — اضغط للمحاولة تاني', style: taj(12.5, color: C.goldLite)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
