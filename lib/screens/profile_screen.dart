import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../util.dart';
import '../store.dart';
import '../ui/ic.dart';
import '../ui/post_viewer.dart';
import '../ui/profile_view.dart';
import 'more_screens.dart';
import '../features.dart';
import 'cover_editor_screen.dart';
import 'live_screen.dart';
import 'edit_profile_screen.dart';
import 'saved_screen.dart';
import 'people_list_page.dart';

/// ملفي — نفس تصميم صفحة الموهبة المعتمد.
class ProfileScreen extends StatefulWidget {
  final AppState app;
  final VoidCallback onUpload;
  final Tok tok;
  const ProfileScreen({super.key, required this.app, required this.onUpload, this.tok = tokGreen});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String tab = 'videos';
  bool _live = false;

  Future<void> _checkLive() async {
    try {
      final d = await Api.liveState(userId: widget.app.uid);
      if (!mounted) return;
      setState(() => _live = d['live'] != null);
    } catch (_) {}
  }

  Future<void> _startLive() async {
    final t = widget.tok;
    if (_live) {
      final me = widget.app.me ?? const {};
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LiveStreamScreen(
          app: widget.app,
          tok: t,
          hostId: widget.app.uid,
          hostName: (me['name'] ?? '').toString(),
          hostPicture: (me['avatar'] ?? '').toString(),
          isHost: true,
        ),
      ));
      return;
    }
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surface,
        title: Text('بث مباشر جديد', style: wt(14, color: t.text, w: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: wt(13, color: t.text),
          decoration: InputDecoration(hintText: 'عنوان البث (تلاوة، ابتهال…)', hintStyle: wt(12, color: t.dim)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('إلغاء', style: wt(12, color: t.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: Text('ابدأ', style: wt(12, color: t.green, w: FontWeight.w700))),
        ],
      ),
    );
    if (title == null || !mounted) return;
    try {
      await Api.liveStart(widget.app.uid, title: title.isEmpty ? 'بث مباشر' : title);
      if (!mounted) return;
      setState(() => _live = true);
      final me = widget.app.me ?? const {};
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LiveStreamScreen(
          app: widget.app,
          tok: t,
          hostId: widget.app.uid,
          hostName: (me['name'] ?? '').toString(),
          hostPicture: (me['avatar'] ?? '').toString(),
          title: title,
          isHost: true,
        ),
      ));
      await _checkLive();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('البث مفتحش: ${e.toString().replaceFirst('ApiError: ', '')}')));
    }
  }

  @override
  void initState() {
    super.initState();
    widget.app.refreshProfile();
    if (kLiveEnabled) _checkLive();
  }

  Future<void> _editCover() async {
    final t = widget.tok;
    final me = widget.app.me ?? const {};
    final cur = (me['cover'] ?? '').toString();
    final curScale = ((me['coverScale'] ?? 1) as num).toDouble();
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Wic(Ics.gallery, size: 18, color: t.text),
              title: Text('اختار صورة من المعرض', style: wt(13, color: t.text)),
              onTap: () => Navigator.of(ctx).pop('pick'),
            ),
            if (cur.isNotEmpty)
              ListTile(
                leading: Wic(Ics.plus, size: 18, color: t.text),
                title: Text('تكبير / تصغير الغلاف', style: wt(13, color: t.text)),
                onTap: () => Navigator.of(ctx).pop('zoom'),
              ),
            if (cur.isNotEmpty)
              ListTile(
                leading: Wic(Ics.close, size: 18, color: t.danger),
                title: Text('إزالة الغلاف', style: wt(13, color: t.danger)),
                onTap: () => Navigator.of(ctx).pop('remove'),
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'remove') {
      try {
        await widget.app.updateProfile(cover: '');
      } catch (_) {}
      return;
    }
    if (action == 'zoom') {
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CoverEditorScreen(
          app: widget.app,
          url: cur,
          scale: curScale,
          offsetX: ((me['coverOffsetX'] ?? 0) as num).toDouble(),
          offsetY: ((me['coverOffsetY'] ?? 0) as num).toDouble(),
          tok: t,
        ),
      ));
      return;
    }
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _UploadingDialog(),
    );
    try {
      final url = await uploadCoverImage(widget.app);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (url.isEmpty) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CoverEditorScreen(app: widget.app, url: url, scale: 1, tok: t),
      ));
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(uploadErrorText(e))));
    }
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(app: widget.app)));
  }

  void _openPeople(PeopleKind kind) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PeopleListPage(app: widget.app, kind: kind, handle: widget.app.handle, tok: widget.tok),
    ));
  }

  void _changePrivacy(Map<String, dynamic> post) {
    final cur = (post['visibility'] ?? 'everyone').toString();
    final opts = [('everyone', 'الجميع'), ('followers', 'المتابعين فقط'), ('me', 'أنا فقط')];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('مين يقدر يشوف الفيديو؟', style: wt(13, color: widget.tok.text, w: FontWeight.w600)),
              ),
            ),
            for (final o in opts)
              ListTile(
                leading: Icon(cur == o.$1 ? Icons.check : Icons.visibility_outlined,
                    size: 18, color: cur == o.$1 ? widget.tok.green : widget.tok.muted),
                title: Text(o.$2, style: wt(13, color: widget.tok.text)),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  try {
                    final res = await Api.setVisibility(post['id'].toString(), widget.app.uid, o.$1);
                    final p = res['post'];
                    if (p is Map) widget.app.mergePost(Map<String, dynamic>.from(p));
                    widget.app.refreshProfile();
                  } catch (_) {}
                },
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.app.me ?? const {};
    return RefreshIndicator(
      color: widget.tok.green,
      backgroundColor: widget.tok.surface,
      onRefresh: () => widget.app.refreshProfile(),
      child: ProfileView(
      tok: widget.tok,
      dome: widget.app.storeDome,
      name: (me['name'] ?? '').toString(),
      handle: (me['handle'] ?? '').toString(),
      code: (me['code'] ?? '').toString(),
      age: (me['age'] ?? 0) as num,
      gender: (me['gender'] ?? '').toString(),
      link: (me['link'] ?? '').toString(),
      bio: (me['bio'] ?? '').toString(),
      country: (me['country'] ?? '').toString(),
      avatar: (me['avatar'] ?? '').toString(),
      cover: (me['cover'] ?? '').toString(),
      coverScale: ((me['coverScale'] ?? 1) as num).toDouble(),
      coverOffsetX: ((me['coverOffsetX'] ?? 0) as num).toDouble(),
      coverOffsetY: ((me['coverOffsetY'] ?? 0) as num).toDouble(),
      kinds: me['kinds'] is List ? (me['kinds'] as List).map((e) => e.toString()).toList() : const [],
      followers: (me['followers'] ?? 0) as num,
      following: (me['following'] ?? 0) as num,
      likes: (me['totalLikes'] ?? 0) as num,
      posts: widget.app.myPosts,
      isMe: true,
      frame: widget.app.frame,
      onEdit: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => EditProfileScreen(app: widget.app, tok: widget.tok),
          )),
      onSettings: _openSettings,
      onPrivacy: (post) => _changePrivacy(Map<String, dynamic>.from(post)),
      onSaved: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => Scaffold(backgroundColor: widget.tok.bg, body: SavedScreen(app: widget.app)),
      )),
      verified: me['verified'] == true,
      isLive: _live,
      onLive: _startLive,
      onStartLive: _startLive,
      onCover: _editCover,
      onTab: (k) {},
      onMessage: () {},
      onChallenge: () {},
      onSupport: () {},
      onStat: (kind) {
        if (kind == 'posts') return;
        final k = kind == 'likers' ? PeopleKind.likers : PeopleKind.followers;
        _openPeople(k);
      },
        onOpenPost: (post) => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PostViewer(app: widget.app, post: Map<String, dynamic>.from(post), tok: widget.tok),
        )),
      ),
    );
  }
}


class _UploadingDialog extends StatelessWidget {
  const _UploadingDialog();

  @override
  Widget build(BuildContext context) {
    return const Dialog(
      backgroundColor: Color(0xFF141C18),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF17C08A))),
            SizedBox(width: 14),
            Text('جاري رفع الصورة…', style: TextStyle(fontSize: 13, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
