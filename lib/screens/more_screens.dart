import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';

/// البث المباشر — شاشة بسيطة بتقول إنه قريب.
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        title: Text('بث مباشر', style: t(15, w: FontWeight.w600)),
        iconTheme: const IconThemeData(color: C.text, size: 20),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 0, 32, 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.hair)),
                child: Icon(Icons.sensors_rounded, size: 28, color: C.muted.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 22),
              Text('البث المباشر قريب', style: t(18, w: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                'هتقدر تبث تلاوتك أو ابتهالك مباشرة وتتفاعل مع الناس وقتها.',
                textAlign: TextAlign.center,
                style: t(12.5, color: C.muted, h: 1.7),
              ),
              const SizedBox(height: 22),
              GhostButton(label: 'رجوع', onTap: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}

/// الإعدادات — قايمة بسيطة.
class SettingsScreen extends StatelessWidget {
  final AppState app;
  const SettingsScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final me = app.me ?? {};
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        title: Text('الإعدادات', style: t(15, w: FontWeight.w600)),
        iconTheme: const IconThemeData(color: C.text, size: 20),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Surface(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: C.surface2, border: Border.all(color: C.hair)),
                  child: Center(
                    child: Text(
                      (me['name'] ?? 'و').toString().isEmpty ? 'و' : String.fromCharCode((me['name'] ?? 'و').toString().trim().runes.first),
                      style: t(17, w: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((me['name'] ?? '').toString(), style: t(14, w: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('@' + (me['handle'] ?? '').toString(), style: t(11.5, color: C.muted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left_rounded, size: 18, color: C.muted.withValues(alpha: 0.8)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionLabel('الحساب'),
          const SizedBox(height: 8),
          _item(Icons.person_outline_rounded, 'تعديل الملف', 'الاسم والنبذة والبلد'),
          _item(Icons.notifications_none_rounded, 'الإشعارات', 'الإعجابات والتعليقات والمتابعين'),
          _item(Icons.lock_outline_rounded, 'الخصوصية', 'مين يقدر يشوف فيديوهاتك'),
          const SizedBox(height: 18),
          const SectionLabel('التطبيق'),
          const SizedBox(height: 8),
          _item(Icons.info_outline_rounded, 'عن ورتّل', 'الإصدار ١.١.٠'),
          _item(Icons.help_outline_rounded, 'المساعدة', 'أسئلة شائعة'),
          const SizedBox(height: 22),
          GhostButton(
            label: 'تسجيل الخروج',
            icon: Icons.logout_rounded,
            onTap: () async {
              await app.logout();
              if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, String sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.hair),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: C.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t(13.5, w: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(sub, style: t(11, color: C.muted)),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, size: 18, color: C.muted.withValues(alpha: 0.7)),
        ],
      ),
    );
  }
}
