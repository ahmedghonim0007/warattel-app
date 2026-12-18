import 'package:flutter/material.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/tokens.dart';
import '../store.dart';
import 'person_page.dart';
import '../design/icons.dart';

enum PeopleKind { followers, likers }

/// قائمة المتابعين أو الإعجابات (إجمالي كل الفيديوهات) — كل صف بيفتح صفحة صاحبه.
class PeopleListPage extends StatefulWidget {
  final AppState app;
  final PeopleKind kind;
  final String handle;
  final Tok tok;
  const PeopleListPage({
    super.key,
    required this.app,
    required this.kind,
    required this.handle,
    required this.tok,
  });

  @override
  State<PeopleListPage> createState() => _PeopleListPageState();
}

class _PeopleListPageState extends State<PeopleListPage> {
  final _q = TextEditingController();
  List<dynamic>? _people;
  int _total = 0;
  bool _locked = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _people = null;
      _error = null;
    });
    try {
      final d = widget.kind == PeopleKind.followers
          ? await Api.followers(widget.handle)
          : await Api.likers(widget.handle);
      final list = (d['people'] is List) ? d['people'] as List : [];
      if (!mounted) return;
      setState(() {
        _people = list;
        _locked = d['locked'] == true;
        _total = (d['count'] is num) ? (d['count'] as num).toInt() : list.length;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _people = [];
        _error = e.toString();
      });
    }
  }

  List<dynamic> get _filtered {
    final all = _people ?? const [];
    final q = _q.text.trim();
    if (q.isEmpty) return all;
    return all.where((u) {
      if (u is! Map) return false;
      return (u['name'] ?? '').toString().contains(q) || (u['handle'] ?? '').toString().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.tok;
    final isFollowers = widget.kind == PeopleKind.followers;
    final people = _people;
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                  ),
                  const Spacer(),
                  Text(isFollowers ? 'المتابعين' : 'الإعجابات', style: wt(13, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(width: 5),
                  Text('($_total)', style: wt(10, color: tok.muted)),
                ],
              ),
            ),
            if (isFollowers)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: tok.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: tok.hair),
                  ),
                  child: Row(
                    children: [
                      WIcon(WGlyph.search, size: 15, color: tok.muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _q,
                          style: wt(10.5, color: tok.text),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'ابحث بالاسم',
                            hintStyle: wt(10, color: tok.muted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: people == null
                  ? Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted)))
                  : _filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: EmptyState(
                            tok: tok,
                            icon: _locked ? WGlyph.lock : (isFollowers ? WGlyph.person : WGlyph.heart),
                            title: _locked
                                ? 'هذه القائمة خاصة'
                                : (_error != null
                                    ? 'مش قادرين نجيب القائمة'
                                    : (isFollowers ? 'لسه مفيش متابعين' : 'لسه مفيش إعجابات')),
                            subtitle: _locked
                                ? 'صاحب الحساب خلاها خاصة'
                                : (_error != null ? _error! : (isFollowers ? 'أول ما حد يتابعك هيظهر هنا' : 'كل إعجابات فيديوهاتك هتتجمع هنا')),
                            action: WPrimaryButton(label: 'حاول تاني', tok: tok, height: 34, size: 10.5, onTap: _load),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) => Divider(color: tok.hair, height: 16),
                          itemBuilder: (ctx, i) {
                            final u = _filtered[i];
                            final name = (u is Map ? (u['name'] ?? 'مستخدم') : 'مستخدم').toString();
                            final handle = (u is Map ? (u['handle'] ?? '') : '').toString();
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (handle.isEmpty) return;
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: widget.tok),
                                ));
                              },
                              child: Row(
                                children: [
                                  WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                                  const Spacer(),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(name, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                                      Text('\u200F@$handle', style: wt(8.5, color: tok.muted)),
                                    ],
                                  ),
                                  const SizedBox(width: 9),
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: tok.surface2,
                                      border: Border.all(color: tok.hair),
                                    ),
                                    child: WIcon(WGlyph.person, size: 18, color: Colors.white70),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
