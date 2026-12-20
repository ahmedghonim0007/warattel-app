import 'package:flutter/material.dart';

import 'ornament.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../util.dart';
import '../ui/ic.dart';
import '../screens/person_page.dart';

/// المواهب — كل اللي على ورتّل، الأحدث الأول، مع زرار متابعة.
class TalentsScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  /// للاختبارات فقط: قايمة جاهزة بدل الشبكة.
  final List<Map>? debugUsers;
  const TalentsScreen({super.key, required this.app, this.tok = tokGreen, this.debugUsers});

  @override
  State<TalentsScreen> createState() => _TalentsScreenState();
}

class _TalentsScreenState extends State<TalentsScreen> {
  List<Map> users = [];
  final Set<String> followed = {};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    final d = widget.debugUsers;
    if (d != null) {
      users = d;
      loading = false;
      return;
    }
    load();
  }

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await Api.search('', userId: widget.app.uid);
      final u = res['users'];
      final list = (u is List ? u : const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      // الأحدث الأول: لو الخادم رجّع تاريخ إنشاء نستخدمه، وإلا نرجع ترتيب الخادم
      list.sort((a, b) {
        final x = (a['createdAt'] ?? a['at'] ?? 0) as num;
        final y = (b['createdAt'] ?? b['at'] ?? 0) as num;
        return y.compareTo(x);
      });
      if (!mounted) return;
      setState(() {
        users = list;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'مش قادرين نجيب المواهب';
        loading = false;
      });
    }
  }

  Future<void> _follow(Map u) async {
    final id = (u['id'] ?? u['handle'] ?? '').toString();
    if (id.isEmpty) return;
    setState(() => followed.add(id));
    try {
      await Api.follow(widget.app.uid, id);
    } catch (_) {
      if (mounted) setState(() => followed.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tok = widget.tok;
    return ColoredBox(
      color: tok.bg,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: AlignmentDirectional.centerStart,
            child: Text('المواهب', style: wt(17, color: tok.text, w: FontWeight.w600, h: 1.2)),
          ),
          Expanded(child: _body(tok)),
        ],
      ),
    );
  }

  Widget _body(Tok tok) {
    if (loading) {
      return Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted)),
      );
    }
    if (error != null) {
      return Center(child: Text(error!, style: wt(12.5, color: tok.muted)));
    }
    if (users.isEmpty) {
      return Center(child: Text('لسه مفيش مواهب', style: wt(13, color: tok.dim)));
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: users.length,
      separatorBuilder: (_, __) => Divider(height: 1, thickness: 1, color: tok.hair, indent: 74, endIndent: 18),
      itemBuilder: (ctx, i) => _row(tok, users[i]),
    );
  }

  Widget _row(Tok tok, Map u) {
    final name = (u['name'] ?? '').toString();
    final handle = (u['handle'] ?? '').toString();
    final avatar = (u['avatar'] ?? '').toString();
    final bio = (u['bio'] ?? '').toString();
    final country = (u['country'] ?? '').toString();
    final id = (u['id'] ?? handle).toString();
    final isFollowed = followed.contains(id) || u['isFollowing'] == true;
    final url = avatar.isEmpty ? '' : (avatar.startsWith('http') ? avatar : kBase + avatar);
    final what = bio.isNotEmpty ? bio : (country.isNotEmpty ? country : 'موهبة صوتية');

    return GestureDetector(
      onTap: () {
        if (handle.isEmpty) return;
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PersonPageScreen(app: widget.app, handle: handle, tok: tok),
        ));
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
              clipBehavior: Clip.antiAlias,
              child: url.isEmpty
                  ? Center(
                      child: Text(
                        name.trim().isEmpty ? 'و' : String.fromCharCode(name.trim().runes.first),
                        style: wt(17, color: tok.text, w: FontWeight.w600),
                      ),
                    )
                  : Image.network(url, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => OrnamentBox(tok: tok, icon: Wic(Ics.reels, size: 20, color: tok.gold))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'موهبة ورتّل' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: wt(13.5, color: tok.text, w: FontWeight.w600, h: 1.25),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    what,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: wt(12, color: tok.muted, h: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (handle != widget.app.handle)
            GestureDetector(
              onTap: isFollowed ? null : () => _follow(u),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isFollowed ? tok.surface2 : tok.green,
                  borderRadius: BorderRadius.circular(9),
                  border: isFollowed ? Border.all(color: tok.line2) : null,
                ),
                child: Center(
                  child: Text(
                    isFollowed ? 'متابَع' : 'متابعة',
                    style: wt(12, color: isFollowed ? tok.muted : const Color(0xFF04150F), w: FontWeight.w600, h: 1.2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
