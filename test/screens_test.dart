import 'dart:async';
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
import 'package:warattel/screens/live_screen.dart';
import 'package:warattel/screens/store_screen.dart';
import 'package:warattel/design/theme_spec.dart';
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


// ---- fake HTTP عشان الصورة تغطي في الرندر من غير شبكة ----
class _FakeHttpOverrides extends HttpOverrides {
  _FakeHttpOverrides(this.bytes);
  final Uint8List bytes;
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeClient(bytes);
}

class _FakeClient implements HttpClient {
  _FakeClient(this.bytes);
  final Uint8List bytes;
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeReq(bytes);
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _FakeReq(bytes);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeReq implements HttpClientRequest {
  _FakeReq(this.bytes);
  final Uint8List bytes;
  @override
  final HttpHeaders headers = _FakeHeaders();
  @override
  Future<HttpClientResponse> close() async => _FakeRes(bytes);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _FakeRes implements HttpClientResponse {
  _FakeRes(this.bytes);
  final Uint8List bytes;
  @override
  int get statusCode => 200;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  HttpHeaders get headers => _FakeHeaders();
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData, {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.value(bytes).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void _noop() {}

Widget _wash(ThemeSpec spec, Widget child) {
  final img = spec.bgImage;
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (img != null)
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28, tileMode: TileMode.clamp),
            child: Image.asset(img, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
          ),
        child,
      ],
    ),
  );
}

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
        body: NotificationsView(
          tok: tokGreen,
          items: items,
          chats: [
            {'userId': 'u1', 'name': 'سارة عبد الله', 'picture': '/av.jpg', 'text': 'ما شاء الله، مقام البيات ده تحفة', 'unread': 2},
            {'userId': 'u2', 'name': 'محمود الشيخ', 'picture': '/av.jpg', 'text': 'ممكن نتكلم عن التلاوة؟', 'unread': 1},
          ],
          unreadMessages: 3,
        ),
        bottomNavigationBar: WNav(tok: tokGreen, index: 3, onAdd: () {}, onTap: (_) {}, badge: 3),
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


  testWidgets('18 profile with cover', (tester) async {
    final app = _app();
    final bytes = File('/tmp/cover_test.jpg').readAsBytesSync();
    HttpOverrides.global = _FakeHttpOverrides(bytes);
    addTearDown(() => HttpOverrides.global = null);
    await (() async {
      await _pump(
        tester,
        Scaffold(
          backgroundColor: tokGreen.bg,
          body: ProfileView(
            tok: tokGreen,
            name: 'احمد',
            handle: 'ahmed_6',
            bio: '',
            country: 'مصر',
            avatar: '/av.jpg',
            cover: '/a/cover.jpg',
            coverScale: 1.35,
            followers: 0,
            following: 0,
            likes: 0,
            posts: app.myPosts,
            isMe: true,
            onCover: _noop,
            onSettings: _noop,
          ),
          bottomNavigationBar: WNav(tok: tokGreen, index: 3, onAdd: _noop, onTap: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/18-profile-cover.png'));
    })();
  });

  testWidgets('19 live screen', (tester) async {
    final app = _app();
    await _pump(
      tester,
      LiveStreamScreen(
        app: app,
        tok: tokGreen,
        hostId: 'u1',
        hostName: 'عبد الرحمن الحسيني',
        title: 'تلاوة مباشرة من المسجد الأزهر',
        isHost: true,
        autoPoll: false,
        debugMembers: const [
          {'userId': 'u1', 'role': 'video', 'name': 'عبد الرحمن الحسيني', 'picture': '/av.jpg'},
          {'userId': 'u2', 'role': 'video', 'name': 'سارة عبد الله', 'picture': '/av.jpg'},
          {'userId': 'u3', 'role': 'video', 'name': 'محمود الشيخ', 'picture': '/av.jpg'},
          {'userId': 'u4', 'role': 'audio', 'name': 'يوسف القارئ', 'picture': ''},
          {'userId': 'u5', 'role': 'audio', 'name': 'منى', 'picture': ''},
        ],
      ),
      size: const Size(1080, 2340),
      dpr: 2.5,
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/19-live.png'));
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

  testWidgets('20 store', (tester) async {
    await _pump(tester, StoreScreen(app: _app()));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/20-store.png'));
  });

  testWidgets('21 store themes', (tester) async {
    final app = _app();
    app.storeThemes = const [
      ThemeSpec(id: 'green', name: 'أخضر ديني', desc: 'الأخضر الهادئ', dark: true, tok: tokGreen),
      ThemeSpec(id: 'dark', name: 'غامق', desc: 'أسود ليلي', dark: true, tok: tokDark),
      ThemeSpec(id: 'light', name: 'فاتح', desc: 'نهاري أبيض', dark: false, tok: tokLight),
    ];
    await _pump(tester, StoreScreen(app: app, initialTab: 'themes'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/21-store-themes.png'));
  });

  testWidgets('22 store frames', (tester) async {
    await _pump(tester, StoreScreen(app: _app(), initialTab: 'frames'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/22-store-frames.png'));
  });

  testWidgets('24 store real catalogue from assets', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final themes = parseThemes(raw);
    expect(themes.length, 100);
    final app = _app();
    app.storeThemes = themes;
    await _pump(tester, StoreScreen(app: app, initialTab: 'themes'));
    final built = tester.widgetList(find.byType(ThemeCard)).length;
    expect(built, greaterThan(0));
    expect(built, lessThan(30));
    debugPrint('catalogue: ${themes.length} themes, built cards: $built');
  });

  testWidgets('25 store real catalogue render', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final themes = parseThemes(raw);
    final app = _app();
    app.storeThemes = themes;
    await _pump(tester, StoreScreen(app: app, initialTab: 'themes'));
    await tester.runAsync(() async {
      for (final t in themes.take(8)) {
        final bg = t.bgImage;
        if (bg == null) continue;
        await precacheImage(AssetImage(bg), tester.element(find.byType(StoreScreen)));
      }
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/25-store-catalogue.png'));
  });

  testWidgets('26 theme applied to the app', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final themes = parseThemes(raw);
    final app = _app();
    app.storeThemes = themes;
    final spec = themes.firstWhere((t) => t.id == 'theme-046');
    app.storeTok = spec.tok;
    app.storeThemeId = spec.id;
    app.storeBgImage = spec.bgImage;
    app.storeScrim = spec.scrim;
    await _pump(tester, _wash(spec, Shell(app: app)));
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(Shell)));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/26-theme-feed-046.png'));
  });

  testWidgets('27 theme applied to the profile', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final themes = parseThemes(raw);
    final spec = themes.firstWhere((t) => t.id == 'theme-046');
    final app = _app();
    await _pump(
      tester,
      _wash(
        spec,
        Scaffold(
          backgroundColor: spec.tok.wash(spec.scrim).bg,
          body: ProfileView(
            tok: spec.tok.wash(spec.scrim),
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
          bottomNavigationBar: WNav(tok: spec.tok.wash(spec.scrim), index: 4, onAdd: () {}, onTap: (_) {}),
        ),
      ),
    );
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(ProfileView)));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/27-theme-profile-046.png'));
  });

  testWidgets('23 store 120 themes stays lazy', (tester) async {
    final app = _app();
    app.storeThemes = List.generate(
      120,
      (i) => ThemeSpec(id: 'th$i', name: 'ثيم $i', desc: '', dark: true, tok: i.isEven ? tokGreen : tokDark),
    );
    await _pump(tester, StoreScreen(app: app, initialTab: 'themes'));
    final built = tester.widgetList(find.byType(ThemeCard)).length;
    expect(built, lessThan(120));
    expect(built, lessThan(30));
    debugPrint('built cards: $built of 120');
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

  // ---- الثيم الافتراضي (theme-000): رندر حقيقي من كود التطبيق ----
  Widget _defaultShell(ThemeSpec spec, Widget child) {
    final tok = spec.tok.wash(spec.scrim);
    final img = spec.bgImage;
    final f = spec.insetFrac;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (img != null) Image.asset(img, fit: BoxFit.cover, filterQuality: FilterQuality.high),
          Padding(
            padding: EdgeInsets.fromLTRB(
                f[0] * 432.0, f[1] * 768.0, f[2] * 432.0, f[3] * 768.0),
            child: Scaffold(backgroundColor: tok.bg, body: child),
          ),
        ],
      ),
    );
  }

  AppState _defaultApp(ThemeSpec spec) {
    final app = _app();
    app.storeTok = spec.tok;
    app.storeThemeId = spec.id;
    app.storeBgImage = spec.bgImage;
    app.storeScrim = spec.scrim;
    app.storeBlur = spec.blur;
    app.storeInsetFrac = spec.insetFrac;
    return app;
  }

  Future<void> _defaultPump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Plex'),
      home: child,
    ));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('30 default theme profile', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final spec = parseThemes(raw).firstWhere((t) => t.id == 'theme-000');
    final app = _defaultApp(spec);
    await _defaultPump(tester, _defaultShell(spec, Shell(app: app, initialIndex: 3)));
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(Shell)));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/30-default-profile.png'));
  }, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('31 default theme reels', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final spec = parseThemes(raw).firstWhere((t) => t.id == 'theme-000');
    final app = _defaultApp(spec);
    await _defaultPump(tester, _defaultShell(spec, Shell(app: app, initialIndex: 0)));
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(Shell)));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/31-default-reels.png'));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
