import 'package:flutter/material.dart';

import 'bits.dart';
import 'tokens.dart';
import 'icons.dart';

// ————— بيانات العرض —————
class Talent {
  final String name;
  final String handle;
  final String bio;
  final String country;
  final List<String> chips;
  final String? prize;
  final String followers;
  final String likes;
  final String videos;
  const Talent({
    this.name = 'عبد الرحمن الشافعي',
    this.handle = '@عبد_الرحمن_الشافعي',
    this.bio = 'قارئ ومبتهل • إجازة برواية حفص عن عاصم • باحث في المقامات الصوتية الدينية • نسأل الله القبول والإخلاص',
    this.country = 'مصر',
    this.chips = const ['تلاوة قرآن', 'ابتهال ومديح'],
    this.prize = 'الفائز بلقب أصوات النور 2025',
    this.followers = '540K',
    this.likes = '4.8M',
    this.videos = '124',
  });
}

class VideoItem {
  final String title;
  final String views;
  final String duration;
  final String badge;
  const VideoItem(this.title, this.views, this.duration, this.badge);
}

const demoVideos = <VideoItem>[
  VideoItem('تلاوة - سورة الرحمن', '1.2M', '0:58', 'تلاوة - سورة الرحمن'),
  VideoItem('ابتهال - يا مالك الملك', '850K', '0:58', 'ابتهال - يا مالك الملك'),
  VideoItem('أذان - الفجر', '640K', '0:58', 'أذان - الفجر'),
  VideoItem('تلاوة خاشعة', '420K', '0:58', 'تلاوة خاشعة'),
  VideoItem('ابتهال الفجر', '310K', '0:58', 'ابتهال الفجر'),
  VideoItem('مسابقة ورتل', '510K', '0:58', 'مسابقة ورتل'),
];

// ————— ١) الفيديوهات —————
class FeedScreen extends StatelessWidget {
  final Tok tok;
  final String talentName;
  final String handle;
  final String quote;
  final String chip;
  final String desc;
  final String tags;
  final String likes;
  final String comments;
  final String saves;
  final String shares;
  final String votes;
  final String progress;
  final String time;
  final VoidCallback? onBottom;
  final int bottomIndex;
  const FeedScreen({
    super.key,
    required this.tok,
    this.talentName = 'قارئ القرآن',
    this.handle = '@عبد_الرحمن_الشافعي',
    this.quote = '﴿ فَإِذَا أَلْزَمْتَهُمْ تُكْذِبَانِ ﴾',
    this.chip = 'تلاوة قرآن كريم · مقام البيات',
    this.desc = 'الحمد لله الذي بنعمته تتم الصالحات .. تلاوة من صلاة التهجد',
    this.tags = '#تلاوة #قرآن #مواهب_ورتل #أصوات_دينية',
    this.likes = '142K',
    this.comments = '3.8K',
    this.saves = '21.4K',
    this.shares = '12.6K',
    this.votes = '8.5K',
    this.progress = '0:34 / 1:00',
    this.time = '0:34',
    this.onBottom,
    this.bottomIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PhotoStandIn(tok: tok, seed: 0.35, icon: WGlyph.mic),
        // تدرّج لقراءة النص
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.72),
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.92),
              ],
              stops: const [0, 0.28, 0.62, 1],
            ),
          ),
        ),
        Column(
          children: [
            _header(context),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _actions(),
                  const SizedBox(width: 4),
                  Expanded(child: _caption()),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            _progress(),
            WBottomBar(tok: tok, index: bottomIndex, onTap: (i) => onBottom?.call()),
          ],
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: [
          Wordmark(tok: tok, size: 19),
          const SizedBox(width: 14),
          Column(
            children: [
              Text('لك', style: wt(12.5, color: tok.text, w: FontWeight.w700)),
              const SizedBox(height: 3),
              Container(width: 18, height: 2, color: tok.gold),
            ],
          ),
          const SizedBox(width: 14),
          Text('متابعة', style: wt(12.5, color: tok.muted, w: FontWeight.w500)),
          const Spacer(),
          Column(
            children: [
              WIcon(WGlyph.live, size: 19, color: tok.text),
              const SizedBox(height: 2),
              Text('مباشر', style: wt(7.5, color: tok.muted)),
            ],
          ),
          const SizedBox(width: 14),
          Column(
            children: [
              WIcon(WGlyph.search, size: 19, color: tok.text),
              const SizedBox(height: 2),
              Text('عدسة البحث', style: wt(7.5, color: tok.muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _caption() {
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Text(quote, textAlign: TextAlign.center, style: wd(11.5, color: Colors.white)),
          ),
          const SizedBox(height: 8),
          WChip(label: chip, tok: tok, tone: ChipTone.green, icon: WGlyph.book, size: 9.5),
          const SizedBox(height: 7),
          Row(
            children: [
              Text(handle, style: wt(12, color: Colors.white, w: FontWeight.w700)),
              const SizedBox(width: 4),
              const Verified(size: 12, color: Color(0xFF8FD9B6)),
              const SizedBox(width: 4),
              Text(talentName, style: wt(9.5, color: Colors.white.withValues(alpha: 0.65))),
            ],
          ),
          const SizedBox(height: 5),
          Text(desc, style: wt(10.5, color: Colors.white.withValues(alpha: 0.9), h: 1.6)),
          const SizedBox(height: 4),
          Text(tags, style: wt(10, color: const Color(0xFF8FD9B6))),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: tok.gold.withValues(alpha: 0.65)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WIcon(WGlyph.music, size: 13, color: tok.gold),
                const SizedBox(width: 5),
                Text('شارك بصوتك (تحدي التلاوة)', style: wt(10.5, color: tok.gold, w: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tok.surface2,
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.4),
              ),
              child: WIcon(WGlyph.person, size: 19, color: Colors.white70),
            ),
            Positioned(
              bottom: -4,
              left: 6,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: tok.green, shape: BoxShape.circle),
                child: WIcon(WGlyph.plus, size: 11, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ActionItem(icon: WGlyph.heart, label: 'إعجاب', count: likes, tok: tok),
        const SizedBox(height: 10),
        ActionItem(icon: WGlyph.comment, label: 'تعليق', count: comments, tok: tok),
        const SizedBox(height: 10),
        ActionItem(icon: WGlyph.bookmark, label: 'حفظ', count: saves, tok: tok),
        const SizedBox(height: 10),
        ActionItem(icon: WGlyph.share, label: 'مشاركة', count: shares, tok: tok),
        const SizedBox(height: 10),
        ActionItem(icon: WGlyph.star, label: 'تصويت', count: votes, tok: tok, color: tok.gold),
        const SizedBox(height: 12),
        SoundDisc(tok: tok, size: 30),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
      child: Row(
        children: [
          WIcon(WGlyph.pause, size: 13, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Container(height: 2, color: Colors.white.withValues(alpha: 0.25)),
                FractionallySizedBox(
                  widthFactor: 0.56,
                  child: Container(height: 2, color: tok.gold),
                ),
                Align(
                  alignment: const Alignment(-0.12, 0),
                  child: Container(width: 7, height: 7, decoration: BoxDecoration(color: tok.gold, shape: BoxShape.circle)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(progress, style: wt(8.5, color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}

// ————— ٢) استكشاف —————
class ExploreScreen extends StatelessWidget {
  final Tok tok;
  final VoidCallback? onBottom;
  final int bottomIndex;
  const ExploreScreen({super.key, required this.tok, this.onBottom, this.bottomIndex = 1});

  static const lists = <(String, WGlyph)>[
    ('تلاوة قرآن', WGlyph.book),
    ('إنشاد ديني', WGlyph.music),
    ('ابتهالات', WGlyph.star),
    ('أذان', WGlyph.bell),
    ('مقامات', WGlyph.music),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _top(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            children: [
              Container(
                height: 34,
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
                    Text('ابحث عن موهبة أو فيديو...', style: wt(10, color: tok.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 78,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: tok.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const WStar(size: 14, color: Colors.white),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('مواهب', style: wt(11.5, color: Colors.white, w: FontWeight.w700)),
                              Text('دينية', style: wt(9, color: Colors.white.withValues(alpha: 0.85))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 78,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: tok.surface2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          WIcon(WGlyph.play, size: 16, color: tok.text, filled: true),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('فيديوهات', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                              Text('دينية', style: wt(9, color: tok.muted)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('قوائم مقترحة', style: wt(12, color: tok.text, w: FontWeight.w700)),
              const SizedBox(height: 8),
              ...lists.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(
                        color: tok.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Row(
                        children: [
                          WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                          const Spacer(),
                          Text(e.$1, style: wt(11, color: tok.text, w: FontWeight.w500)),
                          const SizedBox(width: 8),
                          IconSquare(icon: e.$2, tok: tok, size: 28),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
        WBottomBar(tok: tok, index: bottomIndex, onTap: (i) => onBottom?.call()),
      ],
    );
  }

  Widget _top() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Row(
        children: [
          Wordmark(tok: tok, size: 18),
          const Spacer(),
          WIcon(WGlyph.bell, size: 18, color: tok.text),
        ],
      ),
    );
  }
}

// ————— ٣) رفع فيديو —————
class UploadScreenUI extends StatelessWidget {
  final Tok tok;
  final TextEditingController? title;
  final TextEditingController? desc;
  final TextEditingController? tags;
  final VoidCallback? onPick;
  final VoidCallback? onCover;
  final VoidCallback? onPublish;
  final String? fileName;
  const UploadScreenUI({
    super.key,
    required this.tok,
    this.title,
    this.desc,
    this.tags,
    this.onPick,
    this.onCover,
    this.onPublish,
    this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Row(
            children: [
              WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
              const Spacer(),
              Text('رفع فيديو', style: wt(13, color: tok.text, w: FontWeight.w700)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              GestureDetector(
                onTap: onPick,
                child: Container(
                  height: 92,
                  decoration: BoxDecoration(
                    color: tok.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: tok.gold.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WIcon(WGlyph.videoFile, size: 24, color: tok.gold),
                      const SizedBox(height: 6),
                      Text(fileName ?? 'اختار فيديو من الجهاز', style: wt(10.5, color: tok.text, w: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: onCover,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                  decoration: BoxDecoration(
                    color: tok.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: tok.hair),
                  ),
                  child: Row(
                    children: [
                      WIcon(WGlyph.image, size: 16, color: tok.muted),
                      const SizedBox(width: 6),
                      Text('اختار صورة الغلاف', style: wt(10.5, color: tok.text)),
                      const Spacer(),
                      WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _field('ادخل عنوان الفيديو...', title),
              const SizedBox(height: 8),
              _field('ادخل وصفاً مختصراً...', desc, lines: 3),
              const SizedBox(height: 8),
              _field('الهاشتاجات', tags),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  WChip(label: '#قرآن', tok: tok, tone: ChipTone.neutral, size: 9),
                  WChip(label: '#إنشاد', tok: tok, tone: ChipTone.neutral, size: 9),
                  WChip(label: '#ورتل', tok: tok, tone: ChipTone.neutral, size: 9),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tok.gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: tok.gold.withValues(alpha: 0.35)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WIcon(WGlyph.info, size: 14, color: tok.gold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'يجب أن يكون المحتوى مناسباً وموثقاً مع تطبيق قواعد النشر في ورتل.',
                        style: wt(9.5, color: tok.text.withValues(alpha: 0.9), h: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              WPrimaryButton(label: 'نشر', tok: tok, icon: WGlyph.send, onTap: onPublish, height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(String hint, TextEditingController? c, {int lines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: tok.hair),
      ),
      child: TextField(
        controller: c,
        maxLines: lines,
        style: wt(10.5, color: tok.text),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: wt(10.5, color: tok.muted),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

// ————— ٤) ملفي —————
class MyProfileScreen extends StatelessWidget {
  final Tok tok;
  final String name;
  final String handle;
  final String videos;
  final String likes;
  final String followers;
  final bool hasVideos;
  final VoidCallback? onUpload;
  final VoidCallback? onBottom;
  final int bottomIndex;
  const MyProfileScreen({
    super.key,
    required this.tok,
    this.name = 'Ahmed_Wartel',
    this.handle = '@Ahmed_Wartel',
    this.videos = '12',
    this.likes = '48.7K',
    this.followers = '12',
    this.hasVideos = false,
    this.onUpload,
    this.onBottom,
    this.bottomIndex = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: [
              WIcon(WGlyph.gear, size: 18, color: tok.text),
              const Spacer(),
              Wordmark(tok: tok, size: 18),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tok.green,
                        border: Border.all(color: tok.gold.withValues(alpha: 0.6), width: 1.4),
                      ),
                      child: WIcon(WGlyph.person, size: 34, color: Colors.white70),
                    ),
                    const Positioned(
                      bottom: 0,
                      left: 0,
                      child: Verified(size: 15, color: Color(0xFF8FD9B6)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(name, textAlign: TextAlign.center, style: wt(13, color: tok.text, w: FontWeight.w700)),
              Text(handle, textAlign: TextAlign.center, style: wt(10, color: tok.muted)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: tok.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: tok.hair),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      _stat(followers, 'متابعين'),
                      _sep(),
                      _stat(likes, 'إعجابات'),
                      _sep(),
                      _stat(videos, 'فيديوهات'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: WPrimaryButton(
                  label: 'ارفع فيديو',
                  tok: tok,
                  icon: WGlyph.camera,
                  onTap: onUpload,
                  outline: true,
                  height: 36,
                  size: 11,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Column(
                    children: [
                      Text('الفيديوهات', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Container(width: 42, height: 2, color: tok.green),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Text('المعلومات', style: wt(11.5, color: tok.muted)),
                ],
              ),
              const SizedBox(height: 12),
              if (!hasVideos)
                EmptyState(
                  tok: tok,
                  icon: WGlyph.camera,
                  title: 'لم تقم برفع أي فيديو بعد',
                  action: WPrimaryButton(label: 'انشر أول فيديو', tok: tok, height: 34, size: 10.5, onTap: onUpload),
                )
              else
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 0.72,
                  children: demoVideos
                      .map((v) => ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                PhotoStandIn(tok: tok, seed: 0.4),
                                Positioned(
                                  bottom: 3,
                                  right: 4,
                                  child: Text(v.views, style: wt(8, color: Colors.white, w: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
            ],
          ),
        ),
        WBottomBar(tok: tok, index: bottomIndex, onTap: (i) => onBottom?.call()),
      ],
    );
  }

  Widget _stat(String v, String l) => Expanded(
        child: Column(
          children: [
            Text(v, style: wt(12, color: tok.text, w: FontWeight.w700)),
            Text(l, style: wt(9, color: tok.muted)),
          ],
        ),
      );

  Widget _sep() => Container(width: 1, height: 22, color: tok.hair);
}

// ————— ٥) صفحة الموهبة (فاتح) —————
class TalentPage extends StatelessWidget {
  final Tok tok;
  final Talent talent;
  final VoidCallback? onBottom;
  final int bottomIndex;
  const TalentPage({
    super.key,
    required this.tok,
    this.talent = const Talent(),
    this.onBottom,
    this.bottomIndex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: tok.cover),
                    CoverPattern(tok: tok),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, tok.bg.withValues(alpha: 0.0)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 10,
                      left: 10,
                      child: Row(
                        children: [
                          WIcon(WGlyph.chevronLeft, size: 17, color: tok.text, mirror: true),
                          const Spacer(),
                          Text('صفحة الموهبة', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                          const Spacer(),
                          WIcon(WGlyph.share, size: 16, color: tok.text),
                          const SizedBox(width: 10),
                          WIcon(WGlyph.grid, size: 17, color: tok.text),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Column(
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tok.surface2,
                        border: Border.all(color: tok.bg, width: 3),
                      ),
                      child: WIcon(WGlyph.person, size: 36, color: Colors.black26),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('القارئ ${talent.name}', style: wt(13, color: tok.text, w: FontWeight.w700)),
                        const SizedBox(width: 4),
                        const Verified(size: 13, color: Color(0xFF17694E)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        WChip(label: talent.chips[0], tok: tok, tone: ChipTone.green, icon: WGlyph.book, size: 9.5),
                        const SizedBox(width: 6),
                        WChip(label: talent.chips[1], tok: tok, tone: ChipTone.gold, icon: WGlyph.star, size: 9.5),
                      ],
                    ),
                    if (talent.prize != null) ...[
                      const SizedBox(height: 6),
                      WChip(label: talent.prize!, tok: tok, tone: ChipTone.gold, icon: WGlyph.trophy, size: 9),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(talent.country, style: wt(10, color: tok.muted)),
                        const SizedBox(width: 4),
                        WIcon(WGlyph.flag, size: 11, color: Color(0xFFC8102E)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          _stat(talent.videos, 'مقطع'),
                          _sep(),
                          _stat(talent.likes, 'إعجاب'),
                          _sep(),
                          _stat(talent.followers, 'متابع'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        talent.bio,
                        textAlign: TextAlign.center,
                        style: wt(10, color: tok.muted, h: 1.7),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: WPrimaryButton(
                              label: 'متابعة',
                              tok: tok,
                              color: tok.green,
                              height: 36,
                              size: 11,
                              onTap: () {},
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: WPrimaryButton(
                              label: 'دعم وتصويت',
                              tok: tok,
                              icon: WGlyph.star,
                              outline: true,
                              height: 36,
                              size: 10.5,
                              onTap: () {},
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: tok.hair),
                            ),
                            child: WIcon(WGlyph.send, size: 15, color: tok.text),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: tok.hair),
                            ),
                            child: WIcon(WGlyph.mic, size: 15, color: tok.text),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _tab('تلاوات (28)', true),
                            _tab('ابتهالات (14)', false),
                            _tab('أذان (5)', false),
                            _tab('المسابقات', false),
                            _tab('المحفوظات', false),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 5,
                        mainAxisSpacing: 5,
                        childAspectRatio: 0.66,
                        children: demoVideos
                            .map((v) => ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      PhotoStandIn(tok: tok, seed: 0.55),
                                      Positioned(
                                        top: 3,
                                        right: 3,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.5),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(v.badge, style: wt(6.5, color: Colors.white)),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 3,
                                        right: 4,
                                        child: Row(
                                          children: [
                                            WIcon(WGlyph.play, size: 9, color: Colors.white, filled: true),
                                            Text(v.views, style: wt(7.5, color: Colors.white, w: FontWeight.w700)),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 3,
                                        left: 4,
                                        child: Text(v.duration, style: wt(7, color: Colors.white70)),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
        WBottomBar(tok: tok, index: bottomIndex, onTap: (i) => onBottom?.call()),
      ],
    );
  }

  Widget _tab(String label, bool active) {
    return Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Column(
        children: [
          Text(
            label,
            style: wt(10.5, color: active ? tok.green : tok.muted, w: active ? FontWeight.w700 : FontWeight.w400),
          ),
          const SizedBox(height: 4),
          Container(width: active ? 40 : 0, height: 2, color: tok.green),
        ],
      ),
    );
  }

  Widget _stat(String v, String l) => Expanded(
        child: Column(
          children: [
            Text(v, style: wt(12, color: tok.text, w: FontWeight.w700)),
            Text(l, style: wt(9, color: tok.muted)),
          ],
        ),
      );

  Widget _sep() => Container(width: 1, height: 20, color: tok.hair);
}

// ————— ٦) بحث —————
class SearchScreenUI extends StatelessWidget {
  final Tok tok;
  final int filterIndex;
  const SearchScreenUI({super.key, required this.tok, this.filterIndex = 0});

  static const results = <(String, String, WGlyph)>[
    ('محمد عبد الباسط', 'قارئ قرآن', WGlyph.book),
    ('فرقة الإنشاد الديني', 'إنشاد ديني', WGlyph.music),
    ('الشيخ أحمد العجمي', 'تلاوة قرآن', WGlyph.music),
    ('موذن الأذان', 'أذان', WGlyph.bell),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Container(
            height: 34,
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
                Text('ابحث عن موهبة أو فيديو...', style: wt(10, color: tok.muted)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: i == filterIndex ? tok.green : tok.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: i == filterIndex ? tok.green : tok.hair),
                  ),
                  child: Text(
                    ['الكل', 'فيديوهات', 'مواهب'][i],
                    style: wt(9.5, color: i == filterIndex ? Colors.white : tok.muted, w: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              Text('النتائج', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
              const SizedBox(height: 8),
              ...results.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                      decoration: BoxDecoration(
                        color: tok.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Row(
                        children: [
                          WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(r.$1, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                              Text(r.$2, style: wt(9, color: tok.muted)),
                            ],
                          ),
                          const SizedBox(width: 8),
                          IconSquare(icon: r.$3, tok: tok, size: 30),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

// ————— ٧) بث مباشر —————
class LiveScreenUI extends StatelessWidget {
  final Tok tok;
  const LiveScreenUI({super.key, required this.tok});

  @override
  Widget build(BuildContext context) {
    final bg = Color.lerp(tok.bg, tok.greenSoft, 0.35)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bg, tok.bg, tok.bg],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: tok.danger.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: tok.danger.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Container(width: 5, height: 5, decoration: BoxDecoration(color: tok.danger, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text('مباشر', style: wt(8, color: tok.danger, w: FontWeight.w700)),
                    ],
                  ),
                ),
                const Spacer(),
                Text('الشيخ أحمد', style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                const SizedBox(width: 6),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tok.surface2,
                    border: Border.all(color: tok.gold.withValues(alpha: 0.5)),
                  ),
                  child: WIcon(WGlyph.person, size: 15, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 3; i >= 1; i--)
                Container(
                  width: 62.0 + i * 26,
                  height: 62.0 + i * 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tok.gold.withValues(alpha: 0.06 + 0.03 * i)),
                  ),
                ),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [tok.green, tok.greenSoft]),
                  border: Border.all(color: tok.gold.withValues(alpha: 0.55)),
                  boxShadow: [BoxShadow(color: tok.green.withValues(alpha: 0.35), blurRadius: 24)],
                ),
                child: WIcon(WGlyph.mic, size: 26, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('الغرفة الصوتية', style: wt(13, color: tok.text, w: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('جلسة روحانية', style: wt(9.5, color: tok.muted)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WChip(label: '128 مستمع', tok: tok, tone: ChipTone.gold, icon: WGlyph.person, size: 9),
              const SizedBox(width: 6),
              WChip(label: '12:30', tok: tok, tone: ChipTone.neutral, icon: WGlyph.clock, size: 9),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 0, 8, 8),
                    children: const [
                      _LiveMsg('ما شاء الله', '4'),
                      _LiveMsg('مني: تبارك الله', '2'),
                      _LiveMsg('محمد: صوت جميل جداً', '3'),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tok.surface2,
                              border: Border.all(color: tok.gold.withValues(alpha: 0.35)),
                            ),
                            child: WIcon(WGlyph.person, size: 16, color: Colors.white70),
                          ),
                        ),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: tok.green),
                        child: WIcon(WGlyph.plus, size: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: tok.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: tok.hair),
              ),
              child: Row(
                children: [
                  WIcon(WGlyph.emoji, size: 17, color: tok.muted),
                  const SizedBox(width: 10),
                  Text('اكتب تعليقاً...', style: wt(10, color: tok.muted)),
                  const Spacer(),
                  WIcon(WGlyph.gift, size: 17, color: tok.gold),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveMsg extends StatelessWidget {
  final String text;
  final String likes;
  const _LiveMsg(this.text, this.likes);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            WIcon(WGlyph.heart, size: 12, color: const Color(0xFFE4695C), filled: true),
            const SizedBox(width: 4),
            Text(likes, style: wt(8.5, color: const Color(0xFFE4695C))),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: wt(10, color: const Color(0xFFEDEDEA))),
            ),
          ],
        ),
      ),
    );
  }
}

// ————— ٨) الإعدادات —————
class SettingsScreenUI extends StatelessWidget {
  final Tok tok;
  final WTheme selected;
  final void Function(WTheme)? onTheme;
  const SettingsScreenUI({super.key, required this.tok, this.selected = WTheme.green, this.onTheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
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
                        onTap: () => onTheme?.call(t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: t == selected ? tok.green : tok.surface,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: t == selected ? tok.green : tok.hair),
                          ),
                          child: Column(
                            children: [
                              WIcon(t.icon, size: 17, color: t == selected ? Colors.white : tok.muted),
                              const SizedBox(height: 6),
                              Text(
                                t.label,
                                textAlign: TextAlign.center,
                                style: wt(8.5, color: t == selected ? Colors.white : tok.muted, w: FontWeight.w500),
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
              _row(WGlyph.person, 'تعديل الملف الشخصي'),
              _row(WGlyph.bell, 'الإشعارات'),
              _row(WGlyph.lock, 'الخصوصية'),
              _row(WGlyph.info, 'عن ورتل'),
              _row(WGlyph.help, 'المساعدة'),
              _row(WGlyph.logout, 'تسجيل الخروج', danger: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(WGlyph icon, String label, {bool danger = false}) {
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

// ————— ٩) الإشعارات —————
class NotificationsScreenUI extends StatelessWidget {
  final Tok tok;
  const NotificationsScreenUI({super.key, required this.tok});

  static const items = <(WGlyph, String, String, String, bool)>[
    (WGlyph.heart, 'أعجب بفيديو', 'دقيقة 2', '2 دقيقة', true),
    (WGlyph.comment, 'علق على فيديوك', '5 دقائق', '5 دقائق', true),
    (WGlyph.person, 'تابع جديد', '10 دقائق', '10 دقائق', true),
    (WGlyph.heart, 'أعجب بفيديو', 'يوم واحد', 'أمس', false),
    (WGlyph.comment, 'علق على فيديوك', 'منذ يوم واحد', 'منذ يوم', false),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
              const Spacer(),
              Text('الإشعارات', style: wt(13, color: tok.text, w: FontWeight.w700)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: i == 0 ? tok.green : tok.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: i == 0 ? tok.green : tok.hair),
                  ),
                  child: Text(
                    ['الكل', 'غير مقروءة', 'مقروءة'][i],
                    style: wt(9.5, color: i == 0 ? Colors.white : tok.muted, w: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: items
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                        decoration: BoxDecoration(
                          color: tok.surface,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: tok.hair),
                        ),
                        child: Row(
                          children: [
                            WIcon(e.$1, size: 14, color: e.$1 == WGlyph.heart ? tok.danger : tok.gold),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(e.$2, style: wt(10.5, color: tok.text, w: FontWeight.w500)),
                                Text(e.$3, style: wt(8.5, color: tok.muted)),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: e.$5 ? tok.gold : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ————— ١٠) المسابقات والمتصدرين —————
class CompetitionsScreenUI extends StatelessWidget {
  final Tok tok;
  const CompetitionsScreenUI({super.key, required this.tok});

  static const leaders = <(String, String, String)>[
    ('أحمد محمد', '2.4M', '1'),
    ('يوسف علي', '1.9M', '2'),
    ('محمد حسن', '1.3M', '3'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
              const Spacer(),
              Text('المسابقات والمتصدرين', style: wt(13, color: tok.text, w: FontWeight.w700)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tok.surface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: tok.gold.withValues(alpha: 0.35)),
                ),
                child: Column(
                  children: [
                    WIcon(WGlyph.trophy, size: 34, color: tok.gold),
                    const SizedBox(height: 6),
                    Text('مسابقة الشهر', style: wt(9.5, color: tok.muted)),
                    Text('أجمل تلاوة', style: wt(13, color: tok.text, w: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('التقدم', style: wt(9.5, color: tok.muted)),
                        const Spacer(),
                        Text('66%', style: wt(10, color: tok.gold, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: 0.66,
                        minHeight: 5,
                        backgroundColor: tok.hair,
                        valueColor: AlwaysStoppedAnimation(tok.green),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('قائمة المتصدرين', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
              const SizedBox(height: 8),
              ...leaders.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: tok.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: tok.hair),
                      ),
                      child: Row(
                        children: [
                          Text(l.$2, style: wt(10, color: tok.gold, w: FontWeight.w700)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(l.$1, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                                Text('تلاوة', style: wt(8.5, color: tok.muted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
                            child: WIcon(WGlyph.person, size: 16, color: Colors.white70),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: l.$3 == '1' ? tok.gold : tok.surface2,
                            ),
                            child: Text(
                              l.$3,
                              style: wt(9, color: l.$3 == '1' ? Colors.black : tok.muted, w: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

// ————— ١١) تقارير الإدارة —————
class AdminReportsScreenUI extends StatelessWidget {
  final Tok tok;
  const AdminReportsScreenUI({super.key, required this.tok});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
              const Spacer(),
              Text('تقارير الإدارة', style: wt(13, color: tok.text, w: FontWeight.w700)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: i == 0 ? tok.green : tok.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: i == 0 ? tok.green : tok.hair),
                  ),
                  child: Text(
                    ['معلقة', 'مقبولة', 'مرفوضة'][i],
                    style: wt(9.5, color: i == 0 ? Colors.white : tok.muted, w: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              _card('بلاغ عن محتوى غير مناسب', 'منذ 3 ساعات', 'مرفوض', true),
              _card('بلاغ عن محتوى غير مناسب', 'منذ 5 ساعات', 'مقبول', false),
              _card('بلاغ عن محتوى غير مناسب', 'منذ 5 ساعات', 'مرفوض', true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(String text, String time, String outcome, bool rejected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tok.hair),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WChip(
                label: outcome,
                tok: tok,
                tone: rejected ? ChipTone.danger : ChipTone.green,
                icon: rejected ? WGlyph.close : WGlyph.check,
                size: 9,
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(text, style: wt(10.5, color: tok.text, w: FontWeight.w500)),
                  Text(time, style: wt(8.5, color: tok.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              WIcon(WGlyph.check, size: 12, color: tok.muted),
              const SizedBox(width: 5),
              Text('تم الفحص تلقائياً — مفيش حاجة مطلوبة منك', style: wt(9, color: tok.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

// ————— ١٢) أول تشغيل —————
class FirstRunScreen extends StatelessWidget {
  final Tok tok;
  final VoidCallback? onStart;
  const FirstRunScreen({super.key, required this.tok, this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          const Spacer(flex: 3),
          SizedBox(
            height: 150,
            width: 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: CustomPaint(painter: ArchPainter(tok.gold))),
                WIcon(WGlyph.book, size: 34, color: tok.gold),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wordmark(tok: tok, size: 26),
          const SizedBox(height: 10),
          Text(
            'منصة فيديوهات المواهب الدينية',
            textAlign: TextAlign.center,
            style: wt(11, color: tok.muted, h: 1.7),
          ),
          Text(
            'اكتشف أجمل التلاوات والابتهالات',
            textAlign: TextAlign.center,
            style: wt(11, color: tok.muted, h: 1.7),
          ),
          Text(
            'واستمع بمواهب مميزة في عالم الدين',
            textAlign: TextAlign.center,
            style: wt(11, color: tok.muted, h: 1.7),
          ),
          const Spacer(flex: 4),
          WPrimaryButton(
            label: 'ابدأ',
            tok: tok,
            color: tok.gold,
            fg: const Color(0xFF141008),
            height: 42,
            size: 12.5,
            onTap: onStart,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _line(),
              const SizedBox(width: 6),
              WStar(size: 8, color: tok.gold, opacity: 0.8),
              const SizedBox(width: 6),
              _line(),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _line() => Container(width: 28, height: 1, color: tok.gold.withValues(alpha: 0.4));
}

// ————— قائمة التعليقات — صفحة كاملة —————
class CommentItemData {
  final String name;
  final String time;
  final String text;
  final String likes;
  const CommentItemData(this.name, this.time, this.text, this.likes);
}

const demoComments = <CommentItemData>[
  CommentItemData('مريم', 'منذ ساعة', 'ما شاء الله، صوت جميل جداً', '24'),
  CommentItemData('يوسف', 'منذ 3 ساعات', 'ربنا يبارك فيك', '18'),
  CommentItemData('سارة', 'منذ 5 ساعات', 'تلاوة خاشعة ❤', '12'),
  CommentItemData('عبد الله', 'منذ 7 ساعات', 'اللهم بارك، أبدعت', '9'),
  CommentItemData('نور', 'منذ 9 ساعات', 'في انتظار المزيد', '6'),
];

class CommentsScreenUI extends StatelessWidget {
  final Tok tok;
  final List<CommentItemData> comments;
  final int count;
  final void Function(int)? onPerson;
  final VoidCallback? onBack;
  const CommentsScreenUI({
    super.key,
    required this.tok,
    this.comments = demoComments,
    this.count = 128,
    this.onPerson,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  behavior: HitTestBehavior.opaque,
                  child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                ),
                const Spacer(),
                Text('التعليقات', style: wt(13, color: tok.text, w: FontWeight.w700)),
                const SizedBox(width: 5),
                Text('($count)', style: wt(10, color: tok.muted)),
              ],
            ),
          ),
          Expanded(
            child: comments.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: EmptyState(
                      tok: tok,
                      icon: WGlyph.comment,
                      title: 'لسه مفيش تعليقات',
                      subtitle: 'كن أول واحد يعلّق على الفيديو',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    itemCount: comments.length,
                    separatorBuilder: (_, __) => Divider(color: tok.hair, height: 18),
                    itemBuilder: (_, i) {
                      final c = comments[i];
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onPerson?.call(i),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: tok.surface2,
                                border: Border.all(color: tok.hair),
                              ),
                              child: WIcon(WGlyph.person, size: 17, color: Colors.white70),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(c.name, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                                      const SizedBox(width: 6),
                                      Text(c.time, style: wt(8.5, color: tok.muted)),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(c.text, style: wt(10.5, color: tok.text.withValues(alpha: 0.85), h: 1.6)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                WIcon(WGlyph.heart, size: 14, color: tok.muted),
                                const SizedBox(height: 2),
                                Text(c.likes, style: wt(8.5, color: tok.muted)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: tok.bg,
              border: Border(top: BorderSide(color: tok.hair)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: tok.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: tok.hair),
              ),
              child: Row(
                children: [
                  Text('أضف تعليقاً...', style: wt(10, color: tok.muted)),
                  const Spacer(),
                  WIcon(WGlyph.send, size: 15, color: tok.green),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ————— صفحة أي شخص — بنفس لغة صفحة الموهبة —————
class PersonPage extends StatelessWidget {
  final Tok tok;
  final String name;
  final String handle;
  final String bio;
  final String country;
  final String chip;
  final String followers;
  final String likes;
  final String videos;
  final bool hasVideos;
  final VoidCallback? onBack;
  final VoidCallback? onFollow;
  final void Function(int)? onBottom;
  final int bottomIndex;
  const PersonPage({
    super.key,
    required this.tok,
    this.name = 'مريم',
    this.handle = '@maryam',
    this.bio = 'مستمتعة بالتلاوات والابتهالات • أسأل الله أن ينفع بما نسمع',
    this.country = 'مصر',
    this.chip = 'متابعة تلاوات',
    this.followers = '1.2K',
    this.likes = '8.4K',
    this.videos = '6',
    this.hasVideos = true,
    this.onBack,
    this.onFollow,
    this.onBottom,
    this.bottomIndex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: 88,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: tok.cover),
                      CoverPattern(tok: tok),
                      Positioned(
                        top: 8,
                        right: 10,
                        left: 10,
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: onBack,
                              behavior: HitTestBehavior.opaque,
                              child: WIcon(WGlyph.chevronLeft, size: 17, color: tok.text, mirror: true),
                            ),
                            const Spacer(),
                            Text('الصفحة الشخصية', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                            const Spacer(),
                            WIcon(WGlyph.share, size: 16, color: tok.text),
                            const SizedBox(width: 10),
                            WIcon(WGlyph.grid, size: 17, color: tok.text),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: Column(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tok.surface2,
                          border: Border.all(color: tok.bg, width: 3),
                        ),
                        child: WIcon(WGlyph.person, size: 34, color: Colors.black26),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(name, style: wt(13, color: tok.text, w: FontWeight.w700)),
                          const SizedBox(width: 4),
                          Verified(size: 13, color: tok.green),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('\u200F$handle', style: wt(9.5, color: tok.muted)),
                      const SizedBox(height: 8),
                      WChip(label: chip, tok: tok, tone: ChipTone.green, icon: WGlyph.book, size: 9.5),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(country, style: wt(10, color: tok.muted)),
                          const SizedBox(width: 4),
                          WIcon(WGlyph.flag, size: 11, color: Color(0xFFC8102E)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: [
                            _stat(videos, 'مقطع'),
                            _sep(),
                            _stat(likes, 'إعجاب'),
                            _sep(),
                            _stat(followers, 'متابع'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: wt(10, color: tok.muted, h: 1.7),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: WPrimaryButton(
                                label: 'متابعة',
                                tok: tok,
                                color: tok.green,
                                height: 36,
                                size: 11,
                                onTap: onFollow,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: WPrimaryButton(
                                label: 'رسالة',
                                tok: tok,
                                icon: WGlyph.send,
                                outline: true,
                                height: 36,
                                size: 10.5,
                                onTap: () {},
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: tok.hair),
                              ),
                              child: WIcon(WGlyph.mic, size: 15, color: tok.text),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (!hasVideos)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: EmptyState(
                            tok: tok,
                            icon: WGlyph.camera,
                            title: 'لسه مفيش فيديوهات',
                            subtitle: 'المستخدم ده لسه ما نزّلش حاجة',
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('فيديوهاته', style: wt(11, color: tok.text, w: FontWeight.w700)),
                              const SizedBox(height: 7),
                              GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 5,
                            mainAxisSpacing: 5,
                            childAspectRatio: 0.72,
                            children: demoVideos
                                
                                .map((v) => ClipRRect(
                                      borderRadius: BorderRadius.circular(7),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          PhotoStandIn(tok: tok, seed: 0.5),
                                          Positioned(
                                            bottom: 3,
                                            right: 4,
                                            child: Row(
                                              children: [
                                                WIcon(WGlyph.play, size: 9, color: Colors.white, filled: true),
                                                Text(v.views, style: wt(7.5, color: Colors.white, w: FontWeight.w700)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          WBottomBar(tok: tok, index: bottomIndex, onTap: (i) => onBottom?.call(i)),
        ],
      ),
    );
  }

  Widget _stat(String v, String l) => Expanded(
        child: Column(
          children: [
            Text(v, style: wt(12, color: tok.text, w: FontWeight.w700)),
            Text(l, style: wt(9, color: tok.muted)),
          ],
        ),
      );

  Widget _sep() => Container(width: 1, height: 20, color: tok.hair);
}

// ————— قائمة أشخاص: المتابعين أو الإعجابات —————
class PersonRow {
  final String name;
  final String handle;
  final String note;
  const PersonRow(this.name, this.handle, this.note);
}

class PeopleListScreen extends StatelessWidget {
  final Tok tok;
  final String title;
  final String count;
  final List<PersonRow> people;
  final bool searchable;
  final String emptyTitle;
  final String emptySubtitle;
  final void Function(int)? onPerson;
  final VoidCallback? onBack;
  const PeopleListScreen({
    super.key,
    required this.tok,
    required this.title,
    this.count = '0',
    this.people = const [],
    this.searchable = false,
    this.emptyTitle = 'لسه مفيش حد هنا',
    this.emptySubtitle = '',
    this.onPerson,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.hair))),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  behavior: HitTestBehavior.opaque,
                  child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                ),
                const Spacer(),
                Text(title, style: wt(13, color: tok.text, w: FontWeight.w700)),
                const SizedBox(width: 5),
                Text('($count)', style: wt(10, color: tok.muted)),
              ],
            ),
          ),
          if (searchable)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Container(
                height: 34,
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
                    Text('ابحث بالاسم', style: wt(10, color: tok.muted)),
                  ],
                ),
              ),
            ),
          Expanded(
            child: people.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: EmptyState(
                      tok: tok,
                      icon: WGlyph.person,
                      title: emptyTitle,
                      subtitle: emptySubtitle.isEmpty ? null : emptySubtitle,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    itemCount: people.length,
                    separatorBuilder: (_, __) => Divider(color: tok.hair, height: 16),
                    itemBuilder: (_, i) {
                      final u = people[i];
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onPerson?.call(i),
                        child: Row(
                          children: [
                            WIcon(WGlyph.chevronLeft, size: 15, color: tok.muted),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(u.name, style: wt(10.5, color: tok.text, w: FontWeight.w700)),
                                Text('\u200F${u.handle}', style: wt(8.5, color: tok.muted)),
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
    );
  }
}

// ————— صفحة خاصة —————
class PrivateGate extends StatelessWidget {
  final Tok tok;
  final String name;
  final String handle;
  final VoidCallback? onBack;
  final VoidCallback? onFollow;
  const PrivateGate({
    super.key,
    required this.tok,
    this.name = 'مريم',
    this.handle = '@maryam',
    this.onBack,
    this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tok.bg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  behavior: HitTestBehavior.opaque,
                  child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                ),
                const Spacer(),
                Text('الصفحة الشخصية', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: tok.gold.withValues(alpha: 0.5)),
                      ),
                      child: WIcon(WGlyph.lock, size: 24, color: tok.gold),
                    ),
                    const SizedBox(height: 14),
                    Text('هذه الصفحة خاصة', style: wt(13, color: tok.text, w: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      'حساب $name خاص. تابع الحساب عشان تشوف فيديوهاته.',
                      textAlign: TextAlign.center,
                      style: wt(10.5, color: tok.muted, h: 1.7),
                    ),
                    const SizedBox(height: 16),
                    WPrimaryButton(label: 'متابعة', tok: tok, color: tok.green, height: 36, size: 11, onTap: onFollow),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
