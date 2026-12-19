import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../features.dart';
import 'ic.dart';

/// شيت "أضف إلى ورتّل" اللي بيفتح من زرار النص.
class AddSheet extends StatelessWidget {
  final Tok tok;
  final VoidCallback onCamera;
  final VoidCallback? onLive;
  final VoidCallback onGallery;
  final VoidCallback onClose;
  const AddSheet({
    super.key,
    required this.tok,
    required this.onCamera,
    this.onLive,
    required this.onGallery,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: tok.line2, width: 1)),
        boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 40, offset: Offset(0, -18))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: tok.dim.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('أضف إلى ورتّل', style: wt(16, color: tok.text, w: FontWeight.w600, h: 1.2)),
              const Spacer(),
              GestureDetector(
                onTap: onClose,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: tok.surface2, shape: BoxShape.circle),
                  child: Center(child: Wic(Ics.close, size: 14, color: tok.muted, stroke: 2.0)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _row(Ics.camera, 'تصوير فيديو', onCamera),
          const SizedBox(height: 9),
          _row(Ics.gallery, 'رفع من المعرض', onGallery),
          if (kLiveEnabled && onLive != null) ...[
            const SizedBox(height: 9),
            _row(Ics.play, 'بث مباشر', onLive!),
          ],
        ],
      ),
    );
  }

  Widget _row(Ico ico, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: tok.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tok.hair),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tok.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(child: Wic(ico, size: 21, color: tok.green)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(label, style: wt(14, color: tok.text, w: FontWeight.w600, h: 1.2)),
            ),
          ],
        ),
      ),
    );
  }
}

/// تمويه خفيف للي تحت الشيت (بدل blur الحقيقي اللي بيكلّف على الأجهزة الضعيفة).
class SheetScrim extends StatelessWidget {
  const SheetScrim({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        color: Colors.black.withValues(alpha: 0.35),
        child: BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5), child: const SizedBox.expand()),
      ),
    );
  }
}
