import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

/// صورة مصغّرة من الفيديو (JPEG bytes) — بنسحب فريم بـffmpeg
Future<Uint8List> makeThumbnail(String videoPath) async {
  try {
    final dir = await getTemporaryDirectory();
    final out = '${dir.path}/warattel_thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final session = await FFmpegKit.execute(
      '-y -ss 0.8 -i "$videoPath" -frames:v 1 -vf scale=720:-2 -q:v 4 "$out"',
    );
    final code = await session.getReturnCode();
    if (!ReturnCode.isSuccess(code)) return Uint8List(0);
    final f = File(out);
    if (!await f.exists()) return Uint8List(0);
    final bytes = await f.readAsBytes();
    try {
      await f.delete();
    } catch (_) {}
    return bytes;
  } catch (_) {
    return Uint8List(0);
  }
}

/// نسبة تقريبية لمساحة الجلد المكشوف في الصورة (0..1)
Future<double> skinRatio(Uint8List jpg) async {
  if (jpg.isEmpty) return 0;
  try {
    final codec = await ui.instantiateImageCodec(jpg, targetWidth: 120);
    final frame = await codec.getNextFrame();
    final img = frame.image;
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return 0;
    final b = data.buffer.asUint8List();
    var skin = 0;
    var total = 0;
    for (var i = 0; i + 3 < b.length; i += 4) {
      final r = b[i];
      final g = b[i + 1];
      final bl = b[i + 2];
      total++;
      if (r > 95 && g > 40 && bl > 20 && r > g && r > bl && (r - g) > 15 && (r - bl) > 12) skin++;
    }
    return total == 0 ? 0 : skin / total;
  } catch (_) {
    return 0;
  }
}

/// استخراج أول 45 ثانية صوت WAV 16kHz mono + حساب مستوى الصوت
Future<Map<String, dynamic>> extractAudio(String videoPath) async {
  try {
    final dir = await getTemporaryDirectory();
    final out = '${dir.path}/warattel_aud_${DateTime.now().millisecondsSinceEpoch}.wav';
    final session = await FFmpegKit.execute(
      '-y -i "$videoPath" -t 45 -vn -ac 1 -ar 16000 -f wav "$out"',
    );
    final code = await session.getReturnCode();
    if (!ReturnCode.isSuccess(code)) return {'b64': '', 'rms': 0.0};
    final f = File(out);
    if (!await f.exists()) return {'b64': '', 'rms': 0.0};
    final bytes = await f.readAsBytes();
    try {
      await f.delete();
    } catch (_) {}
    var sum = 0.0;
    var n = 0;
    for (var i = 44; i + 1 < bytes.length; i += 2) {
      final s = ((bytes[i] | (bytes[i + 1] << 8)).toSigned(16)) / 32768.0;
      sum += s * s;
      n++;
    }
    final rms = n == 0 ? 0.0 : math.sqrt(sum / n);
    return {'b64': base64Encode(bytes), 'rms': rms};
  } catch (_) {
    return {'b64': '', 'rms': 0.0};
  }
}
