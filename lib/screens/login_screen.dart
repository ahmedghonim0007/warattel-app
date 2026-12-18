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
      backgroundColor: C.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _CountrySheet(current: _country),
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

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: t(13, color: C.muted),
        filled: true,
        fillColor: C.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.hair)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: C.gold.withValues(alpha: 0.45))),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 40, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Wordmark(size: 32)),
              const SizedBox(height: 8),
              Center(child: Text('تلاوة · ابتهال · أذان', style: t(12.5, color: C.muted))),
              const SizedBox(height: 40),
              Text('اعمل حسابك', style: t(18, w: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('الاسم وبلدك ونبذة قصيرة عن موهبتك.', style: t(12.5, color: C.muted, h: 1.6)),
              const SizedBox(height: 20),
              TextField(controller: _name, style: t(14.5), textInputAction: TextInputAction.next, decoration: _deco('اسمك')),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickCountry,
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: C.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: C.hair),
                  ),
                  child: Row(
                    children: [
                      Text(_country, style: t(14)),
                      const Spacer(),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: C.muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(controller: _bio, style: t(14), maxLines: 2, maxLength: 120, decoration: _deco('نبذة قصيرة (اختياري)')),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: t(12, color: C.danger)),
              ],
              const SizedBox(height: 18),
              PrimaryButton(label: 'يلا نبدأ', expand: true, loading: _busy, onTap: _busy ? null : _submit),
              const SizedBox(height: 16),
              Center(child: Text('مجاني · من غير موسيقى', style: t(11.5, color: C.muted))),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountrySheet extends StatefulWidget {
  final String current;
  const _CountrySheet({required this.current});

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
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 36, height: 3, decoration: BoxDecoration(color: C.hair, borderRadius: BorderRadius.circular(3))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: t(13.5),
              decoration: InputDecoration(
                hintText: 'دوّر على بلدك',
                hintStyle: t(13, color: C.muted),
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: C.muted),
                filled: true,
                fillColor: C.surface2,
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
                trailing: list[i] == widget.current ? const Icon(Icons.check_rounded, size: 16, color: C.gold) : null,
                onTap: () => Navigator.of(ctx).pop(list[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
