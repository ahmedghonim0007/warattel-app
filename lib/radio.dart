import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

/// إذاعة القرآن الكريم — بث واحد بيكمل شغل لما تتنقل بين التابات،
/// وبيفضل شغال لحد ما التطبيق يتقفل.
class RadioStation {
  RadioStation._();
  static final RadioStation i = RadioStation._();

  /// البث اللي الكارت بيشغّله (راديو جارد بيرد 302 على نود متغير).
  static const String url = 'https://n0e.radiojar.com/8s5u5tpdtwzuv';

  /// مصدر بديل لو الأول مش رادّ.
  static const String fallback =
      'https://service.webvideocore.net/CL1olYogIrDWvwqiIKK7eCxOS4PStqG9DuEjAr2ZjZQtvS3d4y9r0cvRhvS17SGN/a_7a4vuubc6mo8.m3u8';

  static const Duration _resolveTimeout = Duration(seconds: 8);
  static const Duration _openTimeout = Duration(seconds: 12);

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _sub;

  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  final ValueNotifier<bool> busy = ValueNotifier<bool>(false);
  final ValueNotifier<String?> error = ValueNotifier<String?>(null);

  bool _loaded = false;

  void init() {
    if (_sub != null) return;
    _player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace st) {
        // أي خطأ في البث: نرجّع الكارت لحالته الهادية عشان يجرّب تاني.
        _loaded = false;
        playing.value = false;
        busy.value = false;
        error.value = 'البث مش رادّ دلوقتي، جرّب تاني';
      },
    );
    _sub = _player.playerStateStream.listen((s) {
      playing.value = s.playing && s.processingState != ProcessingState.completed;
      if (s.processingState == ProcessingState.completed) {
        _loaded = false;
      }
    });
  }

  /// راديو جارد بيرد 302 على نود متغير وبيرجّع http — بنقرا الهيدر بس
  /// (من غير ما نسحب البث نفسه) وبنحوّل اللينك لـ https عشان أندرويد
  /// مايرفضش الاتصال، وبناخد توكن جديد كل مرة.
  Future<String?> _resolve() async {
    final client = http.Client();
    try {
      final req = http.Request('GET', Uri.parse(url))
        ..followRedirects = false
        ..headers['User-Agent'] = 'ExoPlayerLib/2.19.1';
      final res = await client.send(req).timeout(_resolveTimeout);
      final loc = res.headers['location'];
      // مش محتاجين جسم البث، بس نقفل الاتصال.
      unawaited(res.stream.drain<void>().catchError((_) {}));
      if (loc != null && loc.isNotEmpty) {
        return loc.replaceFirst(RegExp(r'^http://'), 'https://');
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  Future<void> _load() async {
    final resolved = await _resolve();
    if (resolved != null) {
      try {
        await _player.setUrl(resolved).timeout(_openTimeout);
        debugPrint('RADIO setUrl ok $resolved');
        _loaded = true;
        return;
      } catch (_) {
        _loaded = false;
      }
    }
    // المصدر البديل
    debugPrint('RADIO trying fallback');
    await _player.setUrl(fallback).timeout(_openTimeout);
    debugPrint('RADIO fallback ok');
    _loaded = true;
  }

  Future<void> toggle() async {
    init();
    if (_player.playing) {
      await _player.pause();
      return;
    }
    busy.value = true;
    error.value = null;
    try {
      if (!_loaded) {
        await _load();
      }
      unawaited(_player.play());
    } catch (_) {
      _loaded = false;
      error.value = 'البث مش رادّ دلوقتي، جرّب تاني';
      playing.value = false;
    } finally {
      busy.value = false;
    }
  }
}
