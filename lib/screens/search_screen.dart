import 'package:flutter/material.dart';

import '../api.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';

class SearchScreen extends StatefulWidget {
  final AppState app;
  final String initialQuery;
  const SearchScreen({super.key, required this.app, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  List<dynamic> _posts = [];
  List<dynamic> _users = [];
  bool _busy = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      _q.text = widget.initialQuery;
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final q = _q.text.trim();
    if (q.isEmpty) return;
    setState(() => _busy = true);
    try {
      final res = await Api.search(q, userId: widget.app.uid);
      final p = res['posts'];
      final u = res['users'];
      setState(() {
        _posts = p is List ? p : [];
        _users = u is List ? u : [];
        _done = true;
      });
    } catch (_) {}
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 20, color: C.text),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _q,
                      focusNode: _focus,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _run(),
                      style: t(13.5),
                      decoration: InputDecoration(
                        hintText: 'دوّر على موهبة أو فيديو',
                        hintStyle: t(13, color: C.muted),
                        filled: true,
                        fillColor: C.surface,
                        prefixIcon: const Icon(Icons.search_rounded, size: 19, color: C.muted),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.hair)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: C.gold.withValues(alpha: 0.45))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_busy) {
      return const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: C.muted)));
    }
    if (!_done) {
      return Center(
        child: Text('اكتب اسم موهبة أو كلمة من عنوان الفيديو', style: t(12.5, color: C.muted)),
      );
    }
    if (_posts.isEmpty && _users.isEmpty) {
      return Center(child: Text('مفيش نتايج', style: t(13, color: C.muted)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
      children: [
        ..._users.map((u) {
          final m = u is Map ? u : {};
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, color: C.surface2, border: Border.all(color: C.hair)),
              child: Center(child: Text(firstLetter((m['name'] ?? 'و').toString()), style: t(14, w: FontWeight.w600))),
            ),
            title: Text((m['name'] ?? '').toString(), style: t(13.5, w: FontWeight.w500)),
            subtitle: Text('@' + (m['handle'] ?? '').toString(), style: t(11.5, color: C.muted)),
            trailing: Text(arCount((m['followers'] ?? 0) as num), style: t(11, color: C.muted)),
          );
        }),
        ..._posts.map((p) {
          final m = p is Map ? p : {};
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: C.surface2, border: Border.all(color: C.hair)),
              child: const Icon(Icons.play_arrow_rounded, size: 18, color: C.text),
            ),
            title: Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: t(13.5, w: FontWeight.w500)),
            subtitle: Text(arCount((m['likes'] ?? 0) as num) + ' إعجاب', style: t(11.5, color: C.muted)),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: Colors.black,
                body: ReelCard(post: Map<String, dynamic>.from(m), app: widget.app, active: true),
              ),
            )),
          );
        }),
      ],
    );
  }
}
