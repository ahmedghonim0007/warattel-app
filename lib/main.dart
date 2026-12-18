import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ورتّل',
      theme: buildTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kBgGrad),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Emblem(size: 66),
              const SizedBox(height: 18),
              const GoldText('ورتّل', size: 46),
              const SizedBox(height: 10),
              Text('مواهب صوتية في نور القرآن', style: taj(13, color: C.muted, w: FontWeight.w500)),
              const SizedBox(height: 26),
              SizedBox(
                width: 120,
                child: Ornament(color: C.gold),
              ),
              const SizedBox(height: 26),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: C.gold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
