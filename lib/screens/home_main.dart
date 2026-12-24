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
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.05,
              child: Center(
                child: Image.asset('assets/radio/ornament.png', width: 330, height: 330),
              ),
            ),
          ),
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
              RadioCard(tok: t),
              const Spacer(flex: 3),
            ],
          ),
            ),
          ),
        ],
      ),
    );
  }
}
