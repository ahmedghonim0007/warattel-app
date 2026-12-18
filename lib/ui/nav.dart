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
  const WNav({
    super.key,
    required this.tok,
    required this.index,
    required this.onAdd,
    required this.onTap,
    this.addOpen = false,
    this.avatarUrl,
    this.solid = false,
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
          _item(0, 'فيديوهات', const _IcoOrAvatar(ico: Ics.reels)),
          _item(1, 'المواهب', const _IcoOrAvatar(ico: Ics.person)),
          _add(),
          _item(3, 'الإشعارات', const _IcoOrAvatar(ico: Ics.bell)),
          _item(4, 'حسابي', const _IcoOrAvatar(avatar: true)),
        ],
      ),
    );
  }

  Widget _item(int i, String label, _IcoOrAvatar art) {
    final on = index == i;
    final color = on ? tok.green : tok.dim;
    final avatar = art.avatar ? _avatar(on) : Wic(art.ico!, size: 23, color: color);
    return GestureDetector(
      onTap: () => onTap(i),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 23, child: Center(child: avatar)),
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
