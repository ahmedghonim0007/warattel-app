String arDigits(String s) {
  const map = {
    '0': '٠',
    '1': '١',
    '2': '٢',
    '3': '٣',
    '4': '٤',
    '5': '٥',
    '6': '٦',
    '7': '٧',
    '8': '٨',
    '9': '٩',
  };
  final b = StringBuffer();
  for (final ch in s.split('')) {
    b.write(map[ch] ?? ch);
  }
  return b.toString();
}

/// 1420 -> "١٤٢٠", 1420000 -> "١.٤ مليون", 14200 -> "١٤.٢ ألف"
String arCount(num n) {
  final v = n.toDouble();
  if (v >= 1000000) {
    final x = (v / 1000000);
    return arDigits(_trim(x)) + ' مليون';
  }
  if (v >= 1000) {
    final x = (v / 1000);
    return arDigits(_trim(x)) + ' ألف';
  }
  if (v.round() == 0) return '0';
  return arDigits(v.round().toString());
}

String _trim(double x) {
  final s = x >= 100 ? x.round().toString() : x.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// 35s -> "0:35" then arabic digits
String clock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final m = s ~/ 60;
  final r = s % 60;
  return arDigits('$m:${r.toString().padLeft(2, '0')}');
}

String timeAgo(int? ms) {
  if (ms == null || ms == 0) return '';
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ms));
  if (d.inMinutes < 1) return 'الآن';
  if (d.inMinutes < 60) return 'قبل ' + arDigits(d.inMinutes.toString()) + ' دقيقة';
  if (d.inHours < 24) return 'قبل ' + arDigits(d.inHours.toString()) + ' ساعة';
  if (d.inDays < 30) return 'قبل ' + arDigits(d.inDays.toString()) + ' يوم';
  final m = (d.inDays / 30).floor();
  if (m < 12) return 'قبل ' + arDigits(m.toString()) + ' شهر';
  return 'قبل ' + arDigits((d.inDays / 365).floor().toString()) + ' سنة';
}

String kindLabel(String? kind) {
  switch (kind) {
    case 'ibtihal':
      return 'ابتهال';
    case 'adhan':
      return 'أذان';
    case 'tilawa':
    default:
      return 'تلاوة قرآن كريم';
  }
}

String kindIconLabel(String? kind) {
  switch (kind) {
    case 'ibtihal':
      return 'ابتهال • صوت';
    case 'adhan':
      return 'أذان • نداء';
    case 'tilawa':
    default:
      return 'تلاوة قرآن كريم';
  }
}
