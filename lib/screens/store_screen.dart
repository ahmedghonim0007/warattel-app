import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../design/bits.dart';
import '../design/icons.dart';
import '../design/tokens.dart';
import '../store.dart';

/// باقة عملات — الحجم والسعر بالجنيه المصري.
class CoinPack {
  final int coins;
  final int egp;
  final String? badge;
  const CoinPack(this.coins, this.egp, [this.badge]);
}

/// الباقات المعروضة في المتجر.
const List<CoinPack> kCoinPacks = [
  CoinPack(100, 35),
  CoinPack(550, 150, 'أوفر'),
  CoinPack(1200, 300),
  CoinPack(3000, 700, 'أكبر باقة'),
];

/// المتجر — رصيد العملات فوق، باقات الشراء، وتفعيل كود فودافون كاش.
class StoreScreen extends StatefulWidget {
  final AppState app;
  const StoreScreen({super.key, required this.app});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final TextEditingController _code = TextEditingController();
  int _balance = 0;
  bool _loading = true;
  bool _redeeming = false;
  bool _wired = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    var coins = ((widget.app.me?['coins'] ?? 0) as num).toInt();
    var wired = false;
    try {
      final d = await Api.wallet(widget.app.uid);
      coins = ((d['coins'] ?? 0) as num).toInt();
      wired = true;
    } catch (_) {
      // السيرفر لسه مش فيه محفظة — بنعرض رصيد الحساب زي ما هو
    }
    if (!mounted) return;
    setState(() {
      _balance = coins;
      _wired = wired;
      _loading = false;
    });
  }

  Future<void> _redeem() async {
    final code = _code.text.trim();
    if (code.length < 6) {
      _say('الكود قصير — اكتب الكود كامل');
      return;
    }
    setState(() => _redeeming = true);
    try {
      final d = await Api.redeemCode(widget.app.uid, code);
      final added = ((d['coins'] ?? 0) as num).toInt();
      final bal = ((d['balance'] ?? _balance + added) as num).toInt();
      if (!mounted) return;
      setState(() {
        _balance = bal;
        _redeeming = false;
        _code.clear();
      });
      _say(added > 0 ? 'اتفعّل: +$added عملة' : 'الكود اتفعّل');
    } catch (e) {
      if (!mounted) return;
      setState(() => _redeeming = false);
      _say(_wired ? 'الكود مش صح أو مستعمل' : 'تفعيل الأكواد بيتوصل على السيرفر — جرب تاني بعد شوية');
    }
  }

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text, style: wt(12.5, color: const Color(0xFFF3F6F4)))));
  }

  Future<void> _buy(CoinPack p, Tok tok) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: tok.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Spacer(),
                  Text('${p.coins} عملة — ${p.egp} ج.م', style: wt(14.5, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(width: 8),
                  _coin(size: 22, tok: tok),
                ],
              ),
              const SizedBox(height: 14),
              Text('الدفع بفودافون كاش', style: wt(12.5, color: tok.gold, w: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                'هتحوّل ${p.egp} جنيه على رقم فودافون كاش، وتاخد كود تفعيل تدخله في خانة الكود تحت، والعملات تنزل في رصيدك.',
                style: wt(12, color: tok.muted, h: 1.7),
              ),
              const SizedBox(height: 10),
              Text(
                'رقم التحويل هيتحط هنا أول ما الدفع يتوصل — مفيش أي مبلغ بيتخصم دلوقتي.',
                style: wt(11, color: tok.dim, h: 1.6),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text('تمام', style: wt(13.5, color: const Color(0xFF04150F), w: FontWeight.w700))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tok = tokFor(widget.app.theme, platform: Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: tok.bg,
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
                    child: WIcon(WGlyph.chevronLeft, size: 18, color: tok.text, mirror: true),
                  ),
                  const Spacer(),
                  Text('المتجر', style: wt(13, color: tok.text, w: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 20),
                children: [
                  _balanceCard(tok),
                  const SizedBox(height: 16),
                  Text('باقات العملات', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final p in kCoinPacks) ...[
                    _packTile(p, tok),
                    const SizedBox(height: 7),
                  ],
                  const SizedBox(height: 12),
                  Text('كود التفعيل', style: wt(11.5, color: tok.text, w: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: tok.surface,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: tok.hair),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _redeeming ? null : _redeem,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: _redeeming ? tok.surface2 : tok.green,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Center(
                              child: _redeeming
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.6, color: Color(0xFF04150F)))
                                  : Text('تفعيل', style: wt(12.5, color: const Color(0xFF04150F), w: FontWeight.w700)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _code,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: wt(13, color: tok.text),
                            cursorColor: tok.green,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z\-]'))],
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'كود فودافون كاش',
                              hintStyle: wt(12.5, color: tok.muted),
                              contentPadding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _wired
                        ? 'العملات بتتستخدم في دعم المواهب والهدايا.'
                        : 'الدفع والأكواد بيتوصلوا على السيرفر — الشاشة جاهزة وبتشتغل أول ما يتربطوا.',
                    style: wt(10.5, color: tok.dim, h: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _balanceCard(Tok tok) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tok.gold.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [tok.gold.withValues(alpha: 0.10), tok.surface],
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('رصيدك', style: wt(11, color: tok.muted, w: FontWeight.w500)),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(_loading ? '—' : '$_balance', style: wt(24, color: tok.text, w: FontWeight.w700, h: 1.1)),
                  const SizedBox(width: 6),
                  Text('عملة', style: wt(11.5, color: tok.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 12),
          _coin(size: 40, tok: tok),
        ],
      ),
    );
  }

  Widget _packTile(CoinPack p, Tok tok) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: p.badge != null ? tok.gold.withValues(alpha: 0.4) : tok.hair),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _buy(p, tok),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: tok.greenSoft, borderRadius: BorderRadius.circular(9), border: Border.all(color: tok.green.withValues(alpha: 0.5))),
              child: Center(child: Text('شراء', style: wt(12, color: tok.green, w: FontWeight.w700))),
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  if (p.badge != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: tok.goldSoft, borderRadius: BorderRadius.circular(6)),
                      child: Text(p.badge!, style: wt(9, color: tok.gold, w: FontWeight.w600)),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text('${p.coins} عملة', style: wt(13, color: tok.text, w: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 3),
              Text('${p.egp} ج.م', style: wt(11, color: tok.muted)),
            ],
          ),
          const SizedBox(width: 10),
          _coin(size: 26, tok: tok),
        ],
      ),
    );
  }

  Widget _coin({required double size, required Tok tok}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [tok.gold, tok.gold.withValues(alpha: 0.55)]),
        border: Border.all(color: tok.gold.withValues(alpha: 0.9), width: size > 30 ? 2 : 1.4),
      ),
      child: Center(child: WIcon(WGlyph.star, size: size * 0.5, color: const Color(0xFF2A1D07), stroke: 1.6)),
    );
  }
}
