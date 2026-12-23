import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'radio.dart';

/// مدخل اختبار للبث: بيشغّل الإذاعة على طول وبيكتب الحالة في اللوج
/// عشان نتأكد إن الصوت شغال على أندرويد مش بس إن الريكوست بيرد.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final r = RadioStation.i;
  r.init();
  r.playing.addListener(() => debugPrint('RADIO playing=${r.playing.value}'));
  r.busy.addListener(() => debugPrint('RADIO busy=${r.busy.value}'));
  r.error.addListener(() => debugPrint('RADIO error=${r.error.value}'));
  debugPrint('RADIO start');
  r.toggle();
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('radio check'))),
    ),
  );
}
