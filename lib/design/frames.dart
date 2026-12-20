import 'package:flutter/material.dart';

/// إطار صورة شخصية — بيتشرى من المتجر وبيتطبق على الصورة في البروفايل.
class AvatarFrame {
  final String id;
  final String name;
  final List<Color> colors;
  const AvatarFrame(this.id, this.name, this.colors);
}

/// الإطارات المعروضة في المتجر.
const List<AvatarFrame> kFrames = [
  AvatarFrame('gold', 'ذهبي', [Color(0xFFEBCB86), Color(0xFF8A6B2E)]),
  AvatarFrame('emerald', 'زمردي', [Color(0xFF17C08A), Color(0xFF0B5C43)]),
  AvatarFrame('ornament', 'زخرفة', [Color(0xFFDFBC7A), Color(0xFF17C08A), Color(0xFFDFBC7A)]),
  AvatarFrame('ink', 'حِبْر', [Color(0xFFF3F6F4), Color(0xFF65766D)]),
];

AvatarFrame? frameOf(String id) {
  for (final f in kFrames) {
    if (f.id == id) return f;
  }
  return null;
}

/// بيلف الصورة بإطار. لو مفيش إطار بيرجع الصورة زي ما هي.
Widget framedAvatar({required String frameId, required double size, required Widget child}) {
  final f = frameOf(frameId);
  if (f == null) {
    return SizedBox(width: size, height: size, child: ClipOval(child: child));
  }
  final pad = size * 0.04 + 2;
  return Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(pad),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: f.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: [BoxShadow(color: f.colors.first.withValues(alpha: 0.30), blurRadius: 14)],
    ),
    child: ClipOval(child: child),
  );
}
