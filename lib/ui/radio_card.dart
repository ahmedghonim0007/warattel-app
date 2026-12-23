import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../radio.dart';

/// كارت الإذاعة — نسخة مطابقة لكارت تطبيق سكون، وألوانه تتبع ثيم التطبيق.
class RadioCard extends StatefulWidget {
  final Tok tok;
  const RadioCard({super.key, required this.tok});

  @override
  State<RadioCard> createState() => _RadioCardState();
}

class _RadioCardState extends State<RadioCard> with TickerProviderStateMixin {
  late final AnimationController _core =
      AnimationController(vsync: this, duration: const Duration(seconds: 22))..repeat();
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  late final AnimationController _disc =
      AnimationController(vsync: this, duration: const Duration(seconds: 11))..repeat();
  late final AnimationController _orn1 =
      AnimationController(vsync: this, duration: const Duration(seconds: 46))..repeat();
  late final AnimationController _glow =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);

  @override
  void dispose() {
    _core.dispose();
    _disc.dispose();
    _orn1.dispose();
    _wave.dispose();
    _glow.dispose();
    super.dispose();
  }

  Color get _accent => widget.tok.gold;
  Color get _base => Color.lerp(widget.tok.bg, widget.tok.surface, 0.45)!;

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    final accent = _accent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: AspectRatio(
        aspectRatio: 2.05,
        child: ValueListenableBuilder<bool>(
          valueListenable: RadioStation.i.playing,
          builder: (context, playing, _) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withValues(alpha: 0.30), width: 1.1),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(_base, accent, 0.06)!,
                    _base,
                    Color.lerp(t.bg, Colors.black, 0.25)!,
                  ],
                  stops: const [0, 0.55, 1],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    top: -26,
                    child: Opacity(
                      opacity: 0.30,
                      child: AnimatedBuilder(
                        animation: _orn1,
                        builder: (context, child) => Transform.rotate(
                          angle: _orn1.value * 2 * math.pi,
                          child: child,
                        ),
                        child: Image.asset('assets/radio/ornament.png', width: 104, height: 104),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -22,
                    bottom: -30,
                    child: Opacity(
                      opacity: 0.26,
                      child: AnimatedBuilder(
                        animation: _orn1,
                        builder: (context, child) => Transform.rotate(
                          angle: math.pi - _orn1.value * 2 * math.pi,
                          child: child,
                        ),
                        child: Image.asset('assets/radio/ornament.png', width: 100, height: 100),
                      ),
                    ),
                  ),
                  Positioned(left: 14, top: 10, child: _header(accent)),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 46, 12, 46),
                      child: Row(
                        children: [
                          Expanded(flex: 10, child: _titles(accent)),
                          const SizedBox(width: 6),
                          Expanded(flex: 10, child: _medallion(playing, accent)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 7,
                    child: Center(
                      child: ValueListenableBuilder<String?>(
                        valueListenable: RadioStation.i.error,
                        builder: (context, err, _) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _playButton(playing, accent),
                            if (err != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  err,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    color: accent.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(Color accent) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.settings_input_antenna, size: 9.5, color: accent),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('إذاعة القرآن الكريم',
                style: TextStyle(
                    fontFamily: 'Tajawal', fontSize: 12.5, color: accent, fontWeight: FontWeight.w700, height: 1.25)),
            Text('بث مباشر',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 9.5,
                    color: Color.lerp(accent, Colors.white, 0.55),
                    fontWeight: FontWeight.w500,
                    height: 1.25)),
          ],
        ),
      ],
    );
  }

  Widget _titles(Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line('إذاعة القرآن الكريم من القاهرة', 13, accent, FontWeight.w700),
        const SizedBox(height: 3),
        _line('إذاعة جمهورية مصر العربية', 11, accent, FontWeight.w700),
        const SizedBox(height: 2),
        _line('بث حي ومباشر على مدار الساعة', 9.5, Color.lerp(accent, Colors.white, 0.5)!, FontWeight.w500),
      ],
    );
  }

  Widget _line(String text, double size, Color color, FontWeight weight) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(fontFamily: 'Tajawal', fontSize: size, color: color, fontWeight: weight, height: 1.25)),
    );
  }

  Widget _medallion(bool playing, Color accent) {
    return LayoutBuilder(
      builder: (context, c) {
        final d = math.min(c.maxWidth * 0.78, c.maxHeight);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _waves(playing, accent, false),
            const SizedBox(width: 3),
            SizedBox(
              width: d,
              height: d,
              child: AnimatedBuilder(
                animation: Listenable.merge([_core, _disc, _glow]),
                builder: (context, child) {
                  final g = 0.55 + 0.45 * _glow.value;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.18 + 0.16 * g),
                              blurRadius: 22 + 10 * g,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      Transform.rotate(
                        angle: _core.value * 2 * math.pi,
                        child: Image.asset('assets/radio/medallion.png',
                            width: d, height: d, fit: BoxFit.contain),
                      ),
                      Transform.rotate(
                        angle: -_disc.value * 2 * math.pi,
                        child: Image.asset('assets/radio/medallion_core.png',
                            width: d * 0.66, height: d * 0.66),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 3),
            _waves(playing, accent, true),
          ],
        );
      },
    );
  }

  Widget _waves(bool playing, Color accent, bool flip) {
    const heights = [0.34, 0.62, 0.9, 0.55, 0.78, 0.4];
    return AnimatedBuilder(
      animation: _wave,
      builder: (context, _) {
        return SizedBox(
          width: 13,
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(heights.length, (i) {
              final phase = (_wave.value + i * 0.16 + (flip ? 0.5 : 0)) % 1.0;
              final amp = playing ? 0.5 + 0.5 * math.sin(phase * 2 * math.pi) : 0.45 + 0.12 * math.sin(phase * 2 * math.pi);
              final hgt = 50 * heights[i] * (0.55 + 0.45 * amp.abs());
              return Container(
                width: 1.8,
                height: hgt,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: playing ? 0.9 : 0.6),
                  borderRadius: BorderRadius.circular(1),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _playButton(bool playing, Color accent) {
    return ValueListenableBuilder<bool>(
      valueListenable: RadioStation.i.busy,
      builder: (context, busy, _) => GestureDetector(
        onTap: () => RadioStation.i.toggle(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.5), width: 1.1),
            gradient: RadialGradient(colors: [Color.lerp(accent, Colors.white, 0.25)!, accent]),
          ),
          child: Center(
            child: busy
                ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10130F)))
                : playing
                    ? Row(mainAxisSize: MainAxisSize.min, children: const [
                        SizedBox(width: 3, height: 13, child: ColoredBox(color: Color(0xFF10130F))),
                        SizedBox(width: 3),
                        SizedBox(width: 3, height: 13, child: ColoredBox(color: Color(0xFF10130F))),
                      ])
                    : const Icon(Icons.play_arrow_rounded, size: 24, color: Color(0xFF10130F)),
          ),
        ),
      ),
    );
  }
}
