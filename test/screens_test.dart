import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warattel/concepts/concept_app.dart';
import 'package:warattel/design/board.dart';
import 'package:warattel/design/tokens.dart';
import 'package:warattel/screens/explore_screen.dart';
import 'package:warattel/screens/home_screen.dart';
import 'package:warattel/screens/login_screen.dart';
import 'package:warattel/screens/more_screens.dart';
import 'package:warattel/screens/profile_screen.dart';
import 'package:warattel/screens/search_screen.dart';
import 'package:warattel/screens/upload_screen.dart';
import 'package:warattel/store.dart';
import 'package:warattel/concepts/concepts.dart';
import 'package:warattel/concepts/profile_levels.dart';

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

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1350, 3420);
  tester.view.devicePixelRatio = 1.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: child,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('concept 1 light', (tester) async {
    await _pump(tester, const ConceptBoard(c: conceptLight));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/concept_1.png'));
  });

  testWidgets('concept 2 dark', (tester) async {
    await _pump(tester, const ConceptBoard(c: conceptDark));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/concept_2.png'));
  });

  testWidgets('concept 3 grey', (tester) async {
    await _pump(tester, const ConceptBoard(c: conceptGrey));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/concept_3.png'));
  });

  testWidgets('app all 1 light', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptLight));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/all_1.png'));
  });

  testWidgets('app all 2 dark', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptDark));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/all_2.png'));
  });

  testWidgets('app all 3 grey', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptGrey));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/all_3.png'));
  });

  testWidgets('app white theme', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptWhite));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/app_white.png'));
  });

  testWidgets('app black theme', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptBlack));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/app_black.png'));
  });

  testWidgets('profile ornament levels', (tester) async {
    tester.view.physicalSize = const Size(2200, 1520);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: ProfileLevelsBoard())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/profile_levels.png'));
  });

  testWidgets('app green theme', (tester) async {
    await _pump(tester, const ConceptApp(c: conceptEmerald));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/app_green.png'));
  });

  testWidgets('design board 12 screens', (tester) async {
    tester.view.physicalSize = const Size(1400, 1010);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: ScreensBoard())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/board.png'));
  });

  testWidgets('design feed full', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: FeedFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/feed_full.png'));
  });

  testWidgets('design talent full', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: TalentFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/talent_full.png'));
  });

  testWidgets('design comments sheet', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: CommentsFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/comments.png'));
  });

  testWidgets('design person page', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: PersonFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/person_full.png'));
  });

  testWidgets('design followers_full', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: FollowersFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/followers_full.png'));
  });

  testWidgets('design likers_full', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: LikersFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/likers_full.png'));
  });

  testWidgets('design private_full', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: PrivateFull())));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/private_full.png'));
  });

  testWidgets('wired home empty', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد', 'followers': 0, 'totalLikes': 0};
    app.posts = [];
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(app: app, tok: tokGreen, onUpload: () {}, onExplore: () {}, onSearch: () {}, onLive: () {}),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_home_empty.png'));
  });

  testWidgets('wired profile', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد ورتل', 'followers': 12, 'totalLikes': 48700, 'posts': 0, 'private': false};
    app.myPosts = [];
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: ProfileScreen(app: app, onUpload: () {}, tok: tokGreen)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_profile.png'));
  });

  testWidgets('wired settings', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد', 'private': false};
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: SettingsScreen(app: app)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_settings.png'));
  });

  testWidgets('wired explore', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد'};
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: ExploreScreen(app: app, tok: tokGreen)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_explore.png'));
  });

  testWidgets('wired upload pick', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد'};
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: UploadScreen(app: app)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_upload_pick.png'));
  });

  testWidgets('wired search', (tester) async {
    final app = AppState();
    app.me = {'id': 'u1', 'handle': 'ahmed', 'name': 'أحمد'};
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: SearchScreen(app: app, tok: tokGreen)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_search.png'));
  });

  testWidgets('wired login intro', (tester) async {
    final app = AppState();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: LoginScreen(app: app)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/wired_login.png'));
  });
}
