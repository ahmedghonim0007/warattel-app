import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';
import 'more_screens.dart';

class ProfileScreen extends StatefulWidget {
  final AppState app;
  final VoidCallback onUpload;
  const ProfileScreen({super.key, required this.app, required this.onUpload});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    widget.app.refreshProfile();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final me = app.me ?? {};
    final name = (me['name'] ?? '').toString();
    final handle = (me['handle'] ?? '').toString();
    final bio = (me['bio'] ?? '').toString();
    final country = (me['country'] ?? '').toString();
    final posts = app.myPosts;

    return Container(
      color: C.light,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            Row(
              children: [
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SettingsScreen(app: app)),
                  ),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.settings_outlined, size: 20, color: C.inkSoft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.lightCard,
                    border: Border.all(color: const Color(0x1A101F1A)),
                  ),
                  child: Center(child: Text(firstLetter(name), style: t(30, color: C.ink, w: FontWeight.w600))),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: t(20, color: C.ink, w: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        '@' + handle + (country.isEmpty ? '' : ' · ' + country),
                        style: t(12, color: C.inkSoft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (bio.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(bio, style: t(13, color: C.inkSoft, h: 1.7)),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                _stat(arCount((me['posts'] ?? 0) as num), 'فيديو'),
                _dot(),
                _stat(arCount((me['totalLikes'] ?? 0) as num), 'إعجاب'),
                _dot(),
                _stat(arCount((me['followers'] ?? 0) as num), 'متابع'),
              ],
            ),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: widget.onUpload,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: C.ink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_rounded, size: 18, color: C.light),
                    const SizedBox(width: 8),
                    Text('ارفع فيديو', style: t(14, color: C.light, w: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text('فيديوهات', style: t(13, color: C.ink, w: FontWeight.w600)),
            const SizedBox(height: 12),
            if (posts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 26, bottom: 20),
                child: Column(
                  children: [
                    Icon(Icons.videocam_outlined, size: 30, color: C.inkSoft.withValues(alpha: 0.55)),
                    const SizedBox(height: 14),
                    Text('لسه مفيش فيديوهات', style: t(15, color: C.ink, w: FontWeight.w500)),
                    const SizedBox(height: 6),
                    Text(
                      'أول فيديو تنزله هيظهر هنا.',
                      style: t(12, color: C.inkSoft),
                    ),
                  ],
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 0.74,
                ),
                itemBuilder: (ctx, i) {
                  final m = posts[i] is Map ? posts[i] as Map : {};
                  final status = (m['status'] ?? 'approved').toString();
                  return GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => Scaffold(
                        backgroundColor: Colors.black,
                        body: ReelCard(post: Map<String, dynamic>.from(m), app: app, active: true),
                      ),
                    )),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: C.ink,
                      ),
                      child: Stack(
                        children: [
                          const Center(child: Icon(Icons.play_arrow_rounded, size: 22, color: Colors.white70)),
                          if (status != 'approved')
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                                child: Text(status == 'pending' ? 'مراجعة' : 'مرفوض', style: t(8.5, color: Colors.white)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String v, String label) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(v, style: t(15, color: C.ink, w: FontWeight.w600)),
        const SizedBox(width: 4),
        Text(label, style: t(11.5, color: C.inkSoft)),
      ],
    );
  }

  Widget _dot() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text('·', style: t(14, color: C.inkSoft.withValues(alpha: 0.6))),
      );
}
