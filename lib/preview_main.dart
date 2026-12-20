import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'screens/store_screen.dart';
import 'store.dart';

/// نقطة دخول للمعاينة على الويب بس (مش بتتبني في التطبيق):
/// بتفتح التطبيق على طول من غير تسجيل دخول، وبتطبق ثيم من الكتالوج،
/// عشان نقدر نشوف شكل الثيم على شاشات التطبيق الحقيقية.
const String kPreviewTheme = String.fromEnvironment('PREVIEW_THEME', defaultValue: 'theme-046');
/// الشاشة اللي المعاينة تفتح عليها: 0 الريلز، 3 الملف الشخصي.
const int kPreviewTab = int.fromEnvironment('PREVIEW_TAB', defaultValue: 0);

/// الشاشة المطلوبة: من رابط الصفحة ?tab=3 (الملف الشخصي) وإلا الافتراضي.
int previewTabFromUrl() {
  try {
    final q = Uri.base.queryParameters['tab'];
    if (q != null) return int.parse(q);
  } catch (_) {}
  return kPreviewTab;
}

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
    await app.loadStoreFrames();
    for (final t in app.storeThemes) {
      if (t.id == kPreviewTheme) {
        app.storeTok = t.tok;
        app.storeThemeId = t.id;
        app.storeBgImage = t.bgImage;
        app.storeScrim = t.scrim;
        app.storeBlur = t.blur;
        app.storeInsetFrac = t.insetFrac;
        app.storeVeil = t.veil;
        app.storeDome = t.dome;
      }
    }
    final qcoins = Uri.base.queryParameters['coins'];
    if (qcoins != null) app.coins = int.tryParse(qcoins) ?? app.coins;
    final qown = Uri.base.queryParameters['owned'];
    if (qown != null && qown.isNotEmpty) app.ownedFrames = qown.split(',').toSet();
    final qf = Uri.base.queryParameters['frame'];
    if (qf != null && qf.isNotEmpty) app.frame = qf;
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
        final f = app.storeInsetFrac;
        final sz = MediaQuery.sizeOf(context);
        final inner = child ?? const SizedBox.shrink();
        final body = (f[0] + f[1] + f[2] + f[3]) <= 0
            ? inner
            : Padding(
                padding: EdgeInsets.fromLTRB(
                    f[0] * sz.width, f[1] * sz.height, f[2] * sz.width, f[3] * sz.height),
                child: inner,
              );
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
                    // حجاب ناعم فوق الصورة: تدرّج بيغمّق اللي فوق واللي تحت من غير أي حواف مستقيمة
                    if (app.storeVeil)
                      IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.fromRGBO(4, 11, 24, 0.84),
                              Color.fromRGBO(4, 11, 24, 0.42),
                              Color.fromRGBO(4, 11, 24, 0.54),
                              Color.fromRGBO(4, 11, 24, 0.66),
                              Color.fromRGBO(4, 11, 24, 0.80),
                              Color.fromRGBO(4, 11, 24, 0.92),
                            ],
                            stops: const [0.0, 0.18, 0.40, 0.60, 0.80, 1.0],
                          ),
                        ),
                      ),
                    ),
                  body,
                ]),
        );
      },
      home: !ready
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (Uri.base.queryParameters['screen'] == 'store'
              ? StoreScreen(app: app)
              : Shell(app: app, initialIndex: previewTabFromUrl())),
    );
  }
}
