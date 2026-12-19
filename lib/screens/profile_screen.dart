import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../ui/post_viewer.dart';
import '../ui/profile_view.dart';
import 'more_screens.dart';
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

  @override
  void initState() {
    super.initState();
    widget.app.refreshProfile();
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(app: widget.app)));
  }

  void _openPeople(PeopleKind kind) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PeopleListPage(app: widget.app, kind: kind, handle: widget.app.handle, tok: widget.tok),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.app.me ?? const {};
    return ProfileView(
      tok: widget.tok,
      name: (me['name'] ?? '').toString(),
      handle: (me['handle'] ?? '').toString(),
      bio: (me['bio'] ?? '').toString(),
      country: (me['country'] ?? '').toString(),
      avatar: (me['avatar'] ?? '').toString(),
      followers: (me['followers'] ?? 0) as num,
      following: (me['following'] ?? 0) as num,
      likes: (me['totalLikes'] ?? 0) as num,
      posts: widget.app.myPosts,
      isMe: true,
      onEdit: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => EditProfileScreen(app: widget.app, tok: widget.tok),
          )),
      onSettings: _openSettings,
      onSaved: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => Scaffold(backgroundColor: widget.tok.bg, body: SavedScreen(app: widget.app)),
      )),
      onBack: null,
      tab: tab,
      onTab: (k) => setState(() => tab = k),
      onStat: (kind) {
        final k = kind == 'likers' ? PeopleKind.likers : PeopleKind.followers;
        _openPeople(k);
      },
      onOpenPost: (post) => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PostViewer(app: widget.app, post: Map<String, dynamic>.from(post), tok: widget.tok),
      )),
    );
  }
}
