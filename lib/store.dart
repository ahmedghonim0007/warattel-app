import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'design/frame_spec.dart';
import 'design/theme_spec.dart';
import 'design/tokens.dart';
import 'google_auth.dart';

class AppState extends ChangeNotifier {
  Map<String, dynamic>? me;
  bool ready = false;
  WTheme theme = WTheme.system;
  String frame = '';
  /// الثيم اللي جاي من المتجر — لو موجود بيغلب ثيم الإعدادات في التطبيق كله.
  Tok? storeTok;
  String storeThemeId = '';
  String? storeBgImage;
  /// نسبة تغميق خلفية الثيم فوق الصورة (0-1) — من تصميم الثيم نفسه.
  double storeScrim = 0.78;
  /// قوة تنعيم خلفية الثيم.
  double storeBlur = 28;
  /// هوامش المحتوى من الثيم [يسار, أعلى, يمين, أسفل] كنسبة من الشاشة.
  List<double> storeInsetFrac = const [0, 0, 0, 0];
  /// حجاب ناعم فوق صورة الثيم بدل المستطيل.
  bool storeVeil = false;
  /// هل الثيم عايز اسم الموهبة جوه قبة جامع؟
  bool storeDome = false;
  /// كتالوج ثيمات المتجر (بيتحمّل من assets/store/themes.json).
  List<ThemeSpec> storeThemes = const [];
  /// كتالوج إطارات المتجر (بيتحمّل من assets/store/frames.json).
  List<FrameSpec> storeFrames = const [];
  /// الإطارات اللي اتشرت (بتفضل بعد إغلاق التطبيق).
  Set<String> ownedFrames = <String>{};
  /// رصيد الكوينز (بيتسجل على الجهاز).
  int coins = 0;
  /// إيميل الحساب اللي سجّل دخول بجوجل (بيتسجل وقت الدخول، وبيفضل بعد إغلاق التطبيق).
  String accountEmail = '';
  /// حساب المالك للتجربة: بيبدأ برصيد كبير وبيتخصم منه عادي زي أي حساب.
  static const String kRichEmail = 'hahah09ahaha@gmail.com';
  static const int kRichCoins = 99999999;

  /// هل الحساب الحالي هو حساب المالك؟
  bool get isRichAccount => accountEmail.trim().toLowerCase() == kRichEmail;

  /// بيدي حساب المالك رصيد البداية مرة واحدة بس، وبعدها الخصم بيمشي طبيعي.
  Future<void> _grantRichCoinsIfNeeded() async {
    if (!isRichAccount) return;
    _sp ??= await SharedPreferences.getInstance();
    if (_sp!.getBool('richGranted') ?? false) return;
    coins = kRichCoins;
    await _sp!.setInt('coins', coins);
    await _sp!.setBool('richGranted', true);
    notifyListeners();
  }
  /// رصيد الترحيب لأي حساب جديد.
  static const int welcomeCoins = 500;
  /// مكافأة يومية — مقفولة لحد ما يتقرر نظام الكسب. تتفتح بتغيير العلم ده بس.
  static const bool kDailyRewardEnabled = false;
  static const int kDailyRewardCoins = 20;
  /// آخر يوم اتاخدت فيه المكافأة (yyyy-mm-dd).
  String lastRewardDay = '';
  String tab = 'foryou';
  List<dynamic> posts = [];
  List<dynamic> myPosts = [];
  bool loading = false;
  String? error;

  SharedPreferences? _sp;

  String get uid => (me?['id'] ?? '') as String;
  String get handle => (me?['handle'] ?? '') as String;

  Future<void> init() async {
    try {
      _sp = await SharedPreferences.getInstance();
      final savedTheme = _sp!.getString('theme');
      if (savedTheme != null) {
        for (final t in WTheme.values) {
          if (t.name == savedTheme) theme = t;
        }
      }
      frame = _sp!.getString('frame') ?? '';
      ownedFrames = (_sp!.getStringList('ownedFrames') ?? const <String>[]).toSet();
      coins = _sp!.getInt('coins') ?? welcomeCoins;
      accountEmail = _sp!.getString('email') ?? '';
      await _grantRichCoinsIfNeeded();
      lastRewardDay = _sp!.getString('rewardDay') ?? '';
      await _maybeDailyReward();
      await loadStoreThemes();
      await loadStoreFrames();
      final st = _sp!.getString('storeTheme');
      if (st != null && st.isNotEmpty) {
        for (final t in storeThemes) {
          if (t.id == st) {
            storeTok = t.tok;
            storeThemeId = t.id;
            storeBgImage = t.bgImage;
            storeScrim = t.scrim;
            storeBlur = t.blur;
            storeInsetFrac = t.insetFrac;
            storeVeil = t.veil;
            storeDome = t.dome;
          }
        }
      }
      final id = _sp!.getString('uid');
      final h = _sp!.getString('handle');
      if (id != null && h != null && id.isNotEmpty && h.isNotEmpty) {
        try {
          final p = await Api.profile(h, userId: id);
          final u = p['user'];
          if (u is Map) {
            me = Map<String, dynamic>.from(u);
            final ps = p['posts'];
            myPosts = ps is List ? ps : [];
          }
        } catch (_) {
          // الخادم مش راد: نكمل بالبيانات المحلية
          me = {
            'id': id,
            'handle': h,
            'name': _sp!.getString('name') ?? '',
            'bio': _sp!.getString('bio') ?? '',
            'country': _sp!.getString('country') ?? '',
            'followers': 0,
            'following': 0,
            'posts': 0,
            'totalLikes': 0,
          };
        }
      }
    } catch (_) {
      // تجاهل
    }
    ready = true;
    notifyListeners();
    if (me != null) refreshFeed();
  }

  String _newId() {
    final r = Random();
    final part = List.generate(8, (_) => r.nextInt(36).toRadixString(36)).join();
    return DateTime.now().millisecondsSinceEpoch.toRadixString(36) + part;
  }

  Future<void> login({required String name, required String country, required String bio}) async {
    final id = _newId();
    final res = await Api.createUser(id: id, name: name, country: country, bio: bio);
    final u = res['user'];
    if (u is! Map) throw ApiError('تعذّر إنشاء الحساب');
    me = Map<String, dynamic>.from(u);
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('uid', (me!['id'] ?? '') as String);
    await _sp!.setString('handle', (me!['handle'] ?? '') as String);
    await _sp!.setString('name', name);
    await _sp!.setString('bio', bio);
    await _sp!.setString('country', country);
    notifyListeners();
    refreshFeed();
  }

  bool get isPrivate => (me?['private'] ?? false) == true;

  /// بيقرا كتالوج الثيمات من الملف — إضافة ثيم = بيانات + صور، مش كود.
  Future<void> loadStoreThemes() async {
    try {
      final raw = await rootBundle.loadString('assets/store/themes.json');
      storeThemes = parseThemes(raw);
    } catch (_) {
      storeThemes = const [];
    }
    notifyListeners();
  }

  bool ownsFrame(String id) => ownedFrames.contains(id);

  /// شراء إطار: بيخصم سعره من الرصيد. بيرجع false لو الرصيد مش كفاية.
  Future<bool> buyFrame(String id, int price) async {
    if (ownedFrames.contains(id)) return true;
    if (price < 0 || coins < price) return false;
    coins -= price;
    ownedFrames.add(id);
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setStringList('ownedFrames', ownedFrames.toList());
    await _sp!.setInt('coins', coins);
    return true;
  }

  /// المكافأة اليومية: بتشتغل بس لو kDailyRewardEnabled = true.
  Future<void> _maybeDailyReward() async {
    if (!kDailyRewardEnabled) return;
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (lastRewardDay == today) return;
    lastRewardDay = today;
    coins += kDailyRewardCoins;
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('rewardDay', today);
    await _sp!.setInt('coins', coins);
  }

  /// زيادة الرصيد (مكافآت/شراء) — الكسب نفسه لسه مش متبني.
  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    coins += amount;
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setInt('coins', coins);
  }

  /// بيقرا كتالوج الإطارات من الملف — إضافة إطار = بيانات + صورة، مش كود.
  Future<void> loadStoreFrames() async {
    try {
      final raw = await rootBundle.loadString('assets/store/frames.json');
      storeFrames = FrameSpec.parse(raw);
    } catch (_) {
      storeFrames = const [];
    }
    notifyListeners();
  }

  /// بيطبق ثيم المتجر على التطبيق كله (نفس التصميم بالظبط).
  Future<void> applyStoreTheme(ThemeSpec t) async {
    storeTok = t.tok;
    storeThemeId = t.id;
    storeBgImage = t.bgImage;
    storeScrim = t.scrim;
    storeBlur = t.blur;
    storeInsetFrac = t.insetFrac;
    storeVeil = t.veil;
    storeDome = t.dome;
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('storeTheme', t.id);
  }

  Future<void> clearStoreTheme() async {
    storeTok = null;
    storeThemeId = '';
    storeBgImage = null;
    storeScrim = 0.78;
    storeBlur = 28;
    storeInsetFrac = const [0, 0, 0, 0];
    storeVeil = false;
    storeDome = false;
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.remove('storeTheme');
  }

  Tok tokForPlatform(Brightness platform) {
    final base = storeTok ?? tokFor(theme, platform: platform);
    if (storeBgImage == null) return base;
    // مع صورة خلفية: الشاشة نفسها شفافة تماماً، والتغميق بيجي من حجاب ناعم فوق الصورة.
    return base.wash(storeScrim).seeThrough();
  }

  Future<void> setFrame(String id) async {
    frame = id;
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('frame', id);
  }

  Future<void> setTheme(WTheme t) async {
    theme = t;
    storeTok = null;
    storeThemeId = '';
    notifyListeners();
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('theme', t.name);
    await _sp!.remove('storeTheme');
  }

  Future<void> setPrivate(bool value) async {
    if (me == null) return;
    await Api.setPrivate(uid, value);
    final m = Map<String, dynamic>.from(me!);
    m['private'] = value;
    me = m;
    notifyListeners();
  }

  int unread = 0;

  void setUnread(int n) {
    if (unread == n) return;
    unread = n;
    notifyListeners();
  }

  Future<void> refreshUnread() async {
    if (uid.isEmpty) return;
    try {
      final d = await Api.inbox(uid);
      setUnread((d['unread'] is num) ? (d['unread'] as num).toInt() : 0);
    } catch (_) {}
  }

  Future<void> updateProfile({String? name, String? bio, String? country, String? handle, String? picture, String? birthDate, String? gender, String? link, String? cover, double? coverScale, double? coverOffsetX, double? coverOffsetY, List<String>? kinds}) async {
    if (me == null) return;
    final res = await Api.updateUser(
      id: uid,
      name: name,
      bio: bio,
      country: country,
      handle: handle,
      picture: picture,
      birthDate: birthDate,
      gender: gender,
      link: link,
      cover: cover,
      coverScale: coverScale,
      coverOffsetX: coverOffsetX,
      coverOffsetY: coverOffsetY,
      kinds: kinds,
    );
    final u = res['user'] ?? res['me'];
    if (u is Map) {
      me = Map<String, dynamic>.from(u);
      _sp ??= await SharedPreferences.getInstance();
      await _sp!.setString('uid', uid);
      await _sp!.setString('handle', (me!['handle'] ?? '').toString());
      if (name != null) await _sp!.setString('name', name);
      if (bio != null) await _sp!.setString('bio', bio);
      if (country != null) await _sp!.setString('country', country);
      notifyListeners();
      refreshProfile();
    }
  }

  /// دخول بحساب جوجل — الهوية ثابتة من جوجل نفسها، فالحساب بيفضل بعد إعادة التثبيت.
  Future<void> signInWithGoogle(GoogleAccountInfo info) async {
    Map<String, dynamic>? found;
    try {
      final r = await Api.userByGoogle(info.id);
      final u = r['user'];
      if (u is Map) found = Map<String, dynamic>.from(u);
    } catch (_) {}

    Map<String, dynamic>? user = found;
    if (user == null) {
      // لو فيه حساب قديم على نفس الجهاز، نربطه بجوجل بدل ما نعمل حساب جديد
      final localId = _sp?.getString('uid');
      final id = (localId != null && localId.isNotEmpty) ? localId : 'g_' + info.id;
      final res = await Api.updateUser(id: id, name: info.name, picture: info.photo, googleSub: info.id);
      final u = res['user'] ?? res['me'];
      if (u is Map) user = Map<String, dynamic>.from(u);
    }
    if (user == null) throw ApiError('تعذّر الدخول بجوجل');
    me = user;
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString('uid', uid);
    await _sp!.setString('email', info.email.trim().toLowerCase());
    accountEmail = info.email.trim().toLowerCase();
    await _grantRichCoinsIfNeeded();
    await _sp!.setString('handle', (me!['handle'] ?? '').toString());
    await _sp!.setString('name', (me!['name'] ?? '').toString());
    await _sp!.setString('bio', (me!['bio'] ?? '').toString());
    await _sp!.setString('country', (me!['country'] ?? '').toString());
    notifyListeners();
    refreshFeed();
    refreshProfile();
  }

  Future<void> logout() async {
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.clear();
    me = null;
    posts = [];
    myPosts = [];
    notifyListeners();
  }

  Future<void> setTab(String t) async {
    if (tab == t) return;
    tab = t;
    notifyListeners();
    await refreshFeed();
  }

  Future<void> refreshFeed() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      posts = await Api.feed(tab: tab, userId: uid);
    } catch (e) {
      error = e.toString();
      posts = [];
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (me == null) return;
    try {
      final p = await Api.profile(handle, userId: uid);
      final u = p['user'];
      if (u is Map) me = Map<String, dynamic>.from(u);
      final ps = p['posts'];
      myPosts = ps is List ? ps : [];
      notifyListeners();
    } catch (_) {}
  }

  /// الإعجاب بيتقلب على الشاشة فوراً، والشبكة بعدها.
  Future<void> toggleLike(Map post) async {
    final before = Map<String, dynamic>.from(post);
    final liked = before['liked'] == true;
    final likes = ((before['likes'] ?? 0) as num) + (liked ? -1 : 1);
    mergePost({...before, 'liked': !liked, 'likes': likes < 0 ? 0 : likes});
    try {
      final res = await Api.action(before['id'].toString(), 'like', userId: uid);
      final p = res['post'];
      if (p is Map) mergePost(Map<String, dynamic>.from(p));
    } catch (_) {
      mergePost(before);
    }
  }

  /// الحفظ كمان فوري على الشاشة.
  Future<void> toggleSave(Map post) async {
    final before = Map<String, dynamic>.from(post);
    final saved = before['saved'] == true;
    final saves = ((before['saves'] ?? before['savedCount'] ?? 0) as num) + (saved ? -1 : 1);
    mergePost({...before, 'saved': !saved, 'saves': saves < 0 ? 0 : saves});
    try {
      final res = await Api.action(before['id'].toString(), 'save', userId: uid);
      final p = res['post'];
      if (p is Map) mergePost(Map<String, dynamic>.from(p));
    } catch (_) {
      mergePost(before);
    }
  }

  Future<void> likeComment(Map post, String commentId) async {
    final res = await Api.commentLike(post['id'].toString(), commentId, uid);
    final p = res['post'];
    if (p is Map) mergePost(Map<String, dynamic>.from(p));
  }

  Future<void> deleteComment(Map post, String commentId) async {
    final res = await Api.deleteComment(post['id'].toString(), commentId, uid);
    final p = res['post'];
    if (p is Map) mergePost(Map<String, dynamic>.from(p));
  }

  Future<void> replyToComment(Map post, String commentId, String text) async {
    final res = await Api.replyComment(post['id'].toString(), commentId, text, uid);
    final p = res['post'];
    if (p is Map) mergePost(Map<String, dynamic>.from(p));
  }

  Future<void> share(Map post) async {
    try {
      final res = await Api.action(post['id'].toString(), 'share', userId: uid);
      _merge(res);
    } catch (_) {}
  }

  Future<void> view(Map post) async {
    try {
      final res = await Api.action(post['id'].toString(), 'view', userId: uid);
      _merge(res);
    } catch (_) {}
  }

  Future<List<dynamic>> comments(Map post) async {
    final res = await Api.action(post['id'].toString(), 'comments', userId: uid);
    final p = res['post'];
    if (p is Map && p['commentList'] is List) return p['commentList'] as List;
    return [];
  }

  Future<void> addComment(Map post, String text) async {
    final res = await Api.action(post['id'].toString(), 'comment', userId: uid, text: text);
    _merge(res);
  }

  void _merge(Map<String, dynamic> res) {
    final p = res['post'];
    if (p is! Map) return;
    final updated = Map<String, dynamic>.from(p);
    for (var i = 0; i < posts.length; i++) {
      final cur = posts[i];
      if (cur is Map && cur['id'] == updated['id']) {
        posts[i] = updated;
      }
    }
    for (var i = 0; i < myPosts.length; i++) {
      final cur = myPosts[i];
      if (cur is Map && cur['id'] == updated['id']) {
        myPosts[i] = updated;
      }
    }
    notifyListeners();
  }

  /// تحديث نسخة الفيديو بعد تعديل/خصوصية.
  void mergePost(Map<String, dynamic> updated) {
    for (var i = 0; i < posts.length; i++) {
      final cur = posts[i];
      if (cur is Map && cur['id'] == updated['id']) posts[i] = updated;
    }
    for (var i = 0; i < myPosts.length; i++) {
      final cur = myPosts[i];
      if (cur is Map && cur['id'] == updated['id']) myPosts[i] = updated;
    }
    notifyListeners();
  }

  void removePost(String id) {
    posts = posts.where((p) => !(p is Map && p['id'] == id)).toList();
    myPosts = myPosts.where((p) => !(p is Map && p['id'] == id)).toList();
    notifyListeners();
  }

  void pushPost(Map<String, dynamic> post) {
    posts = [post, ...posts];
    myPosts = [post, ...myPosts];
    notifyListeners();
  }
}
