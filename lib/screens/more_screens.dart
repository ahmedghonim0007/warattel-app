import 'package:flutter/material.dart';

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

  Future<void> _setPrivate(bool v) async {
    setState(() => _busy = true);
    try {
      await widget.app.setPrivate(v);
    } catch (_) {}
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final tok = tokFor(app.theme, platform: Theme.of(context).brightness);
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
                      for (final t in WTheme.values) ...[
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
                  const SizedBox(height: 8),
                  Text(
                    app.theme == WTheme.system ? 'بيتبع ثيم الجهاز لحد ما تختار بنفسك' : 'ثابت على ${app.theme.label}',
                    style: wt(9.5, color: tok.muted),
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
                          value: app.isPrivate,
                          onChanged: _busy ? null : _setPrivate,
                          activeThumbColor: tok.green,
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('قائمة متابعيني خاصة', style: wt(10.5, color: tok.text, w: FontWeight.w500)),
                            Text(
                              'لما حد يفتح قائمة متابعينك هيلاقيها خاصة',
                              style: wt(8.5, color: tok.muted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _row(tok, WGlyph.person, 'تعديل الملف الشخصي'),
                  _row(tok, WGlyph.bell, 'الإشعارات'),
                  _row(tok, WGlyph.info, 'عن ورتل'),
                  _row(tok, WGlyph.help, 'المساعدة'),
                  GestureDetector(
                    onTap: () async {
                      await app.logout();
                      if (context.mounted) Navigator.of(context).maybePop();
                    },
                    child: _row(tok, WGlyph.logout, 'تسجيل الخروج', danger: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Tok tok, WGlyph icon, String label, {bool danger = false}) {
    final color = danger ? tok.danger : tok.text;
    return Container(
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
    );
  }
}
