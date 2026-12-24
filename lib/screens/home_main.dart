import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../ui/radio_card.dart';

/// الصفحة الرئيسية — الإذاعة بس، بهوية مختلفة عن الريلز.
class HomeMain extends StatelessWidget {
  final AppState app;
  final Tok tok;
  final ValueChanged<int> onGo;
  final VoidCallback onSearch;
  const HomeMain({
    super.key,
    required this.app,
    required this.tok,
    required this.onGo,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final t = tok;
    final base = Color.lerp(t.bg, const Color(0xFF0B100E), 0.72)!;
    final bottom = Color.lerp(t.bg, const Color(0xFF060908), 0.88)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, bottom],
        ),
      ),
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ورتّل', style: wt(20, color: t.gold, w: FontWeight.w700, h: 1.15)),
                  Text('مواهب صوتية', style: wt(9.5, color: t.muted, w: FontWeight.w500, h: 1.3)),
                ],
              ),
              const Spacer(flex: 2),
              Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: RadioCard(tok: t, bgImage: app.storeBgImage.isEmpty ? null : app.storeBgImage),
                  ),
                  _ramadanBadge(t),
                ],
              ),
              const Spacer(flex: 3),
            ],
          ),
            ),
          ),
        ],
      ),
    );
  }

  /// دايرة عد تنازلي لرمضان — بتتحسب من التاريخ كل مرة.
  Widget _ramadanBadge(Tok t) {
    final now = DateTime.now();
    var target = DateTime(now.year, 2, 8);
    if (!target.isAfter(now)) target = DateTime(now.year + 1, 2, 8);
    final days = target.difference(DateTime(now.year, now.month, now.day)).inDays;
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: t.bg.withValues(alpha: 0.92),
        border: Border.all(color: t.green.withValues(alpha: 0.55), width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('رمضان', style: wt(9, color: t.muted, w: FontWeight.w600, h: 1.1)),
          const SizedBox(height: 2),
          Text('$days', style: wt(17, color: t.green, w: FontWeight.w700, h: 1.0)),
          Text('يوم', style: wt(8, color: t.muted, w: FontWeight.w500, h: 1.1)),
        ],
      ),
    );
  }
}
