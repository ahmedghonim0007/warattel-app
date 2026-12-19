import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../design/tokens.dart';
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
  String _avatar = '';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final me = widget.app.me ?? const {};
    _name = TextEditingController(text: (me['name'] ?? '').toString());
    _handle = TextEditingController(text: (me['handle'] ?? '').toString());
    _bio = TextEditingController(text: (me['bio'] ?? '').toString());
    _avatar = (me['avatar'] ?? '').toString();
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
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
      if (mounted) setState(() => _error = 'الصورة مرفوعتش، جرّب تاني');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _cleanHandle(String v) {
    var h = v.trim().replaceAll('@', '');
    h = h.replaceAll(RegExp(r'[^A-Za-z0-9._]'), '');
    return h;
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
      setState(() => _error = 'اليوزر لازم ٣ حروف على الأقل (حروف إنجليزي وأرقام)');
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
      await widget.app.updateProfile(name: name, handle: handle, bio: bio, picture: _avatar);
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
            const SizedBox(height: 22),
            _label('الاسم', t),
            _field(t, _name, 'اسمك اللي هيظهر للناس', maxLength: 40),
            const SizedBox(height: 16),
            _label('اليوزر', t),
            _field(t, _handle, 'username', maxLength: 24, prefix: '@'),
            const SizedBox(height: 16),
            _label('نبذة قصيرة', t),
            _field(t, _bio, 'اكتب عن نفسك في سطرين (٧٠ حرف)', maxLength: 70, lines: 3, counter: true),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: wt(11, color: t.danger)),
            ],
            const SizedBox(height: 22),
            GestureDetector(
              onTap: _busy ? null : _save,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: _busy ? t.surface2 : t.green, borderRadius: BorderRadius.circular(12)),
                child: Center(
                  child: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('حفظ', style: wt(13, color: Colors.white, w: FontWeight.w600)),
                ),
              ),
            ),
          ],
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
