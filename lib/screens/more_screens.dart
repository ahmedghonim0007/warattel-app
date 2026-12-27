import 'package:flutter/material.dart';

import 'notifications_screen.dart';
import 'store_screen.dart';

import '../design/bits.dart';
import '../design/screens.dart';
import '../design/tokens.dart';
import '../store.dart';
import '../design/icons.dart';

/// بث مباشر — تصميم الموك أب (غرفة صوتية).
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(WTheme.green);
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(child: LiveScreenUI(tok: tok)),
    );
  }
}

/// الإعدادات — مظهر التطبيق بأربع ثيمات + الخصوصية.
class SettingsScreen extends StatefulWidget {
  final AppState app;
  const SettingsScreen({super.key, required this.app});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  bool? _privateOverride;

  Future<void> _setPrivate(bool v) async {
    setState(() {
      _busy = true;
      _privateOverride = v;
    });
    try {
      await widget.app.setPrivate(v);
      if (mounted) setState(() => _privateOverride = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _privateOverride = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادرين نحفظ الإعداد — جرب تاني')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final tok = app.tokForPlatform(Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                  ),
                  const Spacer(),
                  Text('الإعدادات', style: wt(13, color: tok.text, w: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                children: [
                  Text('مظهر التطبيق', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final t in WTheme.values.where((t) => !t.premium)) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () => app.setTheme(t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: t == app.theme ? tok.green : tok.surface,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: t == app.theme ? tok.green : tok.hair),
                              ),
                              child: Column(
                                children: [
                                  WIcon(t.icon, size: 17, color: t == app.theme ? Colors.white : tok.muted),
                                  const SizedBox(height: 6),
                                  Text(
                                    t.label,
                                    textAlign: TextAlign.center,
                                    style: wt(8.5, color: t == app.theme ? Colors.white : tok.muted, w: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('الخصوصية', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: tok.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: tok.hair),
                    ),
                    child: Row(
                      children: [
                        Switch(
                          value: _privateOverride ?? app.isPrivate,
                          onChanged: _busy ? null : _setPrivate,
                          activeThumbColor: tok.green,
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('قائمة متابعيني خاصة', style: wt(10.5, color: tok.text, w: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _row(tok, WGlyph.gift, 'المتجر', onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => StoreScreen(app: app),
                    ));
                  }),
                  _row(tok, WGlyph.bell, 'الإشعارات', onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => Scaffold(
                        backgroundColor: tok.bg,
                        body: NotificationsScreen(app: app, tok: tok),
                      ),
                    ));
                  }),
                  _row(tok, WGlyph.info, 'عن ورتل', onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen()));
                  }),
                  _row(tok, WGlyph.help, 'المساعدة', onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpScreen()));
                  }),
                  _row(tok, WGlyph.logout, 'تسجيل الخروج', danger: true, onTap: () => _logout(tok)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(Tok tok) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tok.surface,
        title: Text('تسجيل الخروج؟', style: wt(15, color: tok.text, w: FontWeight.w600)),
        content: Text('هترجع لصفحة الدخول، وحسابك ومقاطعك هتفضل زي ما هي.', style: wt(12.5, color: tok.muted, h: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text('إلغاء', style: wt(12.5, color: tok.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text('خروج', style: wt(12.5, color: tok.danger, w: FontWeight.w600))),
        ],
      ),
    );
    if (yes != true) return;
    await widget.app.logout();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _editProfile(Tok tok) async {
    final app = widget.app;
    final name = TextEditingController(text: (app.me?['name'] ?? '').toString());
    final bio = TextEditingController(text: (app.me?['bio'] ?? '').toString());
    final country = TextEditingController(text: (app.me?['country'] ?? '').toString());
    var saving = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: tok.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تعديل الملف الشخصي', style: wt(15, color: tok.text, w: FontWeight.w600)),
              const SizedBox(height: 14),
              _fieldBox(tok, name, 'الاسم'),
              const SizedBox(height: 10),
              _fieldBox(tok, bio, 'نبذة'),
              const SizedBox(height: 10),
              _fieldBox(tok, country, 'البلد'),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: saving
                    ? null
                    : () async {
                        setSheet(() => saving = true);
                        try {
                          await app.updateProfile(name: name.text.trim(), bio: bio.text.trim(), country: country.text.trim());
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (mounted) setState(() {});
                        } catch (_) {
                          if (ctx.mounted) setSheet(() => saving = false);
                        }
                      },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(12)),
                  child: Center(
                    child: saving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.6, color: Color(0xFF04150F)))
                        : Text('حفظ', style: wt(13.5, color: const Color(0xFF04150F), w: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    name.dispose();
    bio.dispose();
    country.dispose();
  }

  Widget _fieldBox(Tok tok, TextEditingController c, String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: tok.hair),
      ),
      child: TextField(
        controller: c,
        style: wt(13, color: tok.text),
        cursorColor: tok.green,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: wt(12.5, color: tok.muted),
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _row(Tok tok, WGlyph icon, String label, {bool danger = false, VoidCallback? onTap}) {
    final color = danger ? tok.danger : tok.text;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: tok.hair),
      ),
      child: Row(
        children: [
          WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
          const Spacer(),
          Text(label, style: wt(10.5, color: color, w: FontWeight.w500)),
          const SizedBox(width: 8),
          WIcon(icon, size: 15, color: danger ? tok.danger : tok.muted),
        ],
      ),
      ),
    );
  }
}

/// عن ورتل
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(WTheme.green);
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            _PageBar(title: 'عن ورتل', tok: tok),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  Text('ورتّل', style: wd(30, color: tok.gold)),
                  const SizedBox(height: 6),
                  Text('منصة المواهب الصوتية الدينية', style: wt(13, color: tok.muted)),
                  const SizedBox(height: 18),
                  Text(
                    'ورتّل مكان للناس اللي عندها موهبة في التلاوة والابتهال والإنشاد والأذان. تنزّل مقطعك من الكاميرا أو ترفعه من المعرض، والتطبيق بيفحص الصوت والكلام والمشهد قبل النشر، والناس بتتفرج وبتعجب وبتعلّق وبتتابع.',
                    style: wt(13, color: tok.text, h: 1.75),
                  ),
                  const SizedBox(height: 18),
                  _kv(tok, 'الإصدار', '1.13.0'),
                  _kv(tok, 'المنصة', 'أندرويد'),
                  _kv(tok, 'اللغة', 'عربي'),
                  _kv(tok, 'الموقع', 'ghonim-dml.pages.dev'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(Tok tok, String k, String v) => Container(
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

/// المساعدة
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(WTheme.green);
    const qa = <(String, String)>[
      ('إزاي أنزّل مقطع؟', 'من زرار + في النص تحت: تصوير فيديو من الكاميرا أو رفع من المعرض، وبعدها تكتب وصف وتختار النوع وتنشر.'),
      ('أطول مقطع كام ثانية؟', 'خمس دقايق كحد أقصى، وحجم الملف لحد ٢٤ ميجا.'),
      ('ليه المقطع اترفض؟', 'التطبيق بيفحص الصوت والكلام والمشهد. لو الصوت مش واضح أو المشهد مش مناسب بيظهرلك سبب الرفض وتقدر تعيد الرفع.'),
      ('إزاي أغيّر الغلاف؟', 'في شاشة الرفع اضغط «تغيير الغلاف» واختار صورة من المعرض.'),
      ('مين بيشوف الفيديو؟', 'اللي تختاره في «من يشاهد»: الجميع، أو المتابعين فقط، أو أنا فقط.'),
      ('إزاي أعرف مين تفاعل مع مقاطعي؟', 'من تاب الإشعارات في الشريط السفلي: تعليقات وإعجابات ومتابعين جدد.'),
    ];
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            _PageBar(title: 'المساعدة', tok: tok),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                itemCount: qa.length,
                separatorBuilder: (_, __) => Divider(height: 24, color: tok.hair),
                itemBuilder: (ctx, i) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(qa[i].$1, style: wt(13.5, color: tok.text, w: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(qa[i].$2, style: wt(12.5, color: tok.muted, h: 1.7)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  final String title;
  final Tok tok;
  const _PageBar({required this.title, required this.tok});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: tok.surface2, shape: BoxShape.circle),
              child: Center(child: WIcon(WGlyph.chevronLeft, size: 16, color: tok.text, mirror: true)),
            ),
          ),
          const Spacer(),
          Text(title, style: wt(15, color: tok.text, w: FontWeight.w600)),
          const Spacer(),
          const SizedBox(width: 30),
        ],
      ),
    );
  }
}
