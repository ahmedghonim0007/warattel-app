import 'package:flutter/material.dart';

import '../api.dart';
import '../design/tokens.dart';
import 'ic.dart';

/// الشريط السفلي — فيديوهات · استكشف · + · الإشعارات · حسابي
class WNav extends StatelessWidget {
  final Tok tok;
  final int index;
  final bool addOpen;
  final VoidCallback onAdd;
  final ValueChanged<int> onTap;
  final String? avatarUrl;
  final bool solid;
  final int badge;
  const WNav({
    super.key,
    required this.tok,
    required this.index,
    required this.onAdd,
    required this.onTap,
    this.addOpen = false,
    this.avatarUrl,
    this.solid = false,
    this.badge = 0,
  });

  static const double height = 72;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.only(top: 9, left: 8, right: 8),
      decoration: BoxDecoration(
        gradient: solid
            ? null
            : LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                stops: const [0.55, 1],
                colors: [tok.bg.withValues(alpha: 0.98), tok.bg.withValues(alpha: 0.86)],
              ),
        color: solid ? tok.bg : null,
        border: Border(top: BorderSide(color: tok.hair, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item(0, 'الرئيسية', const _IcoOrAvatar(ico: Ics.compass)),
          _item(1, 'ريلز', const _IcoOrAvatar(ico: Ics.reels)),
          _add(),
          _item(3, 'المواهب', const _IcoOrAvatar(ico: Ics.person)),
          _item(4, 'الإشعارات', const _IcoOrAvatar(ico: Ics.bell), badge: badge),
          _item(5, 'حسابي', const _IcoOrAvatar(avatar: true)),
        ],
      ),
    );
  }

  Widget _item(int i, String label, _IcoOrAvatar art, {int badge = 0}) {
    final on = index == i;
    final color = on ? tok.green : tok.dim;
    final avatar = art.avatar ? _avatar(on) : Wic(art.ico!, size: 23, color: color);
    return GestureDetector(
      onTap: () => onTap(i),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 50,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 23,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(child: avatar),
                  if (badge > 0)
                    Positioned(
                      top: -3,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        constraints: const BoxConstraints(minWidth: 15),
                        decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(9)),
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700, height: 1.3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: wt(9, color: color, w: FontWeight.w500, h: 1).copyWith(height: 1),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(bool on) {
    final a = (avatarUrl ?? '').trim();
    final url = a.isEmpty ? '' : (a.startsWith('http') ? a : kBase + a);
    if (url.isEmpty) {
      return Container(
        width: 23,
        height: 23,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: on ? Border.all(color: tok.green, width: 1.5) : null,
        ),
        child: Center(child: Wic(Ics.person, size: 16, color: on ? tok.green : tok.dim, stroke: 1.7)),
      );
    }
    final img = Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Wic(Ics.person, size: 16, color: on ? tok.green : tok.dim)));
    return Container(
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: on ? Border.all(color: tok.green, width: 1.5) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Opacity(opacity: on ? 1 : 0.8, child: img),
    );
  }

  Widget _add() {
    return SizedBox(
      width: 56,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 1),
          GestureDetector(
            onTap: onAdd,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              height: 31,
              decoration: BoxDecoration(
                color: tok.green,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(color: tok.green.withValues(alpha: 0.30), blurRadius: 16, offset: const Offset(0, 5)),
                ],
              ),
              child: Transform.rotate(
                angle: addOpen ? 0.7853981634 : 0,
                child: const Center(child: Wic(Ics.plus, size: 20, color: Color(0xFF04150F), stroke: 2.2)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IcoOrAvatar {
  final Ico? ico;
  final bool avatar;
  const _IcoOrAvatar({this.ico, this.avatar = false});
}
