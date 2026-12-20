import 'dart:convert';

import 'package:flutter/material.dart';

import 'tokens.dart';

/// ثيم بيتحمّل من البيانات (assets/store/themes.json) — مش كود.
/// عشان إضافة ثيم جديد تبقى سطر في الملف + صورته، من غير أي كود جديد.
class ThemeSpec {
  final String id;
  final String name;
  final String desc;
  final bool dark;
  final Tok tok;

  /// خلفية الشاشات (صورة في assets) — اختياري.
  final String? bgImage;

  /// زخرفة فوق الشاشة — اختياري.
  final String? ornament;

  /// نسبة تغميق الخلفية فوق الصورة (0-1) عشان الكلام يفضل مقروء.
  final double scrim;
  /// قوة تنعيم صورة الخلفية (0 = من غير تنعيم).
  final double blur;

  /// هوامش المحتوى كنسبة من عرض/طول الشاشة [يسار, أعلى, يمين, أسفل]
  /// عشان المحتوى يفضل جوه إطار الخلفية (زي قوس الثيم الافتراضي).
  final List<double> insetFrac;

  /// حجاب ناعم فوق الصورة (تدرّج) بدل تغميق الشاشة بمستطيل مصمت.
  final bool veil;

  /// اسم الموهبة جوه قبة جامع في البروفايل.
  final bool dome;

  const ThemeSpec({
    required this.id,
    required this.name,
    required this.desc,
    required this.dark,
    required this.tok,
    this.bgImage,
    this.ornament,
    this.scrim = 0.62,
    this.blur = 28,
    this.insetFrac = const [0, 0, 0, 0],
    this.veil = false,
    this.dome = false,
  });

  factory ThemeSpec.fromJson(Map<String, dynamic> j) {
    final c = (j['colors'] as Map?)?.cast<String, dynamic>() ?? const {};
    Color col(String key, String fallback) => _hex((c[key] ?? fallback).toString());
    final dark = j['dark'] == true;
    final assets = (j['assets'] as Map?)?.cast<String, dynamic>() ?? const {};
    final bg = (assets['bgImage'] ?? '').toString();
    final orn = (assets['ornament'] ?? '').toString();
    final scrim = ((j['scrim'] as num?) ?? 0.62).toDouble().clamp(0.0, 1.0);
    final blur = ((j['blur'] as num?) ?? 28).toDouble().clamp(0.0, 60.0);
    final ins = (j['insets'] as Map?)?.cast<String, dynamic>() ?? const {};
    double frac(String k) => ((ins[k] as num?) ?? 0).toDouble().clamp(0.0, 0.3);
    final insetFrac = [frac('l'), frac('t'), frac('r'), frac('b')];
    return ThemeSpec(
      id: (j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      desc: (j['desc'] ?? '').toString(),
      dark: dark,
      bgImage: bg.isEmpty ? null : bg,
      ornament: orn.isEmpty ? null : orn,
      scrim: scrim,
      blur: blur,
      insetFrac: insetFrac,
      veil: j['veil'] == true,
      dome: j['dome'] == true,
      tok: Tok(
        isDark: dark,
        bg: bg.isEmpty
            ? col('bg', dark ? '#070A09' : '#FFFFFF')
            : col('bg', dark ? '#070A09' : '#FFFFFF').withValues(alpha: scrim),
        surface: col('surface', dark ? '#0E1411' : '#F6F7F6'),
        surface2: col('surface2', dark ? '#141C18' : '#EFF2F0'),
        text: col('text', dark ? '#F3F6F4' : '#0B1210'),
        muted: col('muted', dark ? '#8E9F96' : '#6E7C76'),
        hair: col('hair', dark ? '#13FFFFFF' : '#E6EAE8'),
        line2: col('line2', dark ? '#1FFFFFFF' : '#DDE3E0'),
        dim: col('dim', dark ? '#65766D' : '#8D9A94'),
        green: col('accent', dark ? '#17C08A' : '#12A576'),
        greenSoft: col('accentSoft', dark ? '#2117C08A' : '#E3F5EE'),
        gold: col('gold', dark ? '#DFBC7A' : '#B18B3F'),
        goldSoft: col('goldSoft', dark ? '#1FDFBC7A' : '#F6EEDC'),
        danger: col('danger', '#E06C6C'),
        cover: col('cover', dark ? '#0C1712' : '#EDE7DA'),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'desc': desc,
        'dark': dark,
        'colors': {
          'bg': _str(tok.bg),
          'surface': _str(tok.surface),
          'surface2': _str(tok.surface2),
          'text': _str(tok.text),
          'muted': _str(tok.muted),
          'hair': _str(tok.hair),
          'line2': _str(tok.line2),
          'dim': _str(tok.dim),
          'accent': _str(tok.green),
          'accentSoft': _str(tok.greenSoft),
          'gold': _str(tok.gold),
          'goldSoft': _str(tok.goldSoft),
          'danger': _str(tok.danger),
          'cover': _str(tok.cover),
        },
        'scrim': scrim,
        'veil': veil,
        'dome': dome,
        'insets': {'l': insetFrac[0], 't': insetFrac[1], 'r': insetFrac[2], 'b': insetFrac[3]},
        'assets': {'bgImage': bgImage, 'ornament': ornament},
      };
}

Color _hex(String v) {
  var s = v.trim().replaceAll('#', '');
  if (s.length == 6) s = 'FF$s';
  if (s.length != 8) return const Color(0xFF000000);
  return Color(int.parse(s, radix: 16));
}

String _str(Color c) {
  final v = c.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0');
  return '#$v';
}

/// بيفك ملف الثيمات. أي ثيم ناقص بيانات بيرجع بقيم افتراضية بدل ما يوقع التطبيق.
List<ThemeSpec> parseThemes(String source) {
  final root = json.decode(source);
  final list = root is Map ? root['themes'] : root;
  if (list is! List) return const [];
  final out = <ThemeSpec>[];
  for (final item in list) {
    if (item is Map) {
      final spec = ThemeSpec.fromJson(item.cast<String, dynamic>());
      if (spec.id.isNotEmpty) out.add(spec);
    }
  }
  return out;
}
