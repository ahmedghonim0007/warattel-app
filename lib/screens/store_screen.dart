import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../design/bits.dart';
import '../design/frames.dart';
import '../design/icons.dart';
import '../design/theme_spec.dart';
import '../design/tokens.dart';
import '../store.dart';

/// المتجر — أقسام: الكل / الإطارات / الثيمات.
/// الثيمات بتتحمّل من البيانات (assets/store/themes.json)، والشبكة بتبني
/// الكروت الظاهرة بس، عشان تفضل سريعة لو الكتالوج فيه ١٠٠+ ثيم.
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
              child: CustomScrollView(
                cacheExtent: 600,
                slivers: [
                  if (showThemes) ...[
                    SliverToBoxAdapter(child: _sectionTitle(tok, 'الثيمات')),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 232,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final t = widget.app.storeThemes[i];
                            return RepaintBoundary(
                              key: ValueKey('theme-card-${t.id}'),
                              child: ThemeCard(
                                spec: t,
                                active: widget.app.storeThemeId == t.id,
                                tok: tok,
                                onPreview: () => _openPreview(t),
                                onApply: () => _applyTheme(t),
                              ),
                            );
                          },
                          childCount: widget.app.storeThemes.length,
                          addAutomaticKeepAlives: false,
                          addRepaintBoundaries: false,
                        ),
                      ),
                    ),
                  ],
                  if (showFrames) ...[
                    SliverToBoxAdapter(child: _sectionTitle(tok, 'الإطارات')),
                    SliverToBoxAdapter(child: _frameRow(tok)),
                  ],
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                      child: Center(
                        child: Text('المعاينة بتشتغل على طول — الدفع بيتوصل بعدين', style: wt(10.5, color: tok.dim)),
                      ),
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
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

  Widget _frameRow(Tok tok) {
    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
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
                    child: Center(child: Text(active ? 'متطبق' : 'استخدام', style: wt(11, color: active ? tok.green : tok.text, w: FontWeight.w600))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _applyTheme(ThemeSpec t) async {
    await widget.app.applyStoreTheme(t);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ثيم «${t.name}» اتطبق على التطبيق كله', style: wt(12.5, color: const Color(0xFFF3F6F4)))));
  }

  Future<void> _applyFrame(AvatarFrame f) async {
    await widget.app.setFrame(f.id);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('إطار «${f.name}» اتطبق', style: wt(12.5, color: const Color(0xFFF3F6F4)))));
  }

  Future<void> _openPreview(ThemeSpec t) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ThemePreviewScreen(theme: t, app: widget.app)));
    if (mounted) setState(() {});
  }
}

/// كارت ثيم في الشبكة — معاينة حقيقية بألوان الثيم نفسه.
class ThemeCard extends StatelessWidget {
  final ThemeSpec spec;
  final bool active;
  final Tok tok;
  final VoidCallback onPreview;
  final VoidCallback onApply;
  const ThemeCard({
    super.key,
    required this.spec,
    required this.active,
    required this.tok,
    required this.onPreview,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final tk = spec.tok;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onPreview,
            behavior: HitTestBehavior.opaque,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: active ? tk.green : tok.hair),
              ),
              clipBehavior: Clip.antiAlias,
              child: themeStage(tk, bg: spec.bgImage),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(spec.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: wt(12, color: tok.text, w: FontWeight.w600)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: onApply,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 30,
            decoration: BoxDecoration(
              color: active ? tk.greenSoft : tok.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: active ? tk.green : tok.hair),
            ),
            child: Center(
              child: Text(active ? 'متطبق' : 'استخدام', style: wt(11, color: active ? tk.green : tok.text, w: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }
}

/// معاينة ثيم على شاشة كاملة.
class ThemePreviewScreen extends StatefulWidget {
  final ThemeSpec theme;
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
                  child: themeStage(t, big: true, bg: widget.theme.bgImage),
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
                  child: Center(child: Text('استخدام', style: wt(13.5, color: t.bg, w: FontWeight.w700))),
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
Widget themeStage(Tok t, {bool big = false, String? bg}) {
  final body = Column(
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
    );
  if (bg == null) return Container(color: t.bg, child: body);
  return Stack(
    fit: StackFit.expand,
    children: [
      ui.ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: big ? 18 : 8, sigmaY: big ? 18 : 8, tileMode: TileMode.clamp),
        child: Image.asset(bg, fit: BoxFit.cover, cacheWidth: big ? 1080 : 420, filterQuality: FilterQuality.medium, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
      ),
      Container(color: t.bg),
      body,
    ],
  );
}
