import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warattel/api.dart';
import 'package:warattel/design/theme_spec.dart';
import 'package:warattel/screens/shell.dart';
import 'package:warattel/store.dart';

const String kImg = '/tmp/wrt/img';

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
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  HttpHeaders get headers => _FakeHeaders();
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.value(bytes)
          .listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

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

/// نفس بناء التطبيق الحقيقي (lib/main.dart): خلفية الثيم + هوامش المحتوى + الشل.
Widget _appShell(ThemeSpec spec, Widget child) {
  final tok = spec.tok.wash(spec.scrim);
  final img = spec.bgImage;
  final f = spec.insetFrac;
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (img != null) Image.asset(img, fit: BoxFit.cover, filterQuality: FilterQuality.high),
        LayoutBuilder(
          builder: (context, c) {
            final inner = Scaffold(backgroundColor: tok.bg, body: child);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  f[0] * c.maxWidth, f[1] * c.maxHeight, f[2] * c.maxWidth, f[3] * c.maxHeight),
              child: inner,
            );
          },
        ),
      ],
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget child) async {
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _fonts();
    await _seed(kBase + '/t0.jpg', '$kImg/hero.png');
    await _seed(kBase + '/av.jpg', '$kImg/portrait.png');
    for (var i = 0; i < 9; i++) {
      final name = ['hero', 'thumb-mushaf', 'thumb-mosque', 'thumb-mic', 'thumb-daff', 'thumb-dua'][i % 6];
      await _seed(kBase + '/t$i.jpg', '$kImg/$name.png');
    }
  });

  testWidgets('default theme: reels', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final spec = parseThemes(raw).firstWhere((t) => t.id == 'theme-000');
    final app = _app();
    app.storeTok = spec.tok;
    app.storeThemeId = spec.id;
    app.storeBgImage = spec.bgImage;
    app.storeScrim = spec.scrim;
    app.storeBlur = spec.blur;
    app.storeInsetFrac = spec.insetFrac;
    await _pump(tester, _appShell(spec, Shell(app: app, initialIndex: 0)));
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(Shell)));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/default-theme-reels.png'));
  });

  testWidgets('default theme: profile', (tester) async {
    final raw = await rootBundle.loadString('assets/store/themes.json');
    final spec = parseThemes(raw).firstWhere((t) => t.id == 'theme-000');
    final app = _app();
    app.storeTok = spec.tok;
    app.storeThemeId = spec.id;
    app.storeBgImage = spec.bgImage;
    app.storeScrim = spec.scrim;
    app.storeBlur = spec.blur;
    app.storeInsetFrac = spec.insetFrac;
    await _pump(tester, _appShell(spec, Shell(app: app, initialIndex: 3)));
    await tester.runAsync(() async {
      final bg = spec.bgImage;
      if (bg != null) await precacheImage(AssetImage(bg), tester.element(find.byType(Shell)));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/default-theme-profile.png'));
  });
}

