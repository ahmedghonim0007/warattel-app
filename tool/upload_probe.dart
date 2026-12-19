import 'dart:convert';
import 'dart:io';

import 'package:warattel/api.dart';

Future<void> main(List<String> args) async {
  final path = args.isNotEmpty ? args[0] : '/tmp/t.mp4';
  final size = await File(path).length();
  stdout.writeln('file=$path bytes=$size');
  final sw = Stopwatch()..start();
  var lastPct = -1;
  try {
    final res = await Api.upload(
      userId: 'mxtcux375zqt2t1k',
      videoPath: path,
      title: 'probe',
      desc: 'probe upload',
      tags: 'تلاوة',
      kind: 'tilawa',
      durationSec: 3,
      thumbBytes: const [],
      visibility: 'all',
      audioB64: '',
      rms: 0,
      skin: 0,
      onProgress: (p) {
        final pct = (p * 100).round();
        if (pct != lastPct && pct % 25 == 0) {
          lastPct = pct;
          stdout.writeln('progress $pct% (${sw.elapsedMilliseconds}ms)');
        }
      },
    );
    final j = jsonEncode(res);
    stdout.writeln('RESPONSE ${sw.elapsedMilliseconds}ms: ${j.length > 300 ? j.substring(0, 300) : j}');
  } catch (e) {
    stdout.writeln('ERROR after ${sw.elapsedMilliseconds}ms: $e');
  }
}
