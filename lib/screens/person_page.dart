import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'people_list_page.dart';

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
      if (!mounted) return;
      setState(() {
        _user = u is Map ? Map<String, dynamic>.from(u) : null;
        _posts = (d['posts'] is List) ? d['posts'] as List : [];
        _locked = d['locked'] == true;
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
              icon: Icons.person_off_outlined,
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

    final counts = {
      'followers': u['followers'] ?? 0,
      'likes': u['totalLikes'] ?? 0,
      'videos': u['posts'] ?? _posts.length,
    };

    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        bottom: false,
        child: TalentPage(
          tok: tok,
          talent: Talent(
            name: (u['name'] ?? '').toString(),
            handle: '@' + (u['handle'] ?? '').toString(),
            bio: (u['bio'] ?? '').toString(),
            country: (u['country'] ?? '').toString(),
            chips: const ['موهبة'],
            prize: null,
            followers: _short(counts['followers']),
            likes: _short(counts['likes']),
            videos: _short(counts['videos']),
          ),
          onBottom: (i) => Navigator.of(context).maybePop(),
          bottomIndex: 1,
        ),
      ),
    );
  }

  String _short(Object? v) {
    final n = v is num ? v : num.tryParse(v?.toString() ?? '') ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
