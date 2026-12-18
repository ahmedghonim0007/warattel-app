import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'more_screens.dart';
import 'people_list_page.dart';

/// ملفي — تصميم الموك أب، والعدادات بتفتح قوائم المتابعين والإعجابات.
class ProfileScreen extends StatefulWidget {
  final AppState app;
  final VoidCallback onUpload;
  final Tok tok;
  const ProfileScreen({super.key, required this.app, required this.onUpload, this.tok = tokGreen});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    widget.app.refreshProfile();
  }

  void _openList(PeopleKind kind) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PeopleListPage(
        app: widget.app,
        kind: kind,
        handle: widget.app.handle,
        tok: widget.tok,
      ),
    ));
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SettingsScreen(app: widget.app),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.tok;
    final me = widget.app.me ?? {};
    final name = (me['name'] ?? '').toString().isEmpty ? 'ورتّل' : (me['name'] ?? '').toString();
    final handle = (me['handle'] ?? '').toString();
    final videos = widget.app.myPosts;
    final totalLikes = (me['totalLikes'] ?? 0) as num;
    final followers = (me['followers'] ?? 0) as num;

    return Container(
      color: tok.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _openSettings,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(Icons.settings_outlined, size: 18, color: tok.text),
                  ),
                  const Spacer(),
                  Wordmark(tok: tok, size: 18),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                children: [
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tok.green,
                            border: Border.all(color: tok.gold.withValues(alpha: 0.6), width: 1.4),
                          ),
                          child: const Icon(Icons.person_rounded, size: 34, color: Colors.white70),
                        ),
                        const Positioned(
                          bottom: 0,
                          left: 0,
                          child: Verified(size: 15, color: Color(0xFF8FD9B6)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(name, textAlign: TextAlign.center, style: wt(13, color: tok.text, w: FontWeight.w700)),
                  Text('\u200F@$handle', textAlign: TextAlign.center, style: wt(10, color: tok.muted)),
                  if (widget.app.isPrivate) ...[
                    const SizedBox(height: 4),
                    Center(child: WChip(label: 'حساب خاص', tok: tok, tone: ChipTone.gold, icon: Icons.lock_outline_rounded, size: 9)),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: tok.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: tok.hair),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          Expanded(child: _stat(_short(followers), 'متابعين', () => _openList(PeopleKind.followers))),
                          _sep(),
                          Expanded(child: _stat(_short(totalLikes), 'إعجابات', () => _openList(PeopleKind.likers))),
                          _sep(),
                          Expanded(child: _stat(videos.length.toString(), 'فيديوهات', null)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: WPrimaryButton(
                      label: 'ارفع فيديو',
                      tok: tok,
                      icon: Icons.video_call_outlined,
                      onTap: widget.onUpload,
                      outline: true,
                      height: 36,
                      size: 11,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Column(
                        children: [
                          Text('الفيديوهات', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Container(width: 42, height: 2, color: tok.green),
                        ],
                      ),
                      const SizedBox(width: 18),
                      Text('المعلومات', style: wt(11.5, color: tok.muted)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (videos.isEmpty)
                    EmptyState(
                      tok: tok,
                      icon: Icons.videocam_off_outlined,
                      title: 'لم تقم برفع أي فيديو بعد',
                      action: WPrimaryButton(label: 'انشر أول فيديو', tok: tok, height: 34, size: 10.5, onTap: widget.onUpload),
                    )
                  else
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      childAspectRatio: 0.72,
                      children: videos.map((p) {
                        final m = p is Map ? p : const {};
                        final thumb = (m['thumb'] ?? '').toString();
                        final likes = (m['likes'] ?? 0) as num;
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (thumb.isNotEmpty)
                                Image.network(kBase + thumb, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => PhotoStandIn(tok: tok, seed: 0.4))
                              else
                                PhotoStandIn(tok: tok, seed: 0.4),
                              Positioned(
                                bottom: 3,
                                right: 4,
                                child: Text(_short(likes), style: wt(8, color: Colors.white, w: FontWeight.w700)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String v, String l, VoidCallback? onTap) {
    final tok = widget.tok;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(v, style: wt(12, color: tok.text, w: FontWeight.w700)),
          Text(l, style: wt(9, color: tok.muted)),
        ],
      ),
    );
  }

  Widget _sep() => Container(width: 1, height: 22, color: widget.tok.hair);

  String _short(Object? v) {
    final n = v is num ? v : num.tryParse(v?.toString() ?? '') ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
