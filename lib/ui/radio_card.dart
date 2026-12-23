import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../radio.dart';

const Color _gold = Color(0xFFCBA35A);
const Color _goldDeep = Color(0xFFB8893C);
const Color _ink = Color(0xFF0E1114);

/// كارت الإذاعة — نسخة مطابقة لكارت تطبيق سكون.
class RadioCard extends StatefulWidget {
  final Tok tok;
  const RadioCard({super.key, required this.tok});

  @override
  State<RadioCard> createState() => _RadioCardState();
}

class _RadioCardState extends State<RadioCard> with TickerProviderStateMixin {
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _spin.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.72,
      child: ValueListenableBuilder<bool>(
        valueListenable: RadioStation.i.playing,
        builder: (context, playing, _) {
          if (playing) {
            if (!_spin.isAnimating) _spin.repeat();
            if (!_wave.isAnimating) _wave.repeat();
          } else {
            if (_spin.isAnimating) _spin.stop();
            if (_wave.isAnimating) _wave.stop();
          }
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _gold.withValues(alpha: 0.34), width: 1.2),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1B1E21), Color(0xFF191C1F), Color(0xFF101418)],
                stops: [0, 0.55, 1],
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: -24,
                  top: -30,
                  child: Opacity(
                    opacity: 0.42,
                    child: Image.asset('assets/radio/ornament.png', width: 120, height: 120),
                  ),
                ),
                Positioned(
                  left: -26,
                  bottom: -34,
                  child: Opacity(
                    opacity: 0.36,
                    child: Transform.rotate(
                      angle: math.pi,
                      child: Image.asset('assets/radio/ornament.png', width: 118, height: 118),
                    ),
                  ),
                ),
                Positioned(left: 16, top: 12, child: _header()),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 52, 14, 52),
                    child: Row(
                      children: [
                        Expanded(flex: 10, child: _titles()),
                        const SizedBox(width: 6),
                        Expanded(flex: 10, child: _medallion(playing)),
                      ],
                    ),
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 9, child: Center(child: _playButton(playing))),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('إذاعة القرآن الكريم',
                style: const TextStyle(
                    fontFamily: 'Tajawal', fontSize: 13.5, color: _gold, fontWeight: FontWeight.w700, height: 1.3)),
            const SizedBox(width: 5),
            const Icon(Icons.settings_input_antenna, size: 12, color: _gold),
          ],
        ),
        const SizedBox(height: 1),
        Text('بث مباشر',
            style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 10.5,
                color: const Color(0xFFD8D2C6).withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
                height: 1.3)),
      ],
    );
  }

  Widget _titles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Text('إذاعة القرآن الكريم من القاهرة',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                  fontFamily: 'Tajawal', fontSize: 13.5, color: _gold, fontWeight: FontWeight.w700, height: 1.3)),
        ),
        SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Text('إذاعة جمهورية مصر العربية',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                  fontFamily: 'Tajawal', fontSize: 11.5, color: _gold, fontWeight: FontWeight.w700, height: 1.3)),
        ),
        SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Text('بث حي ومباشر على مدار الساعة',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                  fontFamily: 'Tajawal', fontSize: 10, color: Color(0xFFBFB7A8), fontWeight: FontWeight.w500, height: 1.3)),
        ),
      ],
    );
  }

  Widget _medallion(bool playing) {
    return LayoutBuilder(
      builder: (context, c) {
        final d = math.min(c.maxWidth * 0.86, c.maxHeight);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _waves(playing, false),
            SizedBox(
              width: d,
              height: d,
              child: AnimatedBuilder(
                animation: _spin,
                builder: (context, child) => Transform.rotate(angle: _spin.value * 2 * math.pi, child: child),
                child: Image.asset('assets/radio/medallion.png', fit: BoxFit.contain),
              ),
            ),
            _waves(playing, true),
          ],
        );
      },
    );
  }

  Widget _waves(bool playing, bool flip) {
    const heights = [0.34, 0.62, 0.9, 0.55, 0.78, 0.4];
    return AnimatedBuilder(
      animation: _wave,
      builder: (context, _) {
        return SizedBox(
          width: 17,
          height: 84,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(heights.length, (i) {
              final phase = (_wave.value + i * 0.16 + (flip ? 0.5 : 0)) % 1.0;
              final k = playing ? 0.55 + 0.45 * math.sin(phase * 2 * math.pi) : heights[i];
              final hgt = 56 * heights[i] * (0.6 + 0.4 * k.abs());
              return Container(
                width: 1.9,
                height: hgt,
                decoration: BoxDecoration(color: _gold.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(1)),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _playButton(bool playing) {
    return ValueListenableBuilder<bool>(
      valueListenable: RadioStation.i.busy,
      builder: (context, busy, _) => GestureDetector(
        onTap: () => RadioStation.i.toggle(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _gold.withValues(alpha: 0.55), width: 1.2),
            gradient: const RadialGradient(colors: [Color(0xFFD9B476), _goldDeep]),
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _ink))
                : playing
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 3.2, height: 14, color: _ink),
                        const SizedBox(width: 3.4),
                        Container(width: 3.2, height: 14, color: _ink),
                      ])
                    : const Icon(Icons.play_arrow_rounded, size: 26, color: _ink),
          ),
        ),
      ),
    );
  }
}
