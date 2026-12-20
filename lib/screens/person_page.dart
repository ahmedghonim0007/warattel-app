import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../design/icons.dart';
import '../features.dart';
import '../ui/post_viewer.dart';
import '../ui/profile_view.dart';
import 'chat_screen.dart';
import 'live_screen.dart';

/// صفحة أي شخص: بتجيب بياناته من الخادم، ولو حسابه خاص بتظهر بوابة الخصوصية.
class PersonPageScreen extends StatefulWidget {
  final AppState app;
  final String handle;
  final Tok tok;
  const PersonPageScreen({super.key, required this.app, required this.handle, required this.tok});

  @override
  State<PersonPageScreen> createState() => _PersonPageScreenState();
}

class _PersonPageScreenState extends State<PersonPageScreen> {
  Map<String, dynamic>? _user;
  List<dynamic> _posts = [];
  bool _locked = false;
  bool _loading = true;
  bool _following = false;
  String? _error;

  bool _live = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await Api.profile(widget.handle, userId: widget.app.uid);
      final u = d['user'];
      try {
        final lid = (u is Map) ? (u['id'] ?? '').toString() : '';
        if (kLiveEnabled && lid.isNotEmpty) {
          final ld = await Api.liveState(userId: lid);
          _live = ld['live'] != null;
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _user = u is Map ? Map<String, dynamic>.from(u) : null;
        _posts = (d['posts'] is List) ? d['posts'] as List : [];
        _following = d['isFollowing'] == true;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    final u = _user;
    if (u == null) return;
    try {
      final r = await Api.follow(widget.app.uid, u['id'].toString());
      setState(() => _following = r['following'] == true);
      await _load();
    } catch (_) {}
  }

  void _openChat(Map u, String initial) {
    final id = (u['id'] ?? '').toString();
    if (id.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(
        app: widget.app,
        tok: widget.tok,
        peerId: id,
        peerName: (u['name'] ?? '').toString(),
        peerAvatar: (u['avatar'] ?? '').toString(),
        initialText: initial,
      ),
    ));
  }

  /// دعم وتصويت: بيعمل لايك على آخر فيديو ليه.
  Future<void> _support(Map u) async {
    final posts = _posts.whereType<Map>().toList();
    if (posts.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لسه مفيش فيديو يتعمل عليه دعم')));
      return;
    }
    try {
      await widget.app.toggleLike(posts.first);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('دعمت آخر مقطع ❤️')));
    } catch (_) {}
  }

  void _reportProfile(Map u) {
    final tok = widget.tok;
    const reasons = ['صورة الملف الشخصي', 'سب وقذف', 'فيديو فيه موسيقى', 'محتوى غير لائق', 'أخرى'];
    final picked = <String>{};
    final note = TextEditingController();
    bool busy = false;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('بلاغ عن الحساب', style: wt(14, color: tok.text, w: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in reasons)
                        GestureDetector(
                          onTap: () => setSheet(() {
                            if (picked.contains(r)) {
                              picked.remove(r);
                            } else {
                              picked.add(r);
                            }
                          }),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: picked.contains(r) ? tok.green.withValues(alpha: 0.16) : tok.surface2,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: picked.contains(r) ? tok.green : tok.hair),
                            ),
                            child: Text(r, style: wt(11.5, color: picked.contains(r) ? tok.green : tok.text)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: note,
                    maxLines: 3,
                    maxLength: 300,
                    style: wt(12.5, color: tok.text),
                    decoration: InputDecoration(
                      hintText: 'اكتب تفاصيل البلاغ (اختياري)',
                      hintStyle: wt(11.5, color: tok.dim),
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: busy
                        ? null
                        : () async {
                            if (picked.isEmpty) return;
                            setSheet(() => busy = true);
                            try {
                              await Api.reportProfile(
                                (u['id'] ?? '').toString(),
                                widget.app.uid,
                                picked.join(' · '),
                                note.text.trim(),
                              );
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('سيتم مراجعة بلاغك خلال 48 ساعة')),
                                );
                              }
                            } catch (_) {
                              if (ctx.mounted) setSheet(() => busy = false);
                            }
                          },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(12)),
                      child: Center(
                        child: busy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('إرسال البلاغ', style: wt(12.5, color: Colors.white, w: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.tok;
    if (_loading) {
      return Scaffold(
        backgroundColor: tok.bg,
        body: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted))),
      );
    }
    if (_error != null || _user == null) {
      return Scaffold(
        backgroundColor: tok.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: EmptyState(
              tok: tok,
              icon: WGlyph.person,
              title: 'مش قادرين نفتح الصفحة',
              subtitle: _error ?? '',
              action: WPrimaryButton(label: 'حاول تاني', tok: tok, height: 34, size: 10.5, onTap: _load),
            ),
          ),
        ),
      );
    }

    final u = _user!;
    if (_locked) {
      return Scaffold(
        backgroundColor: tok.bg,
        body: SafeArea(
          child: PrivateGate(
            tok: tok,
            name: (u['name'] ?? '').toString(),
            handle: (u['handle'] ?? '').toString(),
            onBack: () => Navigator.of(context).maybePop(),
            onFollow: _toggleFollow,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: tok.bg,
      body: ProfileView(
        tok: tok,
        dome: widget.app.storeDome,
        name: (u['name'] ?? '').toString(),
        handle: (u['handle'] ?? '').toString(),
        code: (u['code'] ?? '').toString(),
        age: (u['age'] ?? 0) as num,
        gender: (u['gender'] ?? '').toString(),
        link: (u['link'] ?? '').toString(),
        onReportProfile: () => _reportProfile(u),
        verified: u['verified'] == true,
        isLive: _live,
        onLive: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => LiveStreamScreen(
            app: widget.app,
            tok: widget.tok,
            hostId: (u['id'] ?? '').toString(),
            hostName: (u['name'] ?? '').toString(),
            hostPicture: (u['picture'] ?? '').toString(),
          ),
        )),
        cover: (u['cover'] ?? '').toString(),
        coverScale: ((u['coverScale'] ?? 1) as num).toDouble(),
        coverOffsetX: ((u['coverOffsetX'] ?? 0) as num).toDouble(),
        coverOffsetY: ((u['coverOffsetY'] ?? 0) as num).toDouble(),
        kinds: u['kinds'] is List ? (u['kinds'] as List).map((e) => e.toString()).toList() : const [],
        onMessage: () => _openChat(u, ''),
        onChallenge: () => _openChat(u, 'تحدي تلاوة 🎙️ — تحب نتسابق؟'),
        onSupport: () => _support(u),
        bio: (u['bio'] ?? '').toString(),
        country: (u['country'] ?? '').toString(),
        avatar: (u['avatar'] ?? '').toString(),
        followers: (u['followers'] ?? 0) as num,
        following: (u['following'] ?? 0) as num,
        likes: (u['totalLikes'] ?? 0) as num,
        posts: _posts,
        isMe: widget.app.handle.isNotEmpty && widget.handle == widget.app.handle,
        following_: _following,
        onFollow: _toggleFollow,
        onOpenPost: (post) => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PostViewer(app: widget.app, post: Map<String, dynamic>.from(post), tok: widget.tok),
        )),
      ),
    );
  }
}
