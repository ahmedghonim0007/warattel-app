import 'package:flutter/material.dart';

import '../api.dart';
import '../countries.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/reel_card.dart';

class ProfileScreen extends StatefulWidget {
  final AppState app;
  final VoidCallback onUpload;
  const ProfileScreen({super.key, required this.app, required this.onUpload});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _kind = 'all';

  @override
  void initState() {
    super.initState();
    widget.app.refreshProfile();
  }

  List<dynamic> get _filtered {
    final all = widget.app.myPosts;
    if (_kind == 'all') return all;
    return all.where((p) => p is Map && (p['kind'] ?? '') == _kind).toList();
  }

  Future<void> _edit() async {
    final app = widget.app;
    final nameC = TextEditingController(text: (app.me?['name'] ?? '').toString());
    final bioC = TextEditingController(text: (app.me?['bio'] ?? '').toString());
    String country = (app.me?['country'] ?? 'مصر').toString();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF08201A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: StatefulBuilder(
          builder: (ctx2, setSt) => Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Text('تعديل الملف', style: taj(15, w: FontWeight.w700))),
                const SizedBox(height: 14),
                TextField(
                  controller: nameC,
                  style: taj(14, color: C.cream),
                  decoration: _deco('الاسم'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioC,
                  maxLines: 2,
                  maxLength: 120,
                  style: taj(14, color: C.cream),
                  decoration: _deco('نبذة قصيرة'),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () async {
                    final picked = await showModalBottomSheet<String>(
                      context: ctx2,
                      backgroundColor: const Color(0xFF0A241C),
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
                      builder: (_) => _CountryList(current: country),
                    );
                    if (picked != null) setSt(() => country = picked);
                  },
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: C.gold.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.public_rounded, size: 18, color: C.gold),
                        const SizedBox(width: 10),
                        Text(country, style: taj(13.5)),
                        const Spacer(),
                        Icon(Icons.keyboard_arrow_down_rounded, color: C.muted),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GoldButton(
                  label: 'حفظ',
                  expand: true,
                  onTap: () async {
                    try {
                      await app.updateProfile(name: nameC.text.trim(), bio: bioC.text.trim(), country: country);
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    } catch (_) {}
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () async {
                    Navigator.of(ctx).pop(false);
                    await app.logout();
                  },
                  child: Text('تسجيل الخروج', style: taj(12.5, color: const Color(0xFFFF9E9E))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true) app.refreshProfile();
  }

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: taj(13, color: C.muted),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final me = app.me ?? {};
    final name = (me['name'] ?? '').toString();
    final handle = (me['handle'] ?? '').toString();
    final bio = (me['bio'] ?? '').toString();
    final country = (me['country'] ?? '').toString();
    final posts = _filtered;

    return Container(
      color: C.cream0,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            // الغلاف
            Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Color(0xFF0E3B30),
                      gradient: LinearGradient(
                        colors: [Color(0xFF12463A), Color(0xFF0A2A22)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                    child: CustomPaint(painter: _OrnPainter(), size: Size.infinite),
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 12,
                  child: GestureDetector(
                    onTap: _edit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.white.withValues(alpha: 0.12),
                        border: Border.all(color: C.gold.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined, size: 13, color: C.goldLite),
                          const SizedBox(width: 5),
                          Text('تعديل', style: taj(11.5, color: C.goldLite, w: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 20,
                  bottom: -42,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: C.cream1,
                      border: Border.all(color: C.gold.withValues(alpha: 0.65), width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 6))],
                    ),
                    child: Center(
                      child: Text(firstLetter(name), style: amiri(38, color: C.emerald)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: amiri(27, color: C.ink)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: C.emerald.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: C.emerald.withValues(alpha: 0.22)),
                        ),
                        child: Text('موهبة', style: taj(10.5, color: C.emerald, w: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '@' + handle + (country.isEmpty ? '' : ' · ' + country),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: taj(12, color: C.inkSoft),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.gold.withValues(alpha: 0.28)),
                      boxShadow: [BoxShadow(color: C.emerald.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 6))],
                    ),
                    child: Row(
                      children: [
                        _stat(arCount((me['posts'] ?? 0) as num), 'مقطع'),
                        _divider(),
                        _stat(arCount((me['totalLikes'] ?? 0) as num), 'إعجاب'),
                        _divider(),
                        _stat(arCount((me['followers'] ?? 0) as num), 'متابع'),
                      ],
                    ),
                  ),
                  if (bio.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(bio, style: taj(13, color: C.inkSoft, h: 1.7)),
                  ],
                  const SizedBox(height: 16),
                  GoldButton(label: 'ارفع مقطع جديد', icon: Icons.add_rounded, expand: true, onTap: widget.onUpload),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _tab('الكل', 'all'),
                      const SizedBox(width: 16),
                      _tab('تلاوات', 'tilawa'),
                      const SizedBox(width: 16),
                      _tab('ابتهالات', 'ibtihal'),
                      const SizedBox(width: 16),
                      _tab('أذان', 'adhan'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(height: 1, color: C.gold.withValues(alpha: 0.25)),
                  const SizedBox(height: 18),
                  if (posts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: Column(
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: C.gold.withValues(alpha: 0.45), width: 1.5),
                              boxShadow: [BoxShadow(color: C.emerald.withValues(alpha: 0.07), blurRadius: 16, offset: const Offset(0, 6))],
                            ),
                            child: const Icon(Icons.videocam_outlined, size: 34, color: C.emerald),
                          ),
                          const SizedBox(height: 16),
                          Text('لسه مفيش مقاطع', style: amiri(21, color: C.ink)),
                          const SizedBox(height: 6),
                          Text(
                            'أول مقطع تنزله هيظهر هنا للناس كلها.',
                            textAlign: TextAlign.center,
                            style: taj(12, color: C.inkSoft, h: 1.6),
                          ),
                          const SizedBox(height: 14),
                          GoldButton(label: 'ارفع موهبتك', icon: Icons.upload_rounded, height: 44, onTap: widget.onUpload),
                        ],
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: posts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (ctx, i) {
                        final p = posts[i];
                        final m = p is Map ? p : {};
                        final status = (m['status'] ?? 'approved').toString();
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => Scaffold(
                              backgroundColor: Colors.black,
                              body: ReelCard(post: Map<String, dynamic>.from(m), app: app, active: true),
                            ),
                          )),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF16483A), Color(0xFF0A2A22)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(color: C.gold.withValues(alpha: 0.25)),
                            ),
                            child: Stack(
                              children: [
                                const Center(child: Icon(Icons.play_circle_outline_rounded, size: 26, color: C.goldLite)),
                                if (status != 'approved')
                                  Positioned(
                                    left: 4,
                                    top: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: status == 'pending' ? const Color(0xFF7A5B12) : const Color(0xFF7A1F1F),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status == 'pending' ? 'مراجعة' : 'مرفوض',
                                        style: taj(8.5, color: Colors.white, w: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 6,
                                  right: 6,
                                  left: 6,
                                  child: Text(
                                    (m['title'] ?? '').toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: taj(9.5, color: C.cream.withValues(alpha: 0.95)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String v, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(v, style: amiri(19, color: C.ink)),
          const SizedBox(height: 2),
          Text(label, style: taj(11, color: C.inkSoft)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 30, color: C.gold.withValues(alpha: 0.25));

  Widget _tab(String label, String key) {
    final active = _kind == key;
    return GestureDetector(
      onTap: () => setState(() => _kind = key),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            label,
            style: taj(12.5, color: active ? C.emerald : C.inkSoft, w: active ? FontWeight.w700 : FontWeight.w500),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2.5,
            width: active ? 20 : 0,
            decoration: BoxDecoration(color: C.emerald, borderRadius: BorderRadius.circular(3)),
          ),
        ],
      ),
    );
  }
}

class _CountryList extends StatefulWidget {
  final String current;
  const _CountryList({required this.current});

  @override
  State<_CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<_CountryList> {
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
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 42, height: 4, decoration: BoxDecoration(color: C.muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: taj(13.5, color: C.cream),
              decoration: InputDecoration(
                hintText: 'دوّر على بلدك',
                hintStyle: taj(13, color: C.muted),
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: C.gold),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (ctx, i) => ListTile(
                dense: true,
                title: Text(list[i], style: taj(13.5, color: C.cream)),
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

class _OrnPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = C.gold.withValues(alpha: 0.18);
    const step = 42.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + size.height, 0);
      canvas.drawPath(path, p);
    }
    final c = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = C.gold.withValues(alpha: 0.28);
    canvas.drawCircle(Offset(size.width * 0.22, size.height * 0.42), 26, c);
    canvas.drawCircle(Offset(size.width * 0.22, size.height * 0.42), 18, c);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
