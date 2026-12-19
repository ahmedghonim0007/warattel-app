import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../util.dart';
import 'ic.dart';

/// صفحة موهبة — نفس موك أب ورتّل المعتمد (هيدر بإضاءة، شارة توثيق، أرقام، شبكة فيديوهات).
class ProfileView extends StatelessWidget {
  final Tok tok;
  final String name;
  final String handle;
  final String bio;
  final String country;
  final String role;
  final String code;
  final num age;
  final String gender;
  final String link;
  final String avatar;
  final num followers;
  final num following;
  final num likes;
  final List posts;
  final bool isMe;
  final bool following_;
  final VoidCallback? onBack;
  final VoidCallback? onFollow;
  final VoidCallback? onMessage;
  final VoidCallback? onEdit;
  final ValueChanged<Map>? onOpenPost;
  final String tab; // 'videos' | 'audio' | 'about'
  final ValueChanged<String>? onTab;
  final void Function(String kind)? onStat;
  final VoidCallback? onSettings;
  final VoidCallback? onSaved;
  final ValueChanged<Map>? onPrivacy;
  final VoidCallback? onReportProfile;

  const ProfileView({
    super.key,
    required this.tok,
    required this.name,
    required this.handle,
    required this.bio,
    required this.country,
    required this.posts,
    this.role = 'قارئ',
    this.code = '',
    this.age = 0,
    this.gender = '',
    this.link = '',
    this.avatar = '',
    this.followers = 0,
    this.following = 0,
    this.likes = 0,
    this.isMe = false,
    this.following_ = false,
    this.onBack,
    this.onFollow,
    this.onMessage,
    this.onEdit,
    this.onOpenPost,
    this.tab = 'videos',
    this.onTab,
    this.onStat,
    this.onSettings,
    this.onSaved,
    this.onPrivacy,
    this.onReportProfile,
  });

  @override
  Widget build(BuildContext context) {
    _ctx = context;
    return ColoredBox(
      color: tok.bg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // تدرّج علوي هادي + إضاءة خضراء
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.46, 1],
                  colors: [
                    tok.isDark ? const Color(0xFF0C1712) : tok.surface,
                    tok.bg,
                    tok.bg,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -70,
            right: -40,
            width: 300,
            height: 260,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [tok.green.withValues(alpha: 0.16), tok.green.withValues(alpha: 0)],
                    stops: const [0, 0.68],
                  ),
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top + 8),
                _topBar(context),
                const SizedBox(height: 0),
                _header(),
                const SizedBox(height: 42),
                _stats(),
                const SizedBox(height: 18),
                _buttons(),
                const SizedBox(height: 18),
                _grid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (!isMe)
            _circle(Ics.back, () {
              if (onBack != null) {
                onBack!();
              } else {
                Navigator.of(context).maybePop();
              }
            })
          else
            const SizedBox.shrink(),
          const Spacer(),
          if (onSettings != null) ...[
            _circle(Ics.gear, onSettings, iconSize: 19),
            const SizedBox(width: 8),
          ],
          if (onSaved != null) _circle(Ics.bookmark, onSaved, iconSize: 19),
          if (!isMe && onReportProfile != null) ...[
            const SizedBox(width: 8),
            _circle(Ics.dots, onReportProfile, iconSize: 18),
          ],
        ],
      ),
    );
  }

  Future<void> _shareSheet() async {
    final url = 'https://ghonim-dml.pages.dev/app?a=warattel&u=$handle';
    try {
      await SharePlus.instance.share(ShareParams(text: '$url\n${name.isEmpty ? 'ورتّل' : name} على ورتّل'));
    } catch (_) {}
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: 'https://ghonim-dml.pages.dev/app?a=warattel&u=$handle'));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الصفحة')));
  }

  void _menu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D1310),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Wic(Ics.share, size: 18, color: Colors.white),
              title: Text('نسخ رابط الصفحة', style: wt(13.5, color: Colors.white, w: FontWeight.w500)),
              onTap: () {
                Navigator.of(ctx).pop();
                _copyLink(ctx);
              },
            ),
            ListTile(
              leading: const Wic(Ics.close, size: 18, color: Colors.white54),
              title: Text('إلغاء', style: wt(13.5, color: Colors.white54)),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(Ico ico, VoidCallback? onTap, {double iconSize = 20}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: tok.surface2, shape: BoxShape.circle),
        child: Center(child: Wic(ico, size: iconSize, color: tok.text)),
      ),
    );
  }

  static BuildContext? _ctx;

  Widget _header() {
    final chips = <Widget>[
      _chip(role.isEmpty ? 'قارئ' : role, on: true),
      if (age > 0) _chip('$age سنة', on: false),
      if (gender == 'male') _chip('ذكر', on: false, color: const Color(0xFF3B82F6)),
      if (gender == 'female') _chip('أنثى', on: false, color: const Color(0xFFEC4899)),
      if (country.isNotEmpty) _chip(country, on: false),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الأفاتار
          SizedBox(
            width: 86,
            height: 86,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tok.surface2,
                    border: Border.all(color: tok.isDark ? tok.bg : tok.surface2, width: 2.5),
                    boxShadow: [BoxShadow(color: tok.green.withValues(alpha: 0.55), spreadRadius: 2, blurRadius: 0)],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatar.isEmpty
                      ? _initial()
                      : Image.network(avatar.startsWith('http') ? avatar : kBase + avatar, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial()),
                ),
                const Positioned(bottom: 0, left: -4, child: VerifiedSeal(size: 19)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name.isEmpty ? 'موهبة ورتّل' : name,
            style: wt(20, color: tok.text, w: FontWeight.w600, h: 1.25).copyWith(letterSpacing: -0.3),
          ),
          const SizedBox(height: 3),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('@${handle.isEmpty ? 'warattel' : handle}', style: wt(12.5, color: tok.muted, h: 1.3)),
            ),
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (_ctx != null && _ctx!.mounted) {
                  ScaffoldMessenger.of(_ctx!).showSnackBar(const SnackBar(content: Text('تم نسخ الآي دي')));
                }
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ID: $code', style: wt(10.5, color: tok.dim, h: 1.2).copyWith(letterSpacing: 0.3)),
                  const SizedBox(width: 5),
                  Wic(Ics.copy, size: 12, color: tok.dim),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(children: chips.map((c) => Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: c)).toList()),
          if (bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            _bioText(),
          ],
          if (link.isNotEmpty) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _open(link),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Wic(Ics.share, size: 12, color: Color(0xFF7FD9B4)),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      link,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: wt(11.5, color: tok.isDark ? const Color(0xFF7FD9B4) : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static final RegExp _urlRe = RegExp(r'^(https?://\S+|www\.\S+|[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+/\S*|[A-Za-z0-9-]+\.(com|net|org|io|me|tv|co|app|dev|link|site|xyz|info)(/\S*)?)$', caseSensitive: false);

  Future<void> _open(String raw) async {
    var u = raw;
    if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'https://' + u;
    final uri = Uri.tryParse(u);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Widget _bioText() {
    final parts = bio.split(RegExp(r'\s+'));
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final w = parts[i];
      final isUrl = _urlRe.hasMatch(w);
      spans.add(TextSpan(
        text: i == parts.length - 1 ? w : w + ' ',
        style: isUrl
            ? wt(12.5, color: tok.isDark ? const Color(0xFF7FD9B4) : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.6)
            : wt(12.5, color: tok.muted, h: 1.6),
        recognizer: isUrl ? (TapGestureRecognizer()..onTap = () => _open(w)) : null,
      ));
    }
    return RichText(textDirection: TextDirection.rtl, text: TextSpan(children: spans));
  }

  Widget _initial() => Center(
        child: Text(
          name.trim().isEmpty ? 'و' : String.fromCharCode(name.trim().runes.first),
          style: wt(30, color: tok.text, w: FontWeight.w600),
        ),
      );

  Widget _chip(String label, {required bool on, Color? color}) {
    final c = color ?? (on ? (tok.isDark ? tok.green : const Color(0xFF0E8A63)) : tok.muted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: on ? tok.green.withValues(alpha: tok.isDark ? 0.12 : 0.18) : (color != null ? color.withValues(alpha: 0.14) : tok.surface2),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (color != null) ...[
            Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 5),
          ],
          Text(label, style: wt(11, color: c, w: FontWeight.w500, h: 1.2)),
        ],
      ),
    );
  }

  Widget _stats() {
    Widget cell(String value, String label, String kind) => Expanded(
          child: GestureDetector(
            onTap: kind == 'following' ? null : () => onStat?.call(kind),
            behavior: HitTestBehavior.opaque,
            child: Column(
            children: [
              Text(value, style: wt(15.5, color: tok.text, w: FontWeight.w600, h: 1.2)),
              const SizedBox(height: 3),
              Text(label, style: wt(10.5, color: tok.muted, h: 1.2)),
            ],
          ),
          ),
        );
    Widget sep() => Container(width: 1, height: 24, color: tok.hair);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          cell(arCount(followers), 'متابع', 'followers'),
          sep(),
          cell(arCount(following), 'يتابع', 'following'),
          sep(),
          cell(arCount(likes), 'إعجاب', 'likers'),
        ],
      ),
    );
  }

  Widget _buttons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: isMe ? onEdit : onFollow,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: isMe ? (tok.isDark ? tok.surface2 : Colors.white) : tok.green,
                  borderRadius: BorderRadius.circular(11),
                  border: isMe ? Border.all(color: tok.isDark ? tok.line2 : const Color(0xFFDCE3DF)) : null,
                ),
                child: Center(
                  child: Text(
                    isMe ? 'تعديل الملف' : (following_ ? 'متابَع' : 'متابعة'),
                    style: wt(13, color: isMe ? tok.text : const Color(0xFF04150F), w: FontWeight.w600, h: 1.2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _shareSheet,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tok.surface2,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: tok.line2),
              ),
              child: Center(child: Wic(Ics.share, size: 17, color: tok.text)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    Widget t(String key, String label) {
      final on = tab == key;
      return GestureDetector(
        onTap: () => onTab?.call(key),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 22),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: wt(12.5, color: on ? tok.text : tok.dim, w: on ? FontWeight.w600 : FontWeight.w500, h: 1.2),
                ),
                const SizedBox(height: 7),
                Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: on ? tok.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
      child: Row(
        children: [
          t('videos', 'الفيديوهات'),
          t('audio', 'صوتيات'),
          t('about', 'عن'),
        ],
      ),
    );
  }

  double _textWidth(String s) => s.length * 7.0;

  Widget _content() {
    switch (tab) {
      case 'audio':
        final audio = posts.whereType<Map>().where((p) {
          final a = (p['audio'] ?? '').toString();
          return a.contains('أذان') || a.contains('ابتهال') || a.contains('إنشاد');
        }).toList();
        if (audio.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 40, 18, 40),
            child: Center(child: Text('لسه مفيش صوتيات', style: wt(12.5, color: tok.dim))),
          );
        }
        return _gridOf(audio);
      case 'about':
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (bio.isNotEmpty) ...[
                Text('نبذة', style: wt(12, color: tok.muted, w: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(bio, style: wt(13, color: tok.text, h: 1.7)),
                const SizedBox(height: 18),
              ],
              _aboutRow('الحساب', '@$handle'),
              if (country.isNotEmpty) _aboutRow('البلد', country),
              if (role.isNotEmpty) _aboutRow('النوع', role),
              _aboutRow('الفيديوهات', arCount(posts.length)),
            ],
          ),
        );
      default:
        return _grid();
    }
  }

  Widget _aboutRow(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
      child: Row(
        children: [
          Text(k, style: wt(12.5, color: tok.muted)),
          const Spacer(),
          Text(v, style: wt(12.5, color: tok.text, w: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _gridOf(List<Map> list) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 3 / 4,
        ),
        itemCount: list.length,
        itemBuilder: (ctx, i) => _tile(list[i]),
      ),
    );
  }

  Widget _grid() {
    final list = posts.whereType<Map>().toList();
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 40, 18, 40),
        child: Center(child: Text('لسه مفيش فيديوهات', style: wt(12.5, color: tok.dim))),
      );
    }
    return _gridOf(list);
  }

  Widget _tile(Map post) {
    final t = (post['thumb'] ?? '').toString();
    final url = t.isEmpty ? '' : (t.startsWith('http') ? t : kBase + t);
    return GestureDetector(
      onTap: () => onOpenPost?.call(post),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url.isNotEmpty)
              Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: tok.surface2))
            else
              ColoredBox(color: tok.surface2),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0, 0.45],
                  colors: [Color(0x9E000000), Color(0x00000000)],
                ),
              ),
            ),
            if ((post['visibility'] ?? 'everyone') == 'me')
              Positioned(
                top: 5,
                left: 5,
                child: GestureDetector(
                  onTap: () => onPrivacy?.call(post),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(6)),
                    child: const Wic(Ics.lock, size: 12, color: Colors.white),
                  ),
                ),
              ),
            Positioned(
              bottom: 5,
              right: 6,
              child: Row(
                children: [
                  const Wic(Ics.play, size: 9, color: Colors.white),
                  const SizedBox(width: 3),
                  Text(
                    arCount((post['views'] ?? post['likes'] ?? 0) as num),
                    style: wt(10, color: Colors.white, w: FontWeight.w600, h: 1.1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
