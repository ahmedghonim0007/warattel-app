import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warattel/api.dart';
import 'package:warattel/design/theme_spec.dart';
import 'package:warattel/design/tokens.dart';
import 'package:warattel/screens/shell.dart';
import 'package:warattel/store.dart';
import 'package:warattel/ui/nav.dart';
import 'package:warattel/ui/profile_view.dart';

const String kImg = '/tmp/wrt/img';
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

Future<void> _seedAsset(String assetPath) async {
  final bytes = await File(assetPath).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final info = ImageInfo(image: frame.image);
  PaintingBinding.instance.imageCache.putIfAbsent(
    AssetImage(assetPath),
    () => OneFrameImageStreamCompleter(Future.value(info)),
  );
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

Map<String, dynamic> _post(int i) => {
      'id': 'p$i',
      'title': '﴿وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا﴾',
      'desc': 'تلاوة من سورة المزمل · مقام البيات',
      'tags': ['تلاوة', 'مقام_البيات'],
      'audio': 'تلاوة',
      'video': '',
      'thumb': '/t$i.jpg',
      'likes': 12400,
      'comments': 842,
      'saves': 1100,
      'shares': 214,
      'views': 24100,
      'author': {'name': 'عبد الرحمن الحسيني', 'handle': 'abdulrahman.qari', 'avatar': '/av.jpg'},
    };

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

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Plex'),
    home: Directionality(textDirection: TextDirection.rtl, child: child),
  ));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _settleImages(WidgetTester tester, AppState app, Finder host) async {
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _fonts();
    final raw = await rootBundle.loadString('assets/store/themes.json');
    for (final t in parseThemes(raw)) {
      final bg = t.bgImage;
      if (bg != null && File(bg).existsSync()) await _seedAsset(bg);
    }
    kHeroImg = (await (await ui.instantiateImageCodec(await File('$kImg/hero.png').readAsBytes())).getNextFrame()).image;
    HttpOverrides.global = _FakeHttpOverrides(await File('$kImg/hero.png').readAsBytes());
    await _seed(kBase + '/t0.jpg', '$kImg/hero.png');
    await _seed(kBase + '/av.jpg', '$kImg/portrait.png');
    for (var i = 0; i < 9; i++) {
      final name = ['hero', 'thumb-mushaf', 'thumb-mosque', 'thumb-mic', 'thumb-daff', 'thumb-dua'][i % 6];
      await _seed(kBase + '/t$i.jpg', '$kImg/$name.png');
    }
  });

  const ids = ['theme-001', 'theme-026', 'theme-050', 'theme-063', 'theme-089', 'theme-100'];

  for (final id in ids) {
    testWidgets('feed $id', (tester) async {
      final raw = await rootBundle.loadString('assets/store/themes.json');
      final spec = parseThemes(raw).firstWhere((t) => t.id == id);
      final app = _app();
      app.storeTok = spec.tok;
      app.storeThemeId = spec.id;
      app.storeBgImage = spec.bgImage;
      await _pump(tester, Shell(app: app));
      await _settleImages(tester, app, find.byType(Shell));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/applied-$id-feed.png'));
    });

    testWidgets('profile $id', (tester) async {
      final raw = await rootBundle.loadString('assets/store/themes.json');
      final spec = parseThemes(raw).firstWhere((t) => t.id == id);
      final app = _app();
      app.storeTok = spec.tok;
      app.storeThemeId = spec.id;
      app.storeBgImage = spec.bgImage;
      final tok = spec.tok;
      await _pump(
        tester,
        Scaffold(
          backgroundColor: tok.bg,
          body: ProfileView(
            tok: tok,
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
          bottomNavigationBar: WNav(tok: tok, index: 4, onAdd: () {}, onTap: (_) {}),
        ),
      );
      await _settleImages(tester, app, find.byType(ProfileView));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/applied-$id-profile.png'));
    });
  }
}
