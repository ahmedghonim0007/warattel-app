import 'dart:convert';

/// إطار حساب بيتحمّل من البيانات (assets/store/frames.json) — مش كود.
/// إضافة إطار = سطر في الملف + صورته، من غير أي تعديل في الشاشة.
class FrameSpec {
  final String id;
  final int number;
  final int price;
  final String tier;
  final String image;

  static final Map<String, FrameSpec> byId = <String, FrameSpec>{};

  const FrameSpec({
    required this.id,
    required this.number,
    required this.price,
    required this.tier,
    required this.image,
  });

  factory FrameSpec.fromJson(Map<String, dynamic> j) => FrameSpec(
        id: (j['id'] ?? '').toString(),
        number: (j['number'] as num?)?.toInt() ?? 0,
        price: (j['price'] as num?)?.toInt() ?? 0,
        tier: (j['tier'] ?? '').toString(),
        image: (j['image'] ?? '').toString(),
      );

  static List<FrameSpec> parse(String raw) {
    final m = jsonDecode(raw) as Map<String, dynamic>;
    final list = (m['frames'] as List?) ?? const [];
    final list2 = list
        .map((e) => FrameSpec.fromJson((e as Map).cast<String, dynamic>()))
        .where((f) => f.id.isNotEmpty && f.image.isNotEmpty)
        .toList();
    byId.clear();
    for (final f in list2) {
      byId[f.id] = f;
    }
    return list2;
  }
}
