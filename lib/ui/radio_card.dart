import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../radio.dart';

/// كارت الإذاعة — نسخة مطابقة لشكل كارت سكون، بألوان ثيم التطبيق.
class RadioCard extends StatefulWidget {
  final Tok tok;
  /// خلفية الكارت (صورة الثيم) — لو مش موجودة بنستخدم خلفية مسجد افتراضية.
  final String? bgImage;
  const RadioCard({super.key, required this.tok, this.bgImage});

  @override
  State<RadioCard> createState() => _RadioCardState();
}

class _RadioCardState extends State<RadioCard> with TickerProviderStateMixin {
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  Color get _accent => widget.tok.green;
  Color get _base => widget.tok.surface;

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    final accent = _accent;
    return AspectRatio(
      aspectRatio: 1.62,
      child: ValueListenableBuilder<bool>(
        valueListenable: RadioStation.i.playing,
        builder: (context, playing, _) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accent.withValues(alpha: 0.22), width: 1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(Colors.white.withValues(alpha: 0.055), Color.lerp(_base, accent, 0.05)!),
                  _base,
                  Color.lerp(t.bg, Colors.black, 0.22)!,
                ],
                stops: const [0, 0.52, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 0.9),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        widget.bgImage ?? 'assets/radio/card_bg.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                            colors: [
                              t.bg.withValues(alpha: 0.94),
                              t.bg.withValues(alpha: 0.80),
                              t.bg.withValues(alpha: 0.55),
                            ],
                            stops: const [0, 0.45, 1],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -18,
                      top: -22,
                      child: Opacity(
                        opacity: 0.20,
                        child: Image.asset('assets/radio/ornament.png', width: 96, height: 96),
                      ),
                    ),
                    Positioned(
                      left: -20,
                      bottom: -26,
                      child: Opacity(
                        opacity: 0.18,
                        child: Transform.rotate(
                          angle: math.pi,
                          child: Image.asset('assets/radio/ornament.png', width: 92, height: 92),
                        ),
                      ),
                    ),
                    Positioned(right: 16, top: 12, child: _header(accent, t)),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 58, 14, 60),
                        child: Row(
                          children: [
                            Expanded(flex: 11, child: _titles(accent, t)),
                            const SizedBox(width: 8),
                            Expanded(flex: 10, child: _medallion(playing, accent)),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 10,
                      child: Center(
                        child: ValueListenableBuilder<String?>(
                          valueListenable: RadioStation.i.error,
                          builder: (context, err, _) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _playButton(playing, accent),
                              if (err != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(
                                    err,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: accent.withValues(alpha: 0.85),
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
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(Color accent, Tok t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.settings_input_antenna, size: 9.5, color: accent.withValues(alpha: 0.9)),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'إذاعة القرآن الكريم',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 15,
                color: accent,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            Text(
              'بث مباشر',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 10,
                color: t.muted,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _titles(Color accent, Tok t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line('إذاعة القرآن الكريم من القاهرة', 15.5, accent, FontWeight.w700),
        const SizedBox(height: 5),
        _line('إذاعة جمهورية مصر العربية', 12.5, accent.withValues(alpha: 0.88), FontWeight.w600),
        const SizedBox(height: 3),
        _line('بث حي ومباشر على مدار الساعة', 10.5, t.muted, FontWeight.w500),
      ],
    );
  }

  Widget _line(String text, double size, Color color, FontWeight weight) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: size,
          color: color,
          fontWeight: weight,
          height: 1.25,
        ),
      ),
    );
  }

  Widget _medallion(bool playing, Color accent) {
    return LayoutBuilder(
      builder: (context, c) {
        final d = math.min(c.maxWidth * 0.86, c.maxHeight);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _waves(playing, accent, false),
            const SizedBox(width: 4),
            SizedBox(
              width: d,
              height: d,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: d * 0.98,
                    height: d * 0.98,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.4),
                      boxShadow: [
                        BoxShadow(color: accent.withValues(alpha: 0.16), blurRadius: 14, spreadRadius: 1),
                      ],
                    ),
                  ),
                  Image.asset('assets/radio/medallion.png', width: d * 0.86, height: d * 0.86, fit: BoxFit.contain),
                ],
              ),
            ),
            const SizedBox(width: 4),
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
          width: 11,
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(heights.length, (i) {
              final phase = (_wave.value + i * 0.16 + (flip ? 0.5 : 0)) % 1.0;
              final amp = playing
                  ? 0.5 + 0.5 * math.sin(phase * 2 * math.pi)
                  : 0.45 + 0.12 * math.sin(phase * 2 * math.pi);
              final hgt = 44 * heights[i] * (0.55 + 0.45 * amp.abs());
              return Container(
                width: 1.7,
                height: hgt,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: playing ? 0.85 : 0.55),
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
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 1),
          ),
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(accent, Colors.white, 0.18)!, accent],
                ),
                boxShadow: [
                  BoxShadow(color: accent.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: Center(
                child: busy
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10130F)),
                      )
                    : playing
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(width: 3, height: 13, child: ColoredBox(color: Color(0xFF10130F))),
                              SizedBox(width: 3),
                              SizedBox(width: 3, height: 13, child: ColoredBox(color: Color(0xFF10130F))),
                            ],
                          )
                        : const Icon(Icons.play_arrow_rounded, size: 23, color: Color(0xFF10130F)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
