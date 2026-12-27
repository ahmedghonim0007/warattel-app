import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../countries.dart';
import '../design/tokens.dart';
import 'cover_editor_screen.dart';
import '../store.dart';
import '../ui/ic.dart';

/// تعديل البروفايل: الاسم، اليوزر، الصورة، ونبذة قصيرة.
class EditProfileScreen extends StatefulWidget {
  final AppState app;
  final Tok tok;
  const EditProfileScreen({super.key, required this.app, this.tok = tokGreen});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _handle;
  late final TextEditingController _bio;
  late final TextEditingController _link;
  String _avatar = '';
  DateTime? _birth;
  String _gender = '';
  String _country = '';
  List<String> _kinds = [];
  String _cover = '';
  double _coverScale = 1;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final me = widget.app.me ?? const {};
    _name = TextEditingController(text: (me['name'] ?? '').toString());
    _handle = TextEditingController(text: (me['handle'] ?? '').toString());
    _bio = TextEditingController(text: (me['bio'] ?? '').toString());
    _link = TextEditingController(text: (me['link'] ?? '').toString());
    _avatar = (me['avatar'] ?? '').toString();
    _gender = (me['gender'] ?? '').toString();
    _country = resolveCountry((me['country'] ?? '').toString());
    if (me['kinds'] is List) _kinds = (me['kinds'] as List).map((e) => e.toString()).toList();
    _cover = (me['cover'] ?? '').toString();
    _coverScale = ((me['coverScale'] ?? 1) as num).toDouble();
    final bd = (me['birthDate'] ?? '').toString();
    if (bd.isNotEmpty) _birth = DateTime.tryParse(bd);
  }

  Future<void> _pickBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 16, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 8, now.month, now.day),
      helpText: 'تاريخ الميلاد',
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _pickCountry() async {
    final t = widget.tok;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _CountryPicker(current: _country, tok: t),
    );
    if (picked != null) setState(() => _country = picked);
  }

  String get _birthText {
    final b = _birth;
    if (b == null) return 'اختار تاريخ ميلادك';
    return '${b.year}-${b.month.toString().padLeft(2, '0')}-${b.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 720, maxHeight: 720, imageQuality: 82);
      if (x == null) return;
      setState(() => _busy = true);
      final bytes = await File(x.path).readAsBytes();
      final url = await Api.uploadAvatar(bytes, 'avatar.jpg', userId: widget.app.uid);
      if (mounted) setState(() => _avatar = url);
    } catch (e) {
      if (mounted) {
        final msg = e.toString();
        setState(() => _error = msg.contains('photo_rejected') || msg.contains('مرفوض')
            ? 'في مشكلة في الصورة، جرّب صورة تانية'
            : 'الصورة مرفوعتش، جرّب تاني');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _cleanHandle(String v) {
    var h = v.trim().replaceAll('@', '');
    h = h.replaceAll(RegExp(r'[^\p{L}\p{N}._]', unicode: true), '');
    return h;
  }

  Future<void> _coverSheet() async {
    final t = widget.tok;
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Wic(Ics.gallery, size: 18, color: t.text),
              title: Text('اختار صورة من المعرض', style: wt(13, color: t.text)),
              onTap: () => Navigator.of(ctx).pop('pick'),
            ),
            if (_cover.isNotEmpty)
              ListTile(
                leading: Wic(Ics.plus, size: 18, color: t.text),
                title: Text('تكبير / تصغير الغلاف', style: wt(13, color: t.text)),
                onTap: () => Navigator.of(ctx).pop('zoom'),
              ),
            if (_cover.isNotEmpty)
              ListTile(
                leading: Wic(Ics.close, size: 18, color: t.danger),
                title: Text('إزالة الغلاف', style: wt(13, color: t.danger)),
                onTap: () => Navigator.of(ctx).pop('remove'),
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'remove') {
      try {
        await widget.app.updateProfile(cover: '');
        if (mounted) setState(() => _cover = '');
      } catch (_) {}
      return;
    }
    if (action == 'zoom') {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CoverEditorScreen(app: widget.app, url: _cover, scale: _coverScale, tok: widget.tok),
      ));
      if (!mounted) return;
      final me = widget.app.me ?? const {};
      setState(() {
        _cover = (me['cover'] ?? '').toString();
        _coverScale = ((me['coverScale'] ?? 1) as num).toDouble();
      });
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Dialog(
        backgroundColor: Color(0xFF141C18),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF17C08A))),
              SizedBox(width: 14),
              Text('جاري رفع الصورة…', style: TextStyle(fontSize: 13, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
    try {
      final url = await uploadCoverImage(widget.app);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (url.isEmpty) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CoverEditorScreen(app: widget.app, url: url, scale: 1, tok: widget.tok),
      ));
      if (!mounted) return;
      final me = widget.app.me ?? const {};
      setState(() {
        _cover = (me['cover'] ?? '').toString();
        _coverScale = ((me['coverScale'] ?? 1) as num).toDouble();
      });
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(uploadErrorText(e))));
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final handle = _cleanHandle(_handle.text);
    final bio = _bio.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'اكتب اسمك');
      return;
    }
    if (handle.length < 3) {
      setState(() => _error = 'اليوزر لازم ٣ حروف على الأقل');
      return;
    }
    if (bio.length > 70) {
      setState(() => _error = 'النبذة أطول من ٧٠ حرف');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.app.updateProfile(
        name: name,
        handle: handle,
        bio: bio,
        picture: _avatar,
        birthDate: _birth == null ? '' : _birthText,
        gender: _gender,
        country: _country.isEmpty ? null : _country,
        link: _link.text.trim(),
        kinds: _kinds,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tok;
    final avatarUrl = _avatar.isEmpty ? '' : (_avatar.startsWith('http') ? _avatar : kBase + _avatar);
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Wic(Ics.close, size: 18, color: t.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('تعديل البروفايل', style: wt(14, color: t.text, w: FontWeight.w600)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _busy ? null : _pickPhoto,
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: t.surface2, border: Border.all(color: t.hair)),
                      clipBehavior: Clip.antiAlias,
                      child: avatarUrl.isEmpty
                          ? Center(child: Wic(Ics.person, size: 34, color: t.muted))
                          : Image.network(avatarUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Wic(Ics.person, size: 34, color: t.muted))),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(color: t.green, shape: BoxShape.circle, border: Border.all(color: t.bg, width: 2)),
                        child: const Center(child: Wic(Ics.camera, size: 14, color: Colors.white, stroke: 1.9)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(child: Text('دوس على الصورة لتغييرها', style: wt(10.5, color: t.muted))),
            const SizedBox(height: 18),
            _label('غلاف الصفحة', t),
            GestureDetector(
              onTap: _busy ? null : _coverSheet,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 76,
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.hair),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_cover.isEmpty)
                      Center(child: Text('مفيش غلاف — دوس تختار صورة', style: wt(11.5, color: t.dim)))
                    else
                      ClipRect(
                        child: Transform.scale(
                          scale: _coverScale <= 0 ? 1 : _coverScale,
                          child: Image.network(
                            _cover.startsWith('http') ? _cover : kBase + _cover,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: t.green, shape: BoxShape.circle),
                        child: const Center(child: Wic(Ics.camera, size: 13, color: Colors.white, stroke: 1.9)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            _label('الاسم', t),
            _field(t, _name, 'اسمك اللي هيظهر للناس', maxLength: 40),
            const SizedBox(height: 16),
            _label('اليوزر', t),
            _field(t, _handle, 'username', maxLength: 24, prefix: '@'),
            const SizedBox(height: 16),
            _label('تاريخ الميلاد', t),
            GestureDetector(
              onTap: _busy ? null : _pickBirth,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.hair),
                ),
                child: Row(
                  children: [
                    Text(_birthText, style: wt(12.5, color: _birth == null ? t.dim : t.text)),
                    const Spacer(),
                    Wic(Ics.timer, size: 16, color: t.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label('النوع', t),
            Row(
              children: [
                _genderChip('male', 'ذكر', const Color(0xFF3B82F6), t),
                const SizedBox(width: 10),
                _genderChip('female', 'أنثى', const Color(0xFFEC4899), t),
              ],
            ),
            const SizedBox(height: 16),
            _label('نوع الموهبة (تقدر تختار أكتر من واحد)', t),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in const ['قارئ قرآن', 'مبتهل', 'منشد', 'مؤذن', 'داعية إلى الله', 'مؤثر ديني'])
                  GestureDetector(
                    onTap: _busy
                        ? null
                        : () => setState(() {
                              if (_kinds.contains(k)) {
                                _kinds = _kinds.where((x) => x != k).toList();
                              } else {
                                _kinds = [..._kinds, k];
                              }
                            }),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: _kinds.contains(k) ? t.green.withValues(alpha: 0.16) : t.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _kinds.contains(k) ? t.green : t.hair),
                      ),
                      child: Text(k, style: wt(12, color: _kinds.contains(k) ? t.green : t.text, w: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _label('البلد', t),
            GestureDetector(
              onTap: _busy ? null : _pickCountry,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.hair),
                ),
                child: Row(
                  children: [
                    Text(_country.isEmpty ? 'اختار بلدك' : _country, style: wt(12.5, color: _country.isEmpty ? t.dim : t.text)),
                    const Spacer(),
                    Wic(Ics.chev, size: 16, color: t.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label('لينك (اختياري)', t),
            _field(t, _link, 'https://youtube.com/@channel', maxLength: 200),
            const SizedBox(height: 16),
            _label('نبذة قصيرة', t),
            _field(t, _bio, 'اكتب عن نفسك في سطرين (٧٠ حرف)', maxLength: 70, lines: 3, counter: true),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: t.danger.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: t.danger.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    const Wic(Ics.close, size: 14, color: Color(0xFFFF6B6B), stroke: 2.2),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: wt(12, color: const Color(0xFFFF8A8A), h: 1.4))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            GestureDetector(
              onTap: _busy ? null : _save,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: _busy ? t.surface2 : t.green,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: _busy ? null : [BoxShadow(color: t.green.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Center(
                  child: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('تم', style: wt(15, color: Colors.white, w: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderChip(String value, String label, Color color, Tok t) {
    final on = _gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: _busy ? null : () => setState(() => _gender = on ? '' : value),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: on ? color.withValues(alpha: 0.16) : t.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? color : t.hair),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(label, style: wt(12, color: on ? color : t.text, w: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String s, Tok t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s, style: wt(11.5, color: t.muted, w: FontWeight.w600)),
      );

  Widget _field(Tok t, TextEditingController c, String hint, {int maxLength = 60, int lines = 1, String prefix = '', bool counter = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.hair),
      ),
      child: Row(
        children: [
          if (prefix.isNotEmpty) Text(prefix, style: wt(12.5, color: t.muted)),
          Expanded(
            child: TextField(
              controller: c,
              maxLength: maxLength,
              maxLines: lines,
              style: wt(12.5, color: t.text),
              cursorColor: t.green,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: wt(11.5, color: t.dim),
                counterText: counter ? null : '',
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _CountryPicker extends StatefulWidget {
  final String current;
  final Tok tok;
  const _CountryPicker({required this.current, required this.tok});

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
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
              style: wt(13.5, color: tk.text),
              decoration: InputDecoration(
                hintText: 'دوّر على بلدك',
                hintStyle: wt(13, color: tk.muted),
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
                title: Text(list[i], style: wt(13.5, color: tk.text)),
                trailing: list[i] == widget.current ? Wic(Ics.check, size: 16, color: tk.green) : null,
                onTap: () => Navigator.of(ctx).pop(list[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
