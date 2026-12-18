import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warattel/screens/explore_screen.dart';
import 'package:warattel/screens/home_screen.dart';
import 'package:warattel/screens/profile_screen.dart';
import 'package:warattel/screens/upload_screen.dart';
import 'package:warattel/store.dart';
import 'package:warattel/theme.dart';

Future<void> _loadFonts() async {
  final amiri = FontLoader('Amiri');
  amiri.addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  amiri.addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  await amiri.load();

  final icons = FontLoader('MaterialIcons');
  icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();

  final taj = FontLoader('Tajawal');
  taj.addFont(rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
  taj.addFont(rootBundle.load('assets/fonts/Tajawal-Medium.ttf'));
  taj.addFont(rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));
  await taj.load();
}

AppState _app() {
  final a = AppState();
  a.ready = true;
  a.me = <String, dynamic>{
    'id': 'u-demo',
    'name': 'أحمد غنيم',
    'handle': 'ahmed_ghonim',
    'bio': 'قارئ قرآن وابتهالات في المقامات',
    'country': 'مصر',
    'posts': 0,
    'totalLikes': 0,
    'followers': 0,
    'following': 0,
    'verified': false,
  };
  return a;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, ch) => Directionality(
        textDirection: TextDirection.rtl,
        child: ch ?? const SizedBox.shrink(),
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump(const Duration(milliseconds: 450));
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('home empty', (tester) async {
    final app = _app();
    await _pump(tester, HomeScreen(app: app, onUpload: () {}, onExplore: () {}));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/01_home_empty.png'));
  });

  testWidgets('profile', (tester) async {
    final app = _app();
    await _pump(tester, ProfileScreen(app: app, onUpload: () {}));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/02_profile.png'));
  });

  testWidgets('upload pick', (tester) async {
    final app = _app();
    await _pump(tester, UploadScreen(app: app));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03_upload.png'));
  });

  testWidgets('explore', (tester) async {
    final app = _app();
    await _pump(tester, ExploreScreen(app: app));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04_explore.png'));
  });
}
