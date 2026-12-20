import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'store.dart';

/// نقطة دخول للمعاينة على الويب بس (مش بتتبني في التطبيق):
/// بتفتح التطبيق على طول من غير تسجيل دخول، وبتطبق ثيم من الكتالوج،
/// عشان نقدر نشوف شكل الثيم على شاشات التطبيق الحقيقية.
const String kPreviewTheme = String.fromEnvironment('PREVIEW_THEME', defaultValue: 'theme-046');

void main() {
  runApp(const PreviewApp());
}

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  final AppState app = AppState();
  bool ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await app.loadStoreThemes();
    for (final t in app.storeThemes) {
      if (t.id == kPreviewTheme) {
        app.storeTok = t.tok;
        app.storeThemeId = t.id;
        app.storeBgImage = t.bgImage;
        app.storeScrim = t.scrim;
        app.storeBlur = t.blur;
      }
    }
    app.ready = true;
    app.me = {
      'id': 'preview',
      'name': 'عبد الرحمن الحسيني',
      'handle': 'abdulrahman.qari',
      'bio': 'تلاوات ومقامات · بيات وصبا · المسجد الأزهر',
      'country': 'القاهرة',
      'followers': 184200,
      'following': 126,
      'totalLikes': 1400000,
      'posts': 3,
      'verified': true,
    };
    app.posts = [
      {
        'id': 'p1',
        'title': '﴿وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا﴾',
        'desc': 'تلاوة من سورة المزمل · مقام البيات',
        'tags': ['تلاوة'],
        'audio': 'تلاوة',
        'video': '',
        'thumb': '',
        'likes': 12400,
        'comments': 842,
        'saves': 1100,
        'shares': 214,
        'views': 24100,
        'author': {'name': 'عبد الرحمن الحسيني', 'handle': 'abdulrahman.qari', 'avatar': ''},
      }
    ];
    app.myPosts = app.posts;
    if (mounted) setState(() => ready = true);
  }

  @override
  Widget build(BuildContext context) {
    final tok = app.tokForPlatform(Brightness.dark);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ورتّل — معاينة',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: tok.bg,
        canvasColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(seedColor: tok.green, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Plex',
      ),
      builder: (context, child) {
        final img = app.storeBgImage;
        final body = child ?? const SizedBox.shrink();
        return Directionality(
          textDirection: TextDirection.rtl,
          child: img == null
              ? body
              : Stack(fit: StackFit.expand, children: [
                  if (app.storeBlur <= 0)
                    Image.asset(img, fit: BoxFit.cover, filterQuality: FilterQuality.high)
                  else
                    ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                          sigmaX: app.storeBlur, sigmaY: app.storeBlur, tileMode: TileMode.clamp),
                      child: Image.asset(img, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
                    ),
                  body,
                ]),
        );
      },
      home: ready ? Shell(app: app) : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
