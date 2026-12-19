import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warattel/api.dart';
import 'package:warattel/design/tokens.dart';
import 'package:warattel/screens/comments_page.dart';
import 'package:warattel/screens/edit_profile_screen.dart';
import 'package:warattel/screens/more_screens.dart';
import 'package:warattel/screens/shell.dart';
import 'package:warattel/screens/upload_screen.dart';
import 'package:warattel/store.dart';
import 'package:warattel/ui/ic.dart';
import 'package:warattel/ui/nav.dart';
import 'package:warattel/ui/notifications_view.dart';
import 'package:warattel/ui/fullscreen_feed.dart';
import 'package:warattel/ui/profile_view.dart';
import 'package:warattel/ui/talents_screen.dart';
import 'package:warattel/widgets/reel_card.dart';

const String kImg = '/tmp/wrt/img';
late Uint8List kHero;
late ui.Image kHeroImg;

Future<void> _fonts() async {
  final plex = FontLoader('Plex');
  for (final f in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    plex.addFont(rootBundle.load('assets/fonts/Plex-$f.ttf'));
  }
  await plex.load();

  final amiri = FontLoader('Amiri');
  amiri.addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  amiri.addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  await amiri.load();

  try {
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  } catch (_) {}
}

Future<void> _seed(String url, String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final info = ImageInfo(image: frame.image);
  PaintingBinding.instance.imageCache.putIfAbsent(
    NetworkImage(url),
    () => OneFrameImageStreamCompleter(Future.value(info)),
  );
}

Map<String, dynamic> _post(int i, {List<String> thumbs = const []}) {
  final thumb = thumbs.isEmpty ? '/t$i.jpg' : thumbs[i % thumbs.length];
  return {
    'id': 'p$i',
    'title': '﴿وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا﴾',
    'desc': 'تلاوة من سورة المزمل · مقام البيات',
    'tags': ['تلاوة', 'مقام_البيات'],
    'audio': 'تلاوة',
    'video': '',
    'thumb': thumb,
    'likes': 12400,
    'comments': 842,
    'saves': 1100,
    'shares': 214,
    'views': 24100,
    'author': {'name': 'عبد الرحمن الحسيني', 'handle': 'abdulrahman.qari', 'avatar': '/av.jpg'},
  };
}

AppState _app() {
  final a = AppState();
  a.ready = true;
  a.tab = 'foryou';
  a.me = {
    'id': 'u1',
    'name': 'عبد الرحمن الحسيني',
    'handle': 'abdulrahman.qari',
    'bio': 'تلاوات ومقامات · بيات وصبا · المسجد الأزهر',
    'country': 'القاهرة',
    'followers': 184200,
    'following': 126,
    'totalLikes': 1400000,
    'posts': 9,
  };
  a.posts = [_post(0)];
  a.myPosts = List.generate(9, (i) => _post(i));
  return a;
}

Future<void> _pump(WidgetTester tester, Widget child, {Size size = const Size(1080, 2340), double dpr = 3}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Plex'),
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void _noop() {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _fonts();
    kHero = await File('$kImg/hero.png').readAsBytes();
    kHeroImg = (await (await ui.instantiateImageCodec(kHero)).getNextFrame()).image;
    await _seed(kBase + '/t0.jpg', '$kImg/hero.png');
    await _seed(kBase + '/av.jpg', '$kImg/portrait.png');
    for (var i = 0; i < 9; i++) {
      final name = ['hero', 'thumb-mushaf', 'thumb-mosque', 'thumb-mic', 'thumb-daff', 'thumb-dua'][i % 6];
      await _seed(kBase + '/t$i.jpg', '$kImg/$name.png');
    }
  });

  testWidgets('01 feed', (tester) async {
    await _pump(tester, Shell(app: _app()));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/01-feed.png'));
  });

  testWidgets('02 profile', (tester) async {
    final app = _app();
    await _pump(
      tester,
      Scaffold(
        backgroundColor: tokGreen.bg,
        body: ProfileView(
          tok: tokGreen,
          name: 'عبد الرحمن الحسيني',
          handle: 'abdulrahman.qari',
          bio: 'تلاوات ومقامات · بيات وصبا · المسجد الأزهر',
          country: 'القاهرة',
          role: 'تلاوة قرآن',
          kinds: const ['قارئ قرآن', 'مبتهل', 'مؤثر ديني'],
          verified: true,
          onCover: _noop,
          avatar: '/av.jpg',
          followers: 184200,
          following: 126,
          likes: 1400000,
          posts: app.myPosts,
          isMe: false,
        ),
        bottomNavigationBar: WNav(tok: tokGreen, index: 4, onAdd: () {}, onTap: (_) {}),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/02-profile.png'));
  });

  testWidgets('03 add sheet', (tester) async {
    await _pump(tester, Shell(app: _app()));
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.tapAt(Offset(size.width / 2, size.height - 40));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03-add.png'));
  });

  testWidgets('04 camera', (tester) async {
    CameraRecordScreen.debugPreview = RawImage(image: kHeroImg, fit: BoxFit.cover);
    addTearDown(() => CameraRecordScreen.debugPreview = null);
    await _pump(tester, const CameraRecordScreen(camera: null));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04-camera.png'));
  });

  testWidgets('05 upload', (tester) async {
    await _pump(
      tester,
      UploadScreen(
        app: _app(),
        debugStep: 'meta',
        debugPreview: RawImage(image: kHeroImg, fit: BoxFit.cover, alignment: const Alignment(0, -0.5)),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/05-upload.png'));
  });

  testWidgets('07 notifications', (tester) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final items = [
      NotifItem(
        kind: NotifKind.comment,
        name: 'سارة عبد الله',
        handle: 'sara.tajweed',
        avatar: '/av.jpg',
        text: 'ما شاء الله، مقام البيات ده تحفة',
        thumb: '/t0.jpg',
        at: now - 1000 * 60 * 12,
      ),
      NotifItem(
        kind: NotifKind.like,
        name: 'محمود الشيخ',
        handle: 'mahmoud.sheikh',
        avatar: '/av.jpg',
        thumb: '/t1.jpg',
        at: now - 1000 * 60 * 60 * 3,
      ),
      NotifItem(
        kind: NotifKind.follow,
        name: 'يوسف القارئ',
        handle: 'youssef.qari',
        avatar: '',
        at: now - 1000 * 60 * 60 * 26,
      ),
    ];
    await _pump(
      tester,
      Scaffold(
        backgroundColor: tokGreen.bg,
        body: NotificationsView(tok: tokGreen, items: items),
        bottomNavigationBar: WNav(tok: tokGreen, index: 2, onAdd: () {}, onTap: (_) {}),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/07-notifications.png'));
  });

  for (final th in [('light', tokLight), ('dark', tokDark), ('green', tokGreen)]) {
    testWidgets('08 theme ${th.$1}', (tester) async {
      final app = _app();
      final tk = th.$2;
      await _pump(
        tester,
        Scaffold(
          backgroundColor: tk.bg,
          body: ProfileView(
            tok: tk,
            name: 'عبد الرحمن الحسيني',
            handle: 'abdulrahman.qari',
            bio: 'تلاوات ومقامات · بيات وصبا · المسجد الأزهر',
            country: 'القاهرة',
            avatar: '/av.jpg',
            followers: 184200,
            following: 126,
            likes: 1400000,
            posts: app.myPosts,
            isMe: false,
          ),
          bottomNavigationBar: WNav(tok: tk, index: 3, onAdd: () {}, onTap: (_) {}, solid: true),
        ),
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/08-theme-${th.$1}.png'));
    });
  }

  testWidgets('09 profile light empty', (tester) async {
    await _pump(
      tester,
      Scaffold(
        backgroundColor: tokLight.bg,
        body: ProfileView(
          tok: tokLight,
          name: 'احمد',
          handle: 'ahmed_6',
          bio: '',
          country: 'مصر',
          followers: 0,
          following: 0,
          likes: 0,
          posts: const [],
          isMe: true,
          onSettings: () {},
          onSaved: () {},
        ),
        bottomNavigationBar: WNav(tok: tokLight, index: 3, onAdd: () {}, onTap: (_) {}),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/09-profile-light-empty.png'));
  });

  for (final th in [('light', WTheme.light), ('dark', WTheme.dark), ('green', WTheme.green)]) {
    testWidgets('10 settings ${th.$1}', (tester) async {
      final app = _app()..theme = th.$2;
      await _pump(tester, SettingsScreen(app: app));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/10-settings-${th.$1}.png'));
    });
  }

  for (final th in [('light', tokLight), ('dark', tokDark)]) {
    testWidgets('11 talents ${th.$1}', (tester) async {
      final tk = th.$2;
      final app = _app();
      final users = [
        {'id': 'u2', 'name': 'محمود الشيخ', 'handle': 'mahmoud.sheikh', 'avatar': '/av.jpg', 'bio': 'تلاوة · مقام الصبا'},
        {'id': 'u3', 'name': 'سارة عبد الله', 'handle': 'sara.tajweed', 'avatar': '/av.jpg', 'bio': 'إنشاد · القاهرة'},
        {'id': 'u4', 'name': 'يوسف القارئ', 'handle': 'youssef.qari', 'avatar': '', 'bio': 'أذان · الإسكندرية'},
      ];
      await _pump(
        tester,
        Scaffold(
          backgroundColor: tk.bg,
          body: TalentsScreen(app: app, tok: tk, debugUsers: users),
          bottomNavigationBar: WNav(tok: tk, index: 1, onAdd: () {}, onTap: (_) {}),
        ),
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/11-talents-${th.$1}.png'));
    });
  }

  testWidgets('12 comments sheet', (tester) async {
    final app = _app();
    final items = [
      {'text': 'ما شاء الله، تلاوة جميلة', 'author': {'name': 'سارة عبد الله', 'handle': 'sara', 'avatar': '/av.jpg'}},
      {'text': 'ربنا يبارك فيك', 'author': {'name': 'محمود الشيخ', 'handle': 'mahmoud', 'avatar': ''}},
    ];
    await _pump(
      tester,
      Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: RawImage(image: kHeroImg, fit: BoxFit.cover)),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: 780 * 0.55,
                  child: CommentsSheet(app: app, post: _post(0), tok: tokGreen, debugItems: items),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/12-comments.png'));
  });

  testWidgets('13 landscape reel', (tester) async {
    final app = _app();
    final post = _post(0);
    post['likes'] = 145800;
    post['comments'] = 1929;
    post['saves'] = 7678;
    post['shares'] = 3210;
    post['liked'] = true;
    await _pump(
      tester,
      ReelCard(post: post, app: app, active: true, debugLandscape: true),
      size: const Size(1080, 1200),
      dpr: 2,
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/13-landscape-reel.png'));
  });

  testWidgets('17 fullscreen feed', (tester) async {
    final app = _app();
    final post = _post(0);
    await _pump(
      tester,
      FullscreenFeed(app: app, startPost: post, tok: tokGreen),
      size: const Size(1080, 2340),
      dpr: 2.5,
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/17-fullscreen.png'));
  });

  testWidgets('14 edit profile', (tester) async {
    final app = _app();
    await _pump(tester, EditProfileScreen(app: app), size: const Size(1080, 2100), dpr: 2);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/14-edit-profile.png'));
  });

  testWidgets('15 owner menu', (tester) async {
    final app = _app();
    final post = _post(0);
    post['author'] = {'id': app.uid, 'name': 'عبد الرحمن الحسيني', 'handle': 'abdulrahman.qari', 'avatar': '/av.jpg'};
    await _pump(tester, ReelCard(post: post, app: app, active: true), size: const Size(1080, 2100), dpr: 2);
    await tester.tap(find.byKey(const ValueKey('reel-more')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/15-owner-menu.png'));
  });

  testWidgets('16 report sheet', (tester) async {
    final app = _app();
    final post = _post(1);
    post['author'] = {'id': 'other_user', 'name': 'أحمد', 'handle': 'ahmed.qari', 'avatar': '/av.jpg'};
    await _pump(tester, ReelCard(post: post, app: app, active: true), size: const Size(1080, 2100), dpr: 2);
    await tester.tap(find.byKey(const ValueKey('reel-more')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/16-report-sheet.png'));
  });

  testWidgets('06 bar', (tester) async {
    await _pump(
      tester,
      Scaffold(
        backgroundColor: tokGreen.bg,
        body: const SizedBox.expand(),
        bottomNavigationBar: WNav(tok: tokGreen, index: 0, onAdd: () {}, onTap: (_) {}, solid: true),
      ),
      size: const Size(1080, 330),
      dpr: 3,
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/06-bar.png'));
  });
}
