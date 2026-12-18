import 'package:flutter/material.dart';

import 'bits.dart';
import 'screens.dart';
import 'tokens.dart';

/// لوحة الاثنتي عشر شاشة — زي الموك أب بالظبط.
class ScreensBoard extends StatelessWidget {
  const ScreensBoard({super.key});

  @override
  Widget build(BuildContext context) {
    const g = tokGreen;
    final screens = <(String, Widget)>[
      ('1. فيديوهات', FeedScreen(tok: g, bottomIndex: 0)),
      ('2. استكشاف', ExploreScreen(tok: g)),
      ('3. رفع فيديو', UploadScreenUI(tok: g)),
      ('4. ملفي', MyProfileScreen(tok: g)),
      ('5. صفحة الموهبة', TalentPage(tok: tokLight, bottomIndex: 1)),
      ('6. بحث', SearchScreenUI(tok: g)),
      ('7. بث مباشر', LiveScreenUI(tok: g)),
      ('8. الإعدادات', SettingsScreenUI(tok: g)),
      ('9. الإشعارات', NotificationsScreenUI(tok: g)),
      ('10. المسابقات والمتصدرين', CompetitionsScreenUI(tok: g)),
      ('11. تقارير الإدارة', AdminReportsScreenUI(tok: g)),
      ('12. أول تشغيل', FirstRunScreen(tok: g)),
    ];

    return Container(
      color: const Color(0xFF0B1A15),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text('ورتل — الشاشات', style: wt(13, color: const Color(0xFFEDEDEA), w: FontWeight.w700)),
              const Spacer(),
              WStar(size: 11, color: g.gold),
            ],
          ),
          const SizedBox(height: 10),
          for (var row = 0; row < 2; row++) ...[
            Row(
              children: [
                for (var col = 0; col < 6; col++) ...[
                  PhoneFrame(
                    label: screens[row * 6 + col].$1,
                    tok: row * 6 + col == 4 ? tokLight : g,
                    width: 205,
                    child: screens[row * 6 + col].$2,
                  ),
                  const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// شاشة الفيديوهات بحجم موبايل كامل.
class FeedFull extends StatelessWidget {
  const FeedFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: FeedScreen(tok: tokGreen, bottomIndex: 0),
    );
  }
}

/// صفحة الموهبة بحجم موبايل كامل.
class TalentFull extends StatelessWidget {
  const TalentFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: TalentPage(tok: tokLight, bottomIndex: 1),
    );
  }
}

/// قائمة التعليقات — صفحة كاملة.
class CommentsFull extends StatelessWidget {
  const CommentsFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FeedScreen(tok: tokGreen, bottomIndex: 0),
          CommentsScreenUI(tok: tokGreen),
        ],
      ),
    );
  }
}

/// صفحة شخص من التعليقات.
class PersonFull extends StatelessWidget {
  const PersonFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: PersonPage(tok: tokLight, bottomIndex: 1),
    );
  }
}

/// المتابعين.
class FollowersFull extends StatelessWidget {
  const FollowersFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: PeopleListScreen(
        tok: tokGreen,
        title: 'المتابعين',
        count: '1.2K',
        searchable: true,
        people: [
          PersonRow('محمد عبد الباسط', '@mohamed', ''),
          PersonRow('مريم', '@maryam', ''),
          PersonRow('يوسف علي', '@youssef', ''),
          PersonRow('سارة', '@sara', ''),
        ],
      ),
    );
  }
}

/// الإعجابات (إجمالي كل الفيديوهات).
class LikersFull extends StatelessWidget {
  const LikersFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: PeopleListScreen(
        tok: tokGreen,
        title: 'الإعجابات',
        count: '4.8M',
        people: [
          PersonRow('أحمد محمد', '@ahmed', ''),
          PersonRow('نور', '@nour', ''),
          PersonRow('عبد الله', '@abdullah', ''),
        ],
      ),
    );
  }
}

/// صفحة خاصة.
class PrivateFull extends StatelessWidget {
  const PrivateFull({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 390,
      height: 844,
      child: PrivateGate(tok: tokLight),
    );
  }
}
