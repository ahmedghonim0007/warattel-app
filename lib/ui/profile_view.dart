import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'ornament.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../countries.dart';
import '../design/frames.dart';
import '../design/tokens.dart';
import '../features.dart';
import '../util.dart';
import 'ic.dart';

/// صفحة الموهبة — بالتصميم المعتمد: غلاف + صورة نصها على الغلاف + أرقام + تابات + شبكة.
class ProfileView extends StatefulWidget {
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
  final String frame;
  final String cover;
  final double coverScale;
  final double coverOffsetX;
  final double coverOffsetY;
  final List<String> kinds;
  final bool verified;

  /// الاسم جوه قبة جامع (بيجي من الثيم).
  final bool dome;
  final bool isLive;
  final VoidCallback? onLive;
  final VoidCallback? onStartLive;
  final num followers;
  final num following;
  final num likes;
  final List posts;
  final bool isMe;
  final bool following_;
  final VoidCallback? onBack;
  final VoidCallback? onFollow;
  final VoidCallback? onMessage;
  final VoidCallback? onChallenge;
  final VoidCallback? onSupport;
  final VoidCallback? onEdit;
  final ValueChanged<Map>? onOpenPost;
  final ValueChanged<String>? onTab;
  final void Function(String kind)? onStat;
  final VoidCallback? onSettings;
  final VoidCallback? onSaved;
  final VoidCallback? onMenu;
  final VoidCallback? onCover;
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
    this.frame = '',
    this.cover = '',
    this.coverScale = 1,
    this.coverOffsetX = 0,
    this.coverOffsetY = 0,
    this.kinds = const [],
    this.verified = false,
    this.dome = false,
    this.isLive = false,
    this.onLive,
    this.onStartLive,
    this.followers = 0,
    this.following = 0,
    this.likes = 0,
    this.isMe = false,
    this.following_ = false,
    this.onBack,
    this.onFollow,
    this.onMessage,
    this.onChallenge,
    this.onSupport,
    this.onEdit,
    this.onOpenPost,
    this.onTab,
    this.onStat,
    this.onSettings,
    this.onSaved,
    this.onMenu,
    this.onCover,
    this.onPrivacy,
    this.onReportProfile,
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String tab = 'all';
  BuildContext? _ctx;

  Tok get tok => widget.tok;

  static const _kinds = [
    ('all', 'الكل', ''),
    ('tilawa', 'تلاوات', 'تلاوة'),
    ('ibtihal', 'ابتهالات', 'ابتهال'),
    ('adhan', 'أذان', 'أذان'),
    ('inshuda', 'إنشاد', 'إنشودة'),
    ('contest', 'المسابقات', 'مسابقة'),
  ];

  String _kindLabel(String k) {
    for (final e in _kinds) {
      if (e.$1 == k) return e.$3.isEmpty ? 'مقطع' : e.$3;
    }
    return 'مقطع';
  }

  List<Map> get _all => widget.posts.whereType<Map>().toList();

  List<Map> get _shown {
    if (tab == 'all') return _all;
    if (tab == 'contest') return _all.where((p) => (p['kind'] ?? '') == 'contest' || (p['audio'] ?? '').toString().contains('مسابق')).toList();
    return _all.where((p) => (p['kind'] ?? 'tilawa') == tab).toList();
  }

  int _countOf(String key) {
    if (key == 'all') return _all.length;
    if (key == 'contest') return _all.where((p) => (p['kind'] ?? '') == 'contest').length;
    return _all.where((p) => (p['kind'] ?? 'tilawa') == key).length;
  }


  Future<void> _shareProfile() async {
    final url = 'https://ghonim-dml.pages.dev/app?a=warattel&u=${widget.handle}';
    try {
      await SharePlus.instance.share(ShareParams(text: '$url\n${widget.name.isEmpty ? 'ورتّل' : widget.name} على ورتّل'));
    } catch (_) {}
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: 'https://ghonim-dml.pages.dev/app?a=warattel&u=${widget.handle}'));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الصفحة')));
    }
  }

  void _menuSheet() {
    final t = tok;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Wic(Ics.share, size: 18, color: t.text),
              title: Text('مشاركة الصفحة', style: wt(13, color: t.text)),
              onTap: () {
                Navigator.of(ctx).pop();
                _shareProfile();
              },
            ),
            if (widget.onSaved != null)
              ListTile(
                leading: Wic(Ics.bookmark, size: 18, color: t.text),
                title: Text('المحفوظات', style: wt(13, color: t.text)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  widget.onSaved!();
                },
              ),
            if (widget.isMe && widget.onSettings != null)
              ListTile(
                leading: Wic(Ics.gear, size: 18, color: t.text),
                title: Text('الإعدادات', style: wt(13, color: t.text)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  widget.onSettings!();
                },
              ),
            if (!widget.isMe && widget.onReportProfile != null)
              ListTile(
                leading: Wic(Ics.dots, size: 18, color: t.danger),
                title: Text('بلاغ عن الحساب', style: wt(13, color: t.danger)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  widget.onReportProfile!();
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
    _ctx = context;
    return ColoredBox(
      color: tok.bg,
      child: RefreshIndicator(
        color: tok.green,
        backgroundColor: tok.surface,
        onRefresh: () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 2),
              _topBar(),
              _cover(),
              const SizedBox(height: 4),
              if (kLiveEnabled && widget.isLive) ...[
                const SizedBox(height: 4),
                Center(
                  child: GestureDetector(
                    onTap: widget.onLive,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('مباشر دلوقتي', style: wt(11, color: Colors.white, w: FontWeight.w700, h: 1.2)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              _name(),
              const SizedBox(height: 10),
              _chips(),
              if (widget.verified) ...[
                const SizedBox(height: 10),
                _award(),
              ],
              if (resolveCountry(widget.country).isNotEmpty) ...[
                const SizedBox(height: 8),
                _country(),
              ],
              const SizedBox(height: 16),
              _stats(),
              if (widget.bio.isNotEmpty) ...[
                const SizedBox(height: 14),
                _bioText(),
              ],
              if (widget.link.isNotEmpty) ...[
                const SizedBox(height: 8),
                _linkRow(),
              ],
              const SizedBox(height: 16),
              _buttons(),
              const SizedBox(height: 16),
              _tabs(),
              const SizedBox(height: 8),
              _grid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _circle(Ics.back, () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.of(_ctx!).maybePop();
            }
          }),
          const Spacer(),
          Text('صفحة الموهبة', style: wt(13.5, color: tok.muted, w: FontWeight.w600)),
          const Spacer(),
          _circle(Ics.dots, _menuSheet, iconSize: 18),
        ],
      ),
    );
  }

  Widget _circle(Ico ico, VoidCallback? onTap, {double iconSize = 18}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: tok.surface2, shape: BoxShape.circle),
        child: Center(child: Wic(ico, size: iconSize, color: tok.text)),
      ),
    );
  }

  Widget _cover() {
    final coverUrl = widget.cover.isEmpty ? '' : (widget.cover.startsWith('http') ? widget.cover : kBase + widget.cover);
    final avatarUrl = widget.avatar.isEmpty ? '' : (widget.avatar.startsWith('http') ? widget.avatar : kBase + widget.avatar);
    return SizedBox(
      height: 186,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 126,
            child: GestureDetector(
              onTap: widget.onCover,
              child: ColoredBox(
                color: tok.surface2,
                child: coverUrl.isEmpty
                    ? OrnamentBox(tok: tok, arch: true)
                    : ClipRect(
                        child: Transform.translate(
                          offset: Offset(widget.coverOffsetX * 360, widget.coverOffsetY * 126),
                          child: Transform.scale(
                            scale: widget.coverScale <= 0 ? 1 : widget.coverScale,
                            alignment: Alignment.center,
                            child: Image.network(
                              coverUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) => const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          if (widget.onCover != null)
            Positioned(
              bottom: 66,
              left: 14,
              child: GestureDetector(
                onTap: widget.onCover,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  child: const Center(child: Wic(Ics.camera, size: 15, color: Colors.white)),
                ),
              ),
            ),
          Positioned(
            top: 74,
            left: 0,
            right: 0,
            child: Center(
              child: framedAvatar(
                frameId: widget.frame,
                size: 108,
                child: Container(
                  color: tok.surface2,
                  child: avatarUrl.isEmpty
                      ? Center(child: Text(_initial(), style: wt(30, color: tok.text, w: FontWeight.w600)))
                      : Image.network(avatarUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(_initial(), style: wt(30, color: tok.text, w: FontWeight.w600)))),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _initial() => widget.name.trim().isEmpty ? 'و' : String.fromCharCode(widget.name.trim().runes.first);

  Widget _name() {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            widget.name.isEmpty ? 'موهبة ورتّل' : widget.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: wt(18, color: tok.text, w: FontWeight.w700, h: 1.25),
          ),
        ),
        if (widget.verified) ...[
          const SizedBox(width: 6),
          VerifiedSeal(size: 16, color: tok.gold),
        ],
      ],
    );
    if (!widget.dome) return row;
    // الاسم جوه قبة جامع، والغلاف فوقها مباشرة.
    return Transform.translate(
      offset: const Offset(0, -14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 244),
          child: SizedBox(
            height: 118,
            child: CustomPaint(
              painter: DomePainter(
                fill: tok.surface.withValues(alpha: tok.isDark ? 0.62 : 0.90),
                stroke: tok.gold.withValues(alpha: 0.6),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 58, 14, 14),
                child: Align(alignment: Alignment.bottomCenter, child: row),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const Map<String, Ico> _kindIcons = {
    'قارئ قرآن': Ics.audio,
    'تلاوة قرآن': Ics.audio,
    'مبتهل': Ics.audio,
    'منشد': Ics.audio,
    'مؤذن': Ics.bell,
    'داعية إلى الله': Ics.comment,
    'مؤثر ديني': Ics.person,
    'مؤثر': Ics.person,
    'أخرى': Ics.dots,
  };

  Widget _chips() {
    if (widget.kinds.isNotEmpty) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final k in widget.kinds)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: tok.green.withValues(alpha: tok.isDark ? 0.14 : 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wic(_kindIcons[k] ?? Ics.audio, size: 13, color: tok.isDark ? tok.green : const Color(0xFF0E8A63)),
                  const SizedBox(width: 6),
                  Text(k, style: wt(11, color: tok.isDark ? tok.green : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.2)),
                ],
              ),
            ),
        ],
      );
    }
    final kinds = <String>{};
    for (final p in _all) {
      final k = (p['kind'] ?? 'tilawa').toString();
      if (k != 'all') kinds.add(k);
    }
    final list = kinds.take(2).toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final k in list)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: tok.green.withValues(alpha: tok.isDark ? 0.14 : 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wic(Ics.audio, size: 13, color: tok.isDark ? tok.green : const Color(0xFF0E8A63)),
                const SizedBox(width: 6),
                Text(
                  k == 'ibtihal' ? 'ابتهال ومديح' : (k == 'adhan' ? 'أذان' : (k == 'inshuda' ? 'إنشاد' : 'تلاوة قرآن')),
                  style: wt(11, color: tok.isDark ? tok.green : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.2),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _award() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: tok.gold.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tok.gold.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 13, color: tok.gold),
            const SizedBox(width: 6),
            Text('موهبة موثّقة في ورتّل', style: wt(10.5, color: tok.gold, w: FontWeight.w600, h: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _country() {
    final name = resolveCountry(widget.country);
    if (name.isEmpty) return const SizedBox.shrink();
    final flag = flagOf(name);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(name, style: wt(11.5, color: tok.muted, h: 1.2)),
        if (flag.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(flag, style: const TextStyle(fontSize: 13, height: 1.1)),
        ],
      ],
    );
  }

  Widget _stats() {
    Widget cell(String value, String label, String kind) => Expanded(
          child: GestureDetector(
            onTap: kind == 'following' ? null : () => widget.onStat?.call(kind),
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                Text(value, style: wt(15, color: tok.text, w: FontWeight.w700, h: 1.2)),
                const SizedBox(height: 3),
                Text(label, style: wt(10.5, color: tok.muted, h: 1.2)),
              ],
            ),
          ),
        );
    Widget sep() => Container(width: 1, height: 22, color: tok.hair);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          cell(arShort(widget.followers), 'متابع', 'followers'),
          sep(),
          cell(arShort(widget.likes), 'إعجاب', 'likers'),
          sep(),
          cell(arShort(_all.length), 'مقطع', 'posts'),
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
    final parts = widget.bio.split(RegExp(r'\s+'));
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final w = parts[i];
      final isUrl = _urlRe.hasMatch(w);
      spans.add(TextSpan(
        text: i == parts.length - 1 ? w : w + ' ',
        style: isUrl
            ? wt(11.5, color: tok.isDark ? const Color(0xFF7FD9B4) : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.7)
            : wt(11.5, color: tok.muted, h: 1.7),
        recognizer: isUrl ? (TapGestureRecognizer()..onTap = () => _open(w)) : null,
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: RichText(textAlign: TextAlign.center, textDirection: TextDirection.rtl, text: TextSpan(children: spans)),
    );
  }

  Widget _linkRow() {
    return Center(
      child: GestureDetector(
        onTap: () => _open(widget.link),
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Wic(Ics.share, size: 12, color: Color(0xFF7FD9B4)),
            const SizedBox(width: 5),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                widget.link,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: wt(11, color: tok.isDark ? const Color(0xFF7FD9B4) : const Color(0xFF0E8A63), w: FontWeight.w600, h: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buttons() {
    Widget outline(Ico ico, String label, VoidCallback? onTap) => GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: tok.isDark ? 0.075 : 0.6), width: 0.9),
              color: tok.surface,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wic(ico, size: 14, color: tok.text),
                const SizedBox(width: 6),
                Text(label, style: wt(11.5, color: tok.text, w: FontWeight.w600)),
              ],
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: widget.isMe ? widget.onEdit : widget.onFollow,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: widget.isMe ? tok.surface2 : tok.green,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    widget.isMe ? 'تعديل' : (widget.following_ ? 'متابَع' : 'متابعة'),
                    style: wt(12.5, color: widget.isMe ? tok.text : Colors.white, w: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
          if (kLiveEnabled && widget.isMe && widget.onStartLive != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: widget.onStartLive,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: widget.isLive ? const Color(0xFFE53935) : tok.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: widget.isLive ? const Color(0xFFE53935) : tok.hair),
                ),
                child: Row(
                  children: [
                    Wic(Ics.play, size: 13, color: widget.isLive ? Colors.white : tok.text),
                    const SizedBox(width: 6),
                    Text(widget.isLive ? 'بث شغال' : 'ابدأ بث', style: wt(11.5, color: widget.isLive ? Colors.white : tok.text, w: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
          if (!widget.isMe) ...[
          const SizedBox(width: 8),
          outline(Ics.heart, 'دعم وتصويت', widget.onSupport),
          const SizedBox(width: 8),
          outline(Ics.audio, 'تحدي', widget.onChallenge),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onMessage,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: tok.hair),
                color: tok.surface,
              ),
              child: Center(child: Wic(Ics.share, size: 15, color: tok.text)),
            ),
          ),
          ],
        ],
      ),
    );
  }

  Widget _tabs() {
    final keys = ['all', 'tilawa', 'ibtihal', 'adhan', 'contest'];
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final k in keys)
            GestureDetector(
              onTap: () {
                setState(() => tab = k);
                widget.onTab?.call(k);
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${_labelOf(k)} (${_countOf(k)})',
                      style: tab == k
                          ? wt(12.5, color: tok.green, w: FontWeight.w700, h: 1.2)
                          : wt(12, color: tok.muted, w: FontWeight.w500, h: 1.2),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 2,
                      width: tab == k ? 28 : 0,
                      decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(2)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _labelOf(String k) {
    switch (k) {
      case 'tilawa':
        return 'تلاوات';
      case 'ibtihal':
        return 'ابتهالات';
      case 'adhan':
        return 'أذان';
      case 'contest':
        return 'المسابقات';
      default:
        return 'الكل';
    }
  }

  Widget _grid() {
    final list = _shown;
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 40, 18, 40),
        child: Center(child: Text('لسه مفيش فيديوهات هنا', style: wt(12.5, color: tok.dim))),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 3 / 4.2,
        ),
        itemCount: list.length,
        itemBuilder: (ctx, i) => _tile(list[i]),
      ),
    );
  }

  Widget _tile(Map post) {
    final t = (post['thumb'] ?? '').toString();
    final url = t.isEmpty ? '' : (t.startsWith('http') ? t : kBase + t);
    final kind = (post['kind'] ?? 'tilawa').toString();
    final secs = (post['duration'] ?? 0) as num;
    final dur = secs <= 0 ? '' : '${(secs ~/ 60)}:${(secs % 60).toInt().toString().padLeft(2, '0')}';
    return GestureDetector(
      onTap: () => widget.onOpenPost?.call(post),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url.isNotEmpty)
              Image.network(url, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => OrnamentBox(tok: tok, icon: Wic(Ics.reels, size: 20, color: tok.gold)))
            else
              OrnamentBox(tok: tok, icon: Wic(Ics.reels, size: 20, color: tok.gold)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0, 0.5],
                  colors: [Color(0xB3000000), Color(0x00000000)],
                ),
              ),
            ),
            if ((post['visibility'] ?? 'everyone') == 'me')
              Positioned(
                top: 5,
                left: 5,
                child: GestureDetector(
                  onTap: () => widget.onPrivacy?.call(post),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(6)),
                    child: const Wic(Ics.lock, size: 12, color: Colors.white),
                  ),
                ),
              ),
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(6)),
                child: Text(_kindLabel(kind), style: wt(8.5, color: Colors.white, w: FontWeight.w600, h: 1.1)),
              ),
            ),
            Positioned(
              bottom: 5,
              right: 6,
              left: 6,
              child: Row(
                children: [
                  const Wic(Ics.play, size: 9, color: Colors.white),
                  const SizedBox(width: 3),
                  Text(arShort((post['views'] ?? post['likes'] ?? 0) as num), style: wt(9.5, color: Colors.white, w: FontWeight.w600, h: 1.1)),
                  const Spacer(),
                  if (dur.isNotEmpty) Text(dur, style: wt(9.5, color: Colors.white.withValues(alpha: 0.9), h: 1.1)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// قبة الجامع اللي شايلة اسم الموهبة: قوس مدبّب بحواف ناعمة وقاعدة مستقيمة.
class DomePainter extends CustomPainter {
  final Color fill;
  final Color stroke;
  const DomePainter({required this.fill, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.52)
      ..cubicTo(0, h * 0.22, w * 0.20, h * 0.03, w * 0.5, h * 0.03)
      ..cubicTo(w * 0.80, h * 0.03, w, h * 0.22, w, h * 0.52)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = stroke,
    );
    // رأس القبة الصغير
    final finial = Paint()..color = stroke;
    canvas.drawCircle(Offset(w * 0.5, h * 0.012), 2.6, finial);
    canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.5, h * 0.03), width: 1.6, height: h * 0.05), finial);
  }

  @override
  bool shouldRepaint(DomePainter old) => old.fill != fill || old.stroke != stroke;
}
