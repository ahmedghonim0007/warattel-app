import 'package:flutter/material.dart';

import '../countries.dart';
import '../google_auth.dart';
import '../store.dart';
import '../theme.dart' hide Wordmark;
import '../design/bits.dart';
import '../design/tokens.dart';
import '../design/icons.dart';
import '../design/google_mark.dart';

class LoginScreen extends StatefulWidget {
  final AppState app;
  const LoginScreen({super.key, required this.app});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  String _country = 'مصر';
  int _stage = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final tk = tok;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: tk.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _CountrySheet(current: _country, tok: tk),
    );
    if (picked != null) setState(() => _country = picked);
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'اكتب اسمك');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.app.login(name: name, country: _country, bio: _bio.text.trim());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final acc = await pickGoogleAccount();
      if (acc == null) {
        if (mounted) setState(() => _error = 'ما اخترتش حساب جوجل');
        return;
      }
      await widget.app.signInWithGoogle(acc);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _googleButton(Tok t) {
    return GestureDetector(
      onTap: _busy ? null : _google,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDADCE0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GoogleGMark(size: 18),
            const SizedBox(width: 10),
            Text('الدخول بحساب Google', style: wt(12.5, color: const Color(0xFF1F1F1F), w: FontWeight.w600, h: 1.2)),
          ],
        ),
      ),
    );
  }

  Tok get tok => tokFor(widget.app.theme, platform: Theme.of(context).brightness);

  @override
  Widget build(BuildContext context) {
    final t = tok;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: _stage == 0 ? _intro(t) : _form(t),
        ),
      ),
    );
  }

  Widget _intro(Tok t) {
    return Column(
      children: [
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: RadialGradient(
              colors: [t.green.withValues(alpha: 0.22), Colors.transparent],
            ),
            boxShadow: [
              BoxShadow(color: t.green.withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 4),
            ],
          ),
          child: SizedBox(
            height: 150,
            width: 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: CustomPaint(painter: ArchPainter(t.gold))),
                WIcon(WGlyph.book, size: 34, color: t.gold, stroke: 1.4),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wordmark(tok: t, size: 26),
        const SizedBox(height: 10),
        Text('منصة فيديوهات المواهب الدينية', textAlign: TextAlign.center, style: wt(11, color: t.muted, h: 1.7)),
        Text('اكتشف أجمل التلاوات والابتهالات', textAlign: TextAlign.center, style: wt(11, color: t.muted, h: 1.7)),
        Text('واستمع بمواهب مميزة في عالم الدين', textAlign: TextAlign.center, style: wt(11, color: t.muted, h: 1.7)),
        const SizedBox(height: 26),
        if (googleConfigured) ...[
          _googleButton(t),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Container(height: 1, color: t.hair)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('أو', style: wt(10.5, color: t.muted)),
              ),
              Expanded(child: Container(height: 1, color: t.hair)),
            ],
          ),
          const SizedBox(height: 10),
        ],
        WPrimaryButton(
          label: 'ابدأ',
          tok: t,
          color: t.gold,
          fg: const Color(0xFF141008),
          height: 42,
          size: 12.5,
          onTap: () => setState(() => _stage = 1),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 28, height: 1, color: t.gold.withValues(alpha: 0.4)),
            const SizedBox(width: 6),
            WStar(size: 8, color: t.gold, opacity: 0.8),
            const SizedBox(width: 6),
            Container(width: 28, height: 1, color: t.gold.withValues(alpha: 0.4)),
          ],
        ),
      ],
    );
  }

  Widget _form(Tok t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(child: Wordmark(tok: t, size: 22)),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.green,
              border: Border.all(color: t.gold.withValues(alpha: 0.55), width: 1.4),
            ),
            child: WIcon(WGlyph.person, size: 30, color: Colors.white70),
          ),
        ),
        const SizedBox(height: 16),
        Text('عرّفنا بنفسك', textAlign: TextAlign.center, style: wt(13, color: t.text, w: FontWeight.w700)),
        const SizedBox(height: 4),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.surface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.hair),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Column(
            children: [
        _field(t, _name, 'اسمك'),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickCountry,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: t.hair),
            ),
            child: Row(
              children: [
                WIcon(WGlyph.chevronLeft, size: 15, color: t.muted),
                const Spacer(),
                Text(_country, style: wt(10.5, color: t.text)),
                const SizedBox(width: 8),
                WIcon(WGlyph.flag, size: 15, color: t.gold),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _field(t, _bio, 'نبذة عنك (اختياري)', lines: 3),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: wt(10, color: t.danger)),
        ],
        const SizedBox(height: 16),
        WPrimaryButton(
          label: _busy ? 'لحظة…' : 'يلا نبدأ',
          tok: t,
          height: 42,
          onTap: _busy ? null : _submit,
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _stage = 0),
            child: Text('رجوع', style: wt(10, color: t.muted)),
          ),
        ),
      ],
    );
  }

  Widget _field(Tok t, TextEditingController c, String hint, {int lines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: t.hair),
      ),
      child: TextField(
        controller: c,
        maxLines: lines,
        style: wt(10.5, color: t.text),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: wt(10.5, color: t.muted),
        ),
      ),
    );
  }
}

class _CountrySheet extends StatefulWidget {
  final Tok tok;
  final String current;
  const _CountrySheet({super.key, required this.current, required this.tok});

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tk = widget.tok;
    final q = _q.text.trim();
    final list = q.isEmpty ? kCountries : kCountries.where((c) => c.contains(q)).toList();
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 36, height: 3, decoration: BoxDecoration(color: tk.hair, borderRadius: BorderRadius.circular(3))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: t(13.5),
              decoration: InputDecoration(
                hintText: 'دوّر على بلدك',
                hintStyle: t(13, color: tk.muted),
                prefixIcon: WIcon(WGlyph.search, size: 18, color: tk.muted),
                filled: true,
                fillColor: tk.surface2,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (ctx, i) => ListTile(
                dense: true,
                title: Text(list[i], style: t(13.5)),
                trailing: list[i] == widget.current ? WIcon(WGlyph.check, size: 16, color: tk.gold) : null,
                onTap: () => Navigator.of(ctx).pop(list[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
