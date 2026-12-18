import 'package:flutter/material.dart';

import 'concepts.dart';
import 'ornaments.dart';

/// كل شاشات التطبيق على نفس الاتجاه البصري — للعرض والاختيار.
class ConceptApp extends StatelessWidget {
  final Concept c;
  const ConceptApp({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9EAEC),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.label,
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A1D21)),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Wrap(
              spacing: 14,
              runSpacing: 16,
              children: [
                _phone(FeedScreen(c: c), 'الفيديوهات'),
                _phone(ExploreList(c: c), 'استكشاف'),
                _phone(UploadScreenC(c: c), 'رفع فيديو'),
                _phone(ProfileScreenC(c: c), 'ملفي'),
                _phone(SearchScreenC(c: c), 'بحث'),
                _phone(LiveScreenC(c: c), 'بث مباشر'),
                _phone(SettingsScreenC(c: c), 'الإعدادات'),
                _phone(NotificationsScreenC(c: c), 'الإشعارات'),
                _phone(CompetitionsScreenC(c: c), 'المسابقات'),
                _phone(AdminScreenC(c: c), 'تقارير الإدارة'),
                _phone(FirstRunScreenC(c: c), 'أول تشغيل'),
                _phone(CommentsScreenC(c: c), 'تعليقات'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phone(Widget child, String label) {
    return SizedBox(
      width: 268,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: 'Tajawal', fontSize: 12, color: c.muted == const Color(0xFF8A8A8A) ? const Color(0xFF4B5057) : const Color(0xFF4B5057), fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            height: 520,
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x22000000)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(color: c.bg, child: child),
          ),
        ],
      ),
    );
  }
}

Widget _h(Concept c, String title, {Widget? trailing}) {
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 9),
        child: Row(
          children: [
            Text(title, style: cs(c, 15, w: FontWeight.w700)),
            const Spacer(),
            if (trailing != null) trailing,
          ],
        ),
      ),
      OrnDivider(c: c),
      const SizedBox(height: 10),
    ],
  );
}

Widget _chip(Concept c, String text, {bool active = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: active ? c.accent.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: active ? c.accent.withValues(alpha: 0.4) : c.line),
    ),
    child: Text(text, style: cs(c, 10, color: active ? c.accent : c.muted, w: active ? FontWeight.w600 : FontWeight.w400)),
  );
}

Widget _field(Concept c, String hint) {
  return Container(
    height: 34,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.line)),
    child: Row(
      children: [
        Icon(Icons.search_rounded, size: 15, color: c.muted),
        const SizedBox(width: 6),
        Text(hint, style: cs(c, 10.5, color: c.muted)),
      ],
    ),
  );
}

Widget _bar(Concept c, {double w = double.infinity, double h = 8}) {
  return Container(height: h, width: w, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(4)));
}

class FeedScreen extends StatelessWidget {
  final Concept c;
  const FeedScreen({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'فيديوهات', trailing: Row(children: [
          Icon(Icons.search_rounded, size: 17, color: c.fg),
          const SizedBox(width: 10),
          Icon(Icons.sensors_rounded, size: 17, color: c.fg),
        ])),
        OrnBand(c: c),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                color: c.card,
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.dark ? const Color(0x22FFFFFF) : const Color(0x11000000)),
                        child: Icon(Icons.play_arrow_rounded, size: 24, color: c.fg.withValues(alpha: 0.7)),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 40,
                      child: Column(
                        children: [
                          Icon(Icons.favorite_border_rounded, size: 18, color: c.fg.withValues(alpha: 0.85)),
                          const SizedBox(height: 10),
                          Icon(Icons.mode_comment_outlined, size: 18, color: c.fg.withValues(alpha: 0.85)),
                          const SizedBox(height: 10),
                          Icon(Icons.bookmark_border_rounded, size: 18, color: c.fg.withValues(alpha: 0.85)),
                          const SizedBox(height: 10),
                          Icon(Icons.reply_rounded, size: 18, color: c.fg.withValues(alpha: 0.85)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('اسم الموهبة', style: cs(c, 11.5, w: FontWeight.w600)),
              const SizedBox(height: 3),
              Text('عنوان الفيديو يظهر هنا', style: cs(c, 10, color: c.muted)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(3), child: _bar(c, h: 3))),
                const SizedBox(width: 8),
                Directionality(textDirection: TextDirection.ltr, child: Text('0:35', style: cs(c, 8.5, color: c.muted))),
              ]),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nav(c, Icons.home_rounded, 'الرئيسية', true),
              _nav(c, Icons.explore_outlined, 'استكشاف', false),
              Container(
                width: 34,
                height: 28,
                decoration: BoxDecoration(color: c.ctaBg, borderRadius: BorderRadius.circular(9)),
                child: Center(child: OrnStar(color: c.ctaFg.withValues(alpha: 0.9), size: 12)),
              ),
              _nav(c, Icons.bookmark_border_rounded, 'محفوظات', false),
              _nav(c, Icons.person_outline_rounded, 'ملفي', false),
            ],
          ),
        ),
      ],
    );
  }
}


  Widget _nav(Concept c, IconData icon, String label, bool active) {
    return Column(
      children: [
        Icon(icon, size: 15, color: active ? c.accent : c.muted),
        const SizedBox(height: 2),
        Text(label, style: cs(c, 7.5, color: active ? c.accent : c.muted)),
      ],
    );
  }

class ExploreList extends StatelessWidget {
  final Concept c;
  const ExploreList({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'استكشاف'),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: _field(c, 'دوّر على موهبة أو فيديو')),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              Text('مواهب', style: cs(c, 9.5, color: c.muted, w: FontWeight.w600)),
              const SizedBox(height: 8),
              ...List.generate(3, (i) => _row(c, round: true)),
              const SizedBox(height: 10),
              Text('فيديوهات', style: cs(c, 9.5, color: c.muted, w: FontWeight.w600)),
              const SizedBox(height: 8),
              ...List.generate(4, (i) => _row(c, round: false)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(Concept c, {required bool round}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(round ? 15 : 8), border: Border.all(color: c.line)),
            child: Icon(round ? Icons.person_outline_rounded : Icons.play_arrow_rounded, size: 14, color: c.muted),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(c, h: 7),
                const SizedBox(height: 5),
                _bar(c, w: 70, h: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UploadScreenC extends StatelessWidget {
  final Concept c;
  const UploadScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'ارفع فيديو', trailing: Icon(Icons.close_rounded, size: 17, color: c.muted)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: [
              _opt(c, Icons.videocam_outlined, 'سجّل من الكاميرا', 'أقصى مدة 5 دقائق'),
              const SizedBox(height: 9),
              _opt(c, Icons.photo_library_outlined, 'اختار من المعرض', 'لحد 24 ميجا'),
              const SizedBox(height: 14),
              Text(
                'بنفحص الفيديو قبل النشر: كلام غير مناسب، موسيقى، أو مشاهد غير محتشمة.',
                style: cs(c, 9.5, color: c.muted, h: 1.7),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _opt(Concept c, IconData icon, String title, String sub) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.line)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: cs(c, 11.5, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(sub, style: cs(c, 9.5, color: c.muted)),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, size: 15, color: c.muted),
        ],
      ),
    );
  }
}

class ProfileScreenC extends StatelessWidget {
  final Concept c;
  const ProfileScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'ملفي', trailing: Icon(Icons.settings_outlined, size: 17, color: c.muted)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: OrnFrame(
            c: c,
            padding: const EdgeInsets.all(11),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.card, border: Border.all(color: c.line)),
                  child: Icon(Icons.person_outline_rounded, size: 21, color: c.muted),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اسم الموهبة', style: cs(c, 12.5, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('@handle · مصر', style: cs(c, 9.5, color: c.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Text('0 فيديو', style: cs(c, 9.5, color: c.muted)),
              const SizedBox(width: 10),
              Text('0 إعجاب', style: cs(c, 9.5, color: c.muted)),
              const SizedBox(width: 10),
              Text('0 متابع', style: cs(c, 9.5, color: c.muted)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            height: 34,
            decoration: BoxDecoration(color: c.ctaBg, borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text('ارفع فيديو', style: cs(c, 11, color: c.ctaFg, w: FontWeight.w600))),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: OrnFrame(
                c: c,
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrnStar(color: c.accent.withValues(alpha: 0.5), size: 14),
                    const SizedBox(height: 10),
                    Text('لسه مفيش فيديوهات', style: cs(c, 11, color: c.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchScreenC extends StatelessWidget {
  final Concept c;
  const SearchScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'بحث', trailing: Icon(Icons.close_rounded, size: 17, color: c.muted)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: _field(c, 'اكتب كلمة')),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [_chip(c, 'تلاوة', active: true), const SizedBox(width: 6), _chip(c, 'أذان'), const SizedBox(width: 6), _chip(c, 'ابتهال')]),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(5, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(width: 30, height: 30, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.line))),
                      const SizedBox(width: 9),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_bar(c, h: 7), const SizedBox(height: 5), _bar(c, w: 60, h: 6)])),
                    ],
                  ),
                )),
          ),
        ),
      ],
    );
  }
}

class LiveScreenC extends StatelessWidget {
  final Concept c;
  const LiveScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'بث مباشر', trailing: Icon(Icons.close_rounded, size: 17, color: c.muted)),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)),
                  child: Icon(Icons.sensors_rounded, size: 22, color: c.muted),
                ),
                const SizedBox(height: 14),
                Text('البث المباشر قريب', style: cs(c, 12.5, w: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('ابث تلاوتك مباشرة', style: cs(c, 10, color: c.muted)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsScreenC extends StatelessWidget {
  final Concept c;
  const SettingsScreenC({super.key, required this.c});


  Widget _themeOpt(Concept c, String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? c.ctaBg : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? c.ctaBg : c.line),
      ),
      child: Text(label, style: cs(c, 10, color: active ? c.ctaFg : c.muted, w: FontWeight.w600)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.person_outline_rounded, 'تعديل الملف'),
      (Icons.notifications_none_rounded, 'الإشعارات'),
      (Icons.lock_outline_rounded, 'الخصوصية'),
      (Icons.info_outline_rounded, 'عن ورتّل'),
      (Icons.logout_rounded, 'تسجيل الخروج'),
    ];
    return Column(
      children: [
        _h(c, 'الإعدادات', trailing: Icon(Icons.close_rounded, size: 17, color: c.muted)),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(11), border: Border.all(color: c.line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.brightness_6_outlined, size: 16, color: c.muted),
                    const SizedBox(width: 10),
                    Text('مظهر التطبيق', style: cs(c, 11.5, w: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    _themeOpt(c, 'النظام', true),
                    _themeOpt(c, 'فاتح', false),
                    _themeOpt(c, 'غامق', false),
                    _themeOpt(c, 'أخضر ديني', false),
                  ],
                ),
                const SizedBox(height: 7),
                Text('بيتبع ثيم الجهاز لحد ما تختار بنفسك.', style: cs(c, 8.5, color: c.muted)),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: items
                .map((it) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(11), border: Border.all(color: c.line)),
                      child: Row(
                        children: [
                          Icon(it.$1, size: 16, color: c.muted),
                          const SizedBox(width: 10),
                          Text(it.$2, style: cs(c, 11.5)),
                          const Spacer(),
                          Icon(Icons.chevron_left_rounded, size: 15, color: c.muted),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class NotificationsScreenC extends StatelessWidget {
  final Concept c;
  const NotificationsScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'الإشعارات', trailing: Text('تحديد الكل', style: cs(c, 9.5, color: c.accent))),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(6, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: i < 3 ? c.accent.withValues(alpha: 0.14) : c.card, border: Border.all(color: c.line)),
                        child: Icon(i % 2 == 0 ? Icons.favorite_border_rounded : Icons.person_add_alt_1_outlined, size: 13, color: i < 3 ? c.accent : c.muted),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bar(c, h: 7),
                            const SizedBox(height: 5),
                            _bar(c, w: 90, h: 6),
                          ],
                        ),
                      ),
                      if (i < 3) Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)),
                    ],
                  ),
                )),
          ),
        ),
      ],
    );
  }
}

class CompetitionsScreenC extends StatelessWidget {
  final Concept c;
  const CompetitionsScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'المسابقات', trailing: _chip(c, 'هذا الأسبوع', active: true)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مسابقة التلاوة', style: cs(c, 12, w: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('التصويت مفتوح · 3 أيام متبقية', style: cs(c, 9.5, color: c.muted)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(3), child: Container(height: 4, color: c.accent.withValues(alpha: 0.5)))),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Align(alignment: Alignment.centerRight, child: Text('المتصدرين', style: cs(c, 9.5, color: c.muted, w: FontWeight.w600)))),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(5, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    children: [
                      SizedBox(width: 16, child: Text('${i + 1}', style: cs(c, 10, color: i == 0 ? c.accent : c.muted, w: FontWeight.w700))),
                      Container(width: 26, height: 26, decoration: BoxDecoration(shape: BoxShape.circle, color: c.card, border: Border.all(color: c.line))),
                      const SizedBox(width: 9),
                      Expanded(child: _bar(c, h: 7)),
                      const SizedBox(width: 8),
                      Text('120', style: cs(c, 9, color: c.muted)),
                    ],
                  ),
                )),
          ),
        ),
      ],
    );
  }
}

class AdminScreenC extends StatelessWidget {
  final Concept c;
  const AdminScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'تقارير الإدارة', trailing: Icon(Icons.filter_list_rounded, size: 16, color: c.muted)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(4, (i) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(11), border: Border.all(color: c.line)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _chip(c, i % 2 == 0 ? 'بلاغ' : 'مراجعة'),
                          const Spacer(),
                          Text('اليوم', style: cs(c, 9, color: c.muted)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _bar(c, h: 7),
                      const SizedBox(height: 5),
                      _bar(c, w: 100, h: 6),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _chip(c, 'رفض'),
                          const SizedBox(width: 6),
                          _chip(c, 'قبول'),
                        ],
                      ),
                    ],
                  ),
                )),
          ),
        ),
      ],
    );
  }
}

class FirstRunScreenC extends StatelessWidget {
  final Concept c;
  const FirstRunScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text('ورتّل', style: cs(c, 24, w: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('فيديوهات تلاوة وابتهال وأذان من مواهب عربية.', style: cs(c, 11, color: c.muted, h: 1.7)),
          const SizedBox(height: 22),
          Container(
            height: 36,
            decoration: BoxDecoration(color: c.ctaBg, borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text('يلا نبدأ', style: cs(c, 11.5, color: c.ctaFg, w: FontWeight.w600))),
          ),
          const SizedBox(height: 10),
          Center(child: Text('مجاني · من غير موسيقى', style: cs(c, 9, color: c.muted))),
          const Spacer(),
        ],
      ),
    );
  }
}

class CommentsScreenC extends StatelessWidget {
  final Concept c;
  const CommentsScreenC({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _h(c, 'التعليقات', trailing: Icon(Icons.close_rounded, size: 17, color: c.muted)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(6, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: c.card, border: Border.all(color: c.line))),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_bar(c, w: 60, h: 6), const SizedBox(height: 5), _bar(c, h: 7)])),
                    ],
                  ),
                )),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.line)),
            child: Row(
              children: [
                Text('اكتب تعليق…', style: cs(c, 10, color: c.muted)),
                const Spacer(),
                Icon(Icons.send_rounded, size: 14, color: c.accent),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
