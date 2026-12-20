import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/frames.dart';
import '../design/store_themes.dart';
import '../design/icons.dart';
import '../design/tokens.dart';
import '../store.dart';

/// المتجر — أقسام: الكل / الإطارات / الثيمات. المعاينة بالتصميم الحقيقي للتطبيق.
class StoreScreen extends StatefulWidget {
  final AppState app;
  final String initialTab;
  const StoreScreen({super.key, required this.app, this.initialTab = 'all'});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  late String tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final tok = widget.app.tokForPlatform(Theme.of(context).brightness);
    final showThemes = tab == 'all' || tab == 'themes';
    final showFrames = tab == 'all' || tab == 'frames';
    return Scaffold(
      backgroundColor: tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            _header(tok),
            _tabs(tok),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(0, 14, 0, 24),
                children: [
                  if (showThemes) ...[
                    _sectionTitle(tok, 'الثيمات'),
                    const SizedBox(height: 10),
                    _themeRow(tok),
                    const SizedBox(height: 24),
                  ],
                  if (showFrames) ...[
                    _sectionTitle(tok, 'الإطارات'),
                    const SizedBox(height: 10),
                    _frameRow(tok),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'المعاينة بتشتغل على طول — الدفع بيتوصل بعدين',
                      style: wt(10.5, color: tok.dim),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(Tok tok) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
          ),
          const Spacer(),
          Text('المتجر', style: wt(13, color: tok.text, w: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _tabs(Tok tok) {
    const items = [('all', 'الكل'), ('frames', 'الإطارات'), ('themes', 'الثيمات')];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final on = tab == items[i].$1;
          return GestureDetector(
            onTap: () => setState(() => tab = items[i].$1),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: on ? tok.green : tok.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: on ? tok.green : tok.hair),
              ),
              child: Center(
                child: Text(items[i].$2, style: wt(12, color: on ? const Color(0xFF04150F) : tok.muted, w: FontWeight.w600)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(Tok tok, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Spacer(),
          Text(text, style: wt(12, color: tok.text, w: FontWeight.w700)),
          const SizedBox(width: 8),
          Container(width: 3, height: 12, decoration: BoxDecoration(color: tok.gold, borderRadius: BorderRadius.circular(2))),
        ],
      ),
    );
  }

  Widget _themeRow(Tok tok) {
    if (kStoreThemes.isEmpty) {
      return _emptyShelf(tok, 'الثيمات هتتنزل هنا', 'أي تصميم يوصلك بيتحط هنا نسخة طبق الأصل.');
    }
    return SizedBox(
      height: 286,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: kStoreThemes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final st = kStoreThemes[i];
          final tk = st.tok;
          final active = widget.app.storeThemeId == st.id;
          return SizedBox(
            width: 138,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => _openPreview(st),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 196,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: active ? tk.green : tok.hair),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: themeStage(tk),
                  ),
                ),
                const SizedBox(height: 8),
                Text(st.name, style: wt(12.5, color: tok.text, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(st.desc, style: wt(10, color: tok.muted)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _applyTheme(st),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: active ? tk.greenSoft : tok.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: active ? tk.green : tok.hair),
                    ),
                    child: Center(
                      child: Text(
                        active ? 'متطبق' : 'استخدام',
                        style: wt(11.5, color: active ? tk.green : tok.text, w: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyShelf(Tok tok, String title, String sub) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      decoration: BoxDecoration(color: tok.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: tok.hair)),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: tok.greenSoft, shape: BoxShape.circle, border: Border.all(color: tok.green.withValues(alpha: 0.35))),
            child: Center(child: WIcon(WGlyph.gift, size: 22, color: tok.green, stroke: 1.6)),
          ),
          const SizedBox(height: 12),
          Text(title, style: wt(12.5, color: tok.text, w: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(sub, textAlign: TextAlign.center, style: wt(11, color: tok.muted, h: 1.6)),
        ],
      ),
    );
  }

  Widget _frameRow(Tok tok) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: kFrames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final f = kFrames[i];
          final active = widget.app.frame == f.id;
          return SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => _applyFrame(f),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 104,
                    decoration: BoxDecoration(
                      color: tok.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: active ? tok.green : tok.hair),
                    ),
                    child: Center(
                      child: framedAvatar(
                        frameId: f.id,
                        size: 74,
                        child: Container(
                          color: tok.surface2,
                          child: Center(child: WIcon(WGlyph.person, size: 28, color: tok.muted)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(f.name, textAlign: TextAlign.center, style: wt(12, color: tok.text, w: FontWeight.w600)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _applyFrame(f),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 28,
                    decoration: BoxDecoration(
                      color: active ? tok.greenSoft : tok.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: active ? tok.green : tok.hair),
                    ),
                    child: Center(child: Text(active ? 'متطبق' : 'تطبيق', style: wt(11, color: active ? tok.green : tok.text, w: FontWeight.w600))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _applyTheme(StoreTheme st) async {
    await widget.app.applyStoreTheme(st);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ثيم «${st.name}» اتطبق على التطبيق كله', style: wt(12.5, color: const Color(0xFFF3F6F4)))));
  }

  Future<void> _applyFrame(AvatarFrame f) async {
    await widget.app.setFrame(f.id);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('إطار «${f.name}» اتطبق', style: wt(12.5, color: const Color(0xFFF3F6F4)))));
  }

  Future<void> _openPreview(StoreTheme st) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ThemePreviewScreen(theme: st, app: widget.app)));
    if (mounted) setState(() {});
  }
}

/// معاينة ثيم على شاشة كاملة.
class ThemePreviewScreen extends StatefulWidget {
  final StoreTheme theme;
  final AppState app;
  const ThemePreviewScreen({super.key, required this.theme, required this.app});

  @override
  State<ThemePreviewScreen> createState() => _ThemePreviewScreenState();
}

class _ThemePreviewScreenState extends State<ThemePreviewScreen> {
  @override
  Widget build(BuildContext context) {
    final t = widget.theme.tok;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: t.text, mirror: true),
                  ),
                  const Spacer(),
                  Text('معاينة ${widget.theme.name}', style: wt(13, color: t.text, w: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: t.hair)),
                  clipBehavior: Clip.antiAlias,
                  child: themeStage(t, big: true),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: GestureDetector(
                onTap: () async {
                  await widget.app.applyStoreTheme(widget.theme);
                  if (context.mounted) Navigator.of(context).maybePop();
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(13)),
                  child: Center(child: Text('تطبيق الثيم', style: wt(13.5, color: t.bg, w: FontWeight.w700))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// معاينة الثيم: نفس ألوان التطبيق الحقيقية (نفس الـTok اللي بيتطبق).
Widget themeStage(Tok t, {bool big = false}) {
  return Container(
    color: t.bg,
    child: Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: big ? 16 : 9, vertical: big ? 12 : 8),
          child: Row(
            children: [
              Container(width: big ? 10 : 6, height: big ? 10 : 6, decoration: BoxDecoration(color: t.green, shape: BoxShape.circle)),
              SizedBox(width: big ? 8 : 5),
              Text('ورتّل', style: wt(big ? 14 : 8.5, color: t.text, w: FontWeight.w700)),
              const Spacer(),
              Container(width: big ? 34 : 14, height: big ? 10 : 6, decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(3))),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: big ? 16 : 9),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(big ? 18 : 11),
              border: Border.all(color: t.hair),
            ),
            child: Center(
              child: Container(
                width: big ? 58 : 28,
                height: big ? 58 : 28,
                decoration: BoxDecoration(color: t.greenSoft, shape: BoxShape.circle, border: Border.all(color: t.green.withValues(alpha: 0.55))),
                child: Center(child: WIcon(WGlyph.play, size: big ? 22 : 12, color: t.green)),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(big ? 16 : 9),
          child: Row(
            children: [
              Container(width: big ? 36 : 20, height: big ? 36 : 20, decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle)),
              SizedBox(width: big ? 8 : 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: big ? 7 : 4, decoration: BoxDecoration(color: t.text.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(2))),
                    SizedBox(height: big ? 5 : 3),
                    Container(height: big ? 6 : 3, width: big ? 90 : 44, decoration: BoxDecoration(color: t.muted.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(2))),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: big ? 12 : 7, vertical: big ? 6 : 3),
                decoration: BoxDecoration(color: t.green, borderRadius: BorderRadius.circular(big ? 8 : 5)),
                child: Text('متابعة', style: wt(big ? 11 : 6.5, color: t.bg, w: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
