import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart' hide Wordmark;
import 'design/bits.dart';
import 'design/icons.dart';
import 'design/tokens.dart';

/// بنعرف بيه لما شاشة تتغطى بشاشة تانية (عشان الفيديو يقف).
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WarattelApp());
}

class WarattelApp extends StatefulWidget {
  const WarattelApp({super.key});

  @override
  State<WarattelApp> createState() => _WarattelAppState();
}

class _WarattelAppState extends State<WarattelApp> {
  final AppState app = AppState();

  @override
  void initState() {
    super.initState();
    app.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) => _app(),
    );
  }

  Widget _app() {
    final tok = app.tokForPlatform(WidgetsBinding.instance.platformDispatcher.platformBrightness);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ورتّل',
      theme: ThemeData(
        brightness: tok.isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: tok.bg,
        canvasColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: tok.green,
          brightness: tok.isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    // خلفية الثيم: بتتغطي وبتتنعّم عمداً، وفوقها طبقة تغميق من لون الثيم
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
                  ],
                ),
        );
      },
      navigatorObservers: [routeObserver],
      home: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          if (!app.ready) return const SplashScreen();
          if (app.me == null) return LoginScreen(app: app);
          return Shell(app: app);
        },
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(WTheme.green);
    return Scaffold(
      backgroundColor: tok.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 130,
              width: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: CustomPaint(painter: ArchPainter(tok.gold))),
                  WIcon(WGlyph.book, size: 30, color: tok.gold, stroke: 1.4),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wordmark(tok: tok, size: 26),
            const SizedBox(height: 8),
            Text('تلاوة · ابتهال · أذان', style: wt(10, color: tok.muted)),
            const SizedBox(height: 22),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 1.4, color: tok.gold.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}
