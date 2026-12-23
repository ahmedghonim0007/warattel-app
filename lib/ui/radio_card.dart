import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'ic.dart';
import '../radio.dart';

/// كارت الإذاعة في الصفحة الرئيسية.
class RadioCard extends StatefulWidget {
  final Tok tok;
  const RadioCard({super.key, required this.tok});

  @override
  State<RadioCard> createState() => _RadioCardState();
}

class _RadioCardState extends State<RadioCard> with SingleTickerProviderStateMixin {
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    return ValueListenableBuilder<bool>(
      valueListenable: RadioStation.i.playing,
      builder: (context, playing, _) {
        if (playing) {
          if (!_spin.isAnimating) _spin.repeat();
        } else if (_spin.isAnimating) {
          _spin.stop();
        }
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.gold.withValues(alpha: 0.45), width: 1.2),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [const Color(0xFF0E2A22), const Color(0xFF07130F)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              _cluster(t, playing),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('إذاعة جمهورية مصر العربية',
                        style: wt(13.5, color: t.gold, w: FontWeight.w700, h: 1.35)),
                    const SizedBox(height: 4),
                    Text('بث مباشر للقرآن الكريم',
                        style: wt(10.5, color: t.muted, w: FontWeight.w500, h: 1.4)),
                    const SizedBox(height: 10),
                    _button(t, playing),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _button(Tok t, bool playing) {
    return ValueListenableBuilder<bool>(
      valueListenable: RadioStation.i.busy,
      builder: (context, busy, _) => GestureDetector(
        onTap: () => RadioStation.i.toggle(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: t.gold,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                const SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(strokeWidth: 1.8, color: Color(0xFF07130F)),
                )
              else
                playing ? _pauseBars() : Wic(Ics.play, size: 14, color: const Color(0xFF07130F)),
              const SizedBox(width: 6),
              Text(playing ? 'إيقاف' : 'تشغيل',
                  style: wt(11, color: const Color(0xFF07130F), w: FontWeight.w700, h: 1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pauseBars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 3, height: 11, color: const Color(0xFF07130F)),
        const SizedBox(width: 3),
        Container(width: 3, height: 11, color: const Color(0xFF07130F)),
      ],
    );
  }

  Widget _cluster(Tok t, bool playing) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: _disc(t, 30, 0.0, playing),
          ),
          Positioned(
            right: 4,
            top: 2,
            child: _disc(t, 26, 0.35, playing),
          ),
          Positioned(
            left: 6,
            bottom: 4,
            child: _disc(t, 22, 0.7, playing),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _quranDisc(t),
          ),
        ],
      ),
    );
  }

  Widget _disc(Tok t, double size, double phase, bool playing) {
    return AnimatedBuilder(
      animation: _spin,
      builder: (context, _) {
        final a = _spin.value * 2 * math.pi + phase * 2 * math.pi;
        return Transform.rotate(
          angle: a,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [Color(0xFF1E6B52), Color(0xFF0C3A2C), Color(0xFF1E6B52)],
              ),
              border: Border.all(color: t.gold.withValues(alpha: 0.5), width: 1),
            ),
            child: Center(
              child: Container(
                width: size * 0.18,
                height: size * 0.18,
                decoration: BoxDecoration(shape: BoxShape.circle, color: t.gold.withValues(alpha: 0.85)),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _quranDisc(Tok t) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0A1F18),
        border: Border.all(color: t.gold.withValues(alpha: 0.75), width: 1.4),
      ),
      child: Center(child: Wic(Ics.bookmark, size: 20, color: t.gold)),
    );
  }
}
