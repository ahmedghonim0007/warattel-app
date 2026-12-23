import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// إذاعة القرآن الكريم — بث واحد بيكمل شغل لما تتنقل بين التابات،
/// وبيفضل شغال لحد ما التطبيق يتقفل.
class RadioStation {
  RadioStation._();
  static final RadioStation i = RadioStation._();

  /// البث اللي الكارت بيشغّله.
  static const String url = 'https://qurango.net/radio/mix';

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _sub;

  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  final ValueNotifier<bool> busy = ValueNotifier<bool>(false);
  final ValueNotifier<String?> error = ValueNotifier<String?>(null);

  bool _loaded = false;

  void init() {
    if (_sub != null) return;
    _sub = _player.playerStateStream.listen((s) {
      playing.value = s.playing && s.processingState != ProcessingState.completed;
    });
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
        await _player.setUrl(url);
        _loaded = true;
      }
      unawaited(_player.play());
    } catch (_) {
      _loaded = false;
      error.value = 'مش قادر أوصل للبث، جرّب تاني';
      playing.value = false;
    } finally {
      busy.value = false;
    }
  }
}
