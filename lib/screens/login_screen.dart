import 'package:flutter/material.dart';

import '../countries.dart';
import '../store.dart';
import '../theme.dart';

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
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF0A241C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => const _CountrySheet(),
    );
    if (picked != null) setState(() => _country = picked);
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'اكتب اسمك الأول');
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

  InputDecoration _deco(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: taj(14, color: C.muted.withValues(alpha: 0.75)),
      prefixIcon: Icon(icon, size: 19, color: C.gold.withValues(alpha: 0.85)),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: C.gold.withValues(alpha: 0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: C.gold.withValues(alpha: 0.7), width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kBgGrad),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: size.height * 0.03),
                Center(child: const Emblem(size: 62)),
                const SizedBox(height: 16),
                Center(child: const GoldText('ورتّل', size: 52)),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'منصة المواهب الصوتية · تلاوة · ابتهال · أذان',
                    textAlign: TextAlign.center,
                    style: taj(12.5, color: C.muted, w: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 18),
                const Ornament(),
                const SizedBox(height: 26),
                Text('اعمل حسابك في خطوتين', style: taj(17, w: FontWeight.w700, color: C.cream)),
                const SizedBox(height: 4),
                Text(
                  'الاسم اللي هيظهر للناس، وبلدك، ونبذة قصيرة عن موهبتك.',
                  style: taj(12.5, color: C.muted, h: 1.5),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _name,
                  style: taj(15, color: C.cream),
                  textInputAction: TextInputAction.next,
                  decoration: _deco('اسمك', Icons.person_outline_rounded),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _pickCountry,
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: C.gold.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.public_rounded, size: 19, color: C.gold.withValues(alpha: 0.85)),
                        const SizedBox(width: 12),
                        Text(_country, style: taj(15, color: C.cream)),
                        const Spacer(),
                        Icon(Icons.keyboard_arrow_down_rounded, color: C.muted.withValues(alpha: 0.9)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bio,
                  style: taj(14.5, color: C.cream),
                  maxLines: 2,
                  maxLength: 120,
                  decoration: _deco('نبذة قصيرة (اختياري) — مثال: قارئ قرآن', Icons.auto_awesome_outlined),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x33FF6B6B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x55FF6B6B)),
                    ),
                    child: Text(_error!, style: taj(12.5, color: const Color(0xFFFFD9D9))),
                  ),
                ],
                const SizedBox(height: 16),
                GoldButton(
                  label: _busy ? 'جاري تجهيز حسابك…' : 'يلا نبدأ',
                  icon: Icons.arrow_back_rounded,
                  height: 54,
                  expand: true,
                  onTap: _busy ? null : _submit,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 13, color: C.muted.withValues(alpha: 0.8)),
                    const SizedBox(width: 6),
                    Text('مجاني بالكامل · من غير موسيقى · محتوى ديني فقط',
                        style: taj(11.5, color: C.muted.withValues(alpha: 0.9))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet();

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
    final q = _q.text.trim();
    final list = q.isEmpty ? kCountries : kCountries.where((c) => c.contains(q)).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(color: C.muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: TextField(
                controller: _q,
                onChanged: (_) => setState(() {}),
                style: taj(14, color: C.cream),
                decoration: InputDecoration(
                  hintText: 'دوّر على بلدك',
                  hintStyle: taj(13.5, color: C.muted),
                  prefixIcon: const Icon(Icons.search_rounded, size: 19, color: C.gold),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (ctx, i) {
                  final c = list[i];
                  return ListTile(
                    dense: true,
                    title: Text(c, style: taj(14, color: C.cream)),
                    trailing: Icon(Icons.chevron_left_rounded, size: 18, color: C.muted.withValues(alpha: 0.7)),
                    onTap: () => Navigator.of(ctx).pop(c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
