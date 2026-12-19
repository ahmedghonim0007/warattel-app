import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

const String kBase = 'https://warattel.ahmedghonim0007.workers.dev';

class ApiError implements Exception {
  final String message;
  ApiError(this.message);
  @override
  String toString() => message;
}

/// الخادم بيرجّع صورة الحساب باسم picture، والتطبيق بيقراها avatar — نوحّدها هنا.
Map<String, dynamic> _norm(Map<String, dynamic> m) {
  if (m.containsKey('picture') && !m.containsKey('avatar')) {
    m['avatar'] = (m['picture'] ?? '').toString();
  }
  for (final k in ['user', 'me', 'author', 'post', 'posts']) {
    final v = m[k];
    if (v is Map) m[k] = _norm(Map<String, dynamic>.from(v));
    if (v is List) {
      m[k] = v.map((e) => e is Map ? _norm(Map<String, dynamic>.from(e)) : e).toList();
    }
  }
  return m;
}

class Api {
  static Uri _uri(String path, [Map<String, String>? q]) {
    final base = Uri.parse(kBase + path);
    if (q == null || q.isEmpty) return base;
    return base.replace(queryParameters: q);
  }

  static Map<String, dynamic> _decode(http.Response r) {
    final body = utf8.decode(r.bodyBytes);
    dynamic data;
    try {
      data = jsonDecode(body);
    } catch (_) {
      throw ApiError('حصلت مشكلة في السيرفر، جرّب تاني');
    }
    if (data is Map) return _norm(Map<String, dynamic>.from(data));
    throw ApiError('حصلت مشكلة في السيرفر، جرّب تاني');
  }

  static Future<Map<String, dynamic>> _get(String path, [Map<String, String>? q]) async {
    try {
      final r = await http.get(_uri(path, q)).timeout(const Duration(seconds: 25));
      return _decode(r);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    try {
      final r = await http
          .post(_uri(path), headers: {'content-type': 'application/json'}, body: jsonEncode(body))
          .timeout(const Duration(seconds: 25));
      return _decode(r);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<List<dynamic>> feed({String tab = 'foryou', String userId = ''}) async {
    final d = await _get('/api/feed', {'tab': tab, 'userId': userId});
    final posts = d['posts'];
    return posts is List ? posts : <dynamic>[];
  }

  static Future<Map<String, dynamic>> createUser({
    String? id,
    String? name,
    String? country,
    String? bio,
  }) {
    return _post('/api/user', {
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (country != null) 'country': country,
      if (bio != null) 'bio': bio,
    });
  }

  static Future<Map<String, dynamic>> profile(String handle, {String userId = ''}) {
    return _get('/api/user/${Uri.encodeComponent(handle)}', {'userId': userId});
  }

  static Future<Map<String, dynamic>> updateUser({
    required String id,
    String? name,
    String? handle,
    String? bio,
    String? picture,
    String? country,
    String? googleSub,
    String? birthDate,
    String? gender,
    String? link,
    String? cover,
    double? coverScale,
    double? coverOffsetX,
    double? coverOffsetY,
    List<String>? kinds,
  }) {
    return _post('/api/user', {
      'id': id,
      if (name != null) 'name': name,
      if (handle != null) 'handle': handle,
      if (bio != null) 'bio': bio,
      if (picture != null) 'picture': picture,
      if (country != null) 'country': country,
      if (googleSub != null) 'googleSub': googleSub,
      if (birthDate != null) 'birthDate': birthDate,
      if (gender != null) 'gender': gender,
      if (link != null) 'link': link,
      if (cover != null) 'cover': cover,
      if (coverScale != null) 'coverScale': coverScale,
      if (coverOffsetX != null) 'coverOffsetX': coverOffsetX,
      if (coverOffsetY != null) 'coverOffsetY': coverOffsetY,
      if (kinds != null) 'kinds': kinds,
    });
  }

  static Future<Map<String, dynamic>> userByGoogle(String sub) {
    return _get('/api/user/google/' + Uri.encodeComponent(sub));
  }

  static Future<String> uploadAvatar(List<int> bytes, String filename, {String userId = ''}) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/avatar'));
      req.fields['userId'] = userId;
      req.files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename, contentType: MediaType('image', 'jpeg')));
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 60)));
      final d = _decode(res);
      final url = (d['url'] ?? '').toString();
      if (url.isEmpty) {
        final code = (d['error'] ?? '').toString();
        throw ApiError(code.isEmpty ? 'upload_failed' : code);
      }
      return url;
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> commentLike(String postId, String commentId, String userId) {
    return _post('/api/post/' + postId + '/comment_like', {'userId': userId, 'commentId': commentId});
  }

  static Future<Map<String, dynamic>> replyComment(String postId, String commentId, String text, String userId) {
    return _post('/api/post/' + postId + '/reply', {'userId': userId, 'commentId': commentId, 'text': text});
  }

  static Future<Map<String, dynamic>> deleteComment(String postId, String commentId, String userId) {
    return _post('/api/post/' + postId + '/delete_comment', {'userId': userId, 'commentId': commentId});
  }

  static Future<Map<String, dynamic>> sendMessage(String from, String to, String text) {
    return _post('/api/message', {'from': from, 'to': to, 'text': text});
  }

  static Future<Map<String, dynamic>> wallet(String userId) {
    return _get('/api/wallet', {'userId': userId});
  }

  static Future<Map<String, dynamic>> redeemCode(String userId, String code) {
    return _post('/api/store/redeem', {'userId': userId, 'code': code});
  }

  static Future<Map<String, dynamic>> notifs(String userId) {
    return _get('/api/notifs', {'userId': userId});
  }

  static Future<Map<String, dynamic>> notifsSeen(String userId, {List<String> ids = const [], bool all = false}) {
    return _post('/api/notifs/seen', {'userId': userId, 'ids': ids, 'all': all});
  }

  static Future<Map<String, dynamic>> liveStart(String userId, {String title = '', String kind = 'tilawa'}) {
    return _post('/api/live/start', {'userId': userId, 'title': title, 'kind': kind});
  }

  static Future<Map<String, dynamic>> liveEnd(String userId) {
    return _post('/api/live/end', {'userId': userId});
  }

  static Future<List<dynamic>> liveActive() async {
    final d = await _get('/api/live/active');
    final l = d['lives'];
    return l is List ? l : <dynamic>[];
  }

  static Future<Map<String, dynamic>> liveState({String handle = '', String userId = ''}) {
    return _get('/api/live/state', {'handle': handle, 'userId': userId});
  }

  static Future<Map<String, dynamic>> liveSignal(String from, String to, Map<String, dynamic> data) {
    return _post('/api/live/signal', {'from': from, 'to': to, 'data': data});
  }

  static Future<List<dynamic>> liveSignals(String userId, int since) async {
    final d = await _get('/api/live/signal', {'userId': userId, 'since': '$since'});
    final l = d['messages'];
    return l is List ? l : <dynamic>[];
  }

  static Future<Map<String, dynamic>> liveRequest(String userId, String hostId, String role) {
    return _post('/api/live/request', {'userId': userId, 'hostId': hostId, 'role': role});
  }

  static Future<List<dynamic>> liveRequests(String hostId) async {
    final d = await _get('/api/live/requests', {'hostId': hostId});
    final l = d['requests'];
    return l is List ? l : <dynamic>[];
  }

  static Future<Map<String, dynamic>> liveApprove(String hostId, String userId, String role) {
    return _post('/api/live/approve', {'hostId': hostId, 'userId': userId, 'role': role});
  }

  static Future<Map<String, dynamic>> liveRemove(String hostId, String userId) {
    return _post('/api/live/remove', {'hostId': hostId, 'userId': userId});
  }

  static Future<String> liveAudioUpload(List<int> bytes, String filename, String userId) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/live/audio'));
      req.fields['userId'] = userId;
      req.files.add(http.MultipartFile.fromBytes('audio', bytes, filename: filename, contentType: MediaType('audio', 'mpeg')));
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 90)));
      final d = _decode(res);
      final url = (d['url'] ?? '').toString();
      if (url.isEmpty) throw ApiError((d['error'] ?? 'upload_failed').toString());
      return url;
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> liveAudioPlay(String userId, String url, String title) {
    return _post('/api/live/audio/play', {'userId': userId, 'url': url, 'title': title});
  }

  static Future<Map<String, dynamic>> liveAudioStop(String userId) {
    return _post('/api/live/audio/stop', {'userId': userId});
  }

  static Future<Map<String, dynamic>> liveMute(String hostId, String userId, bool muted) {
    return _post('/api/live/mute', {'hostId': hostId, 'userId': userId, 'muted': muted});
  }

  static Future<Map<String, dynamic>> liveMode(String hostId, String userId, String role) {
    return _post('/api/live/mode', {'hostId': hostId, 'userId': userId, 'role': role});
  }

  static Future<Map<String, dynamic>> liveJoin(String userId, String hostId) {
    return _post('/api/live/join', {'userId': userId, 'hostId': hostId});
  }

  static Future<Map<String, dynamic>> liveComment(String userId, String hostId, String text) {
    return _post('/api/live/comment', {'userId': userId, 'hostId': hostId, 'text': text});
  }

  static Future<Map<String, dynamic>> inbox(String userId) {
    return _get('/api/inbox', {'userId': userId});
  }

  static Future<List<dynamic>> messages(String userId, String with_) async {
    final d = await _get('/api/messages', {'userId': userId, 'with': with_});
    final list = d['messages'];
    return list is List ? list : [];
  }

  static Future<Map<String, dynamic>> setVisibility(String postId, String userId, String visibility) {
    return _post('/api/post/' + postId + '/visibility', {'userId': userId, 'visibility': visibility});
  }

  static Future<Map<String, dynamic>> deletePost(String postId, String userId) {
    return _post('/api/post/' + postId + '/delete', {'userId': userId});
  }

  static Future<Map<String, dynamic>> editPost(String postId, String userId, {String? title, String? desc, List<int>? thumb}) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/post/' + postId + '/edit'));
      req.fields['userId'] = userId;
      if (title != null) req.fields['title'] = title;
      if (desc != null) req.fields['desc'] = desc;
      if (thumb != null) {
        req.files.add(http.MultipartFile.fromBytes('thumb', thumb, filename: 'thumb.jpg', contentType: MediaType('image', 'jpeg')));
      }
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 90)));
      return _decode(res);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> report(String postId, String userId, String reason, String note, {List<int>? photo, String commentId = ''}) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/report'));
      req.fields['userId'] = userId;
      req.fields['postId'] = postId;
      req.fields['reason'] = reason;
      req.fields['note'] = note;
      if (commentId.isNotEmpty) req.fields['commentId'] = commentId;
      if (photo != null) {
        req.files.add(http.MultipartFile.fromBytes('photo', photo, filename: 'report.jpg', contentType: MediaType('image', 'jpeg')));
      }
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 90)));
      return _decode(res);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> reportProfile(String profileId, String userId, String reason, String note, {List<int>? photo}) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/report'));
      req.fields['userId'] = userId;
      req.fields['profileId'] = profileId;
      req.fields['reason'] = reason;
      req.fields['note'] = note;
      if (photo != null) {
        req.files.add(http.MultipartFile.fromBytes('photo', photo, filename: 'report.jpg', contentType: MediaType('image', 'jpeg')));
      }
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 90)));
      return _decode(res);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('مفيش اتصال بالإنترنت');
    }
  }

  static Future<Map<String, dynamic>> action(String postId, String action, {String userId = '', String? text}) {
    return _post('/api/post/$postId/$action', {
      'userId': userId,
      if (text != null) 'text': text,
    });
  }

  static Future<Map<String, dynamic>> likers(String handle) {
    return _get('/api/user/${Uri.encodeComponent(handle)}/likers');
  }

  static Future<Map<String, dynamic>> followers(String handle, {String q = '', String viewerId = ''}) {
    final query = <String, String>{};
    if (q.trim().isNotEmpty) query['q'] = q.trim();
    if (viewerId.isNotEmpty) query['userId'] = viewerId;
    return _get('/api/user/${Uri.encodeComponent(handle)}/followers', query.isEmpty ? null : query);
  }

  static Future<Map<String, dynamic>> classify(String audioB64) {
    return _post('/api/classify', {'audio': audioB64});
  }

  static Future<Map<String, dynamic>> setPrivate(String userId, bool value) {
    return _post('/api/privacy', {'userId': userId, 'private': value});
  }

  static Future<Map<String, dynamic>> follow(String from, String to) async {
    // مفيش متابعة لنفسك
    if (from.isEmpty || to.isEmpty || from == to) return {'following': false};
    return _post('/api/follow', {'from': from, 'to': to});
  }

  static Future<Map<String, dynamic>> search(String q, {String userId = ''}) {
    return _get('/api/search', {'q': q, 'userId': userId});
  }

  static Future<List<dynamic>> saved({String userId = ''}) async {
    final d = await _get('/api/saved', {'userId': userId});
    final posts = d['posts'];
    return posts is List ? posts : <dynamic>[];
  }

  static Future<Map<String, dynamic>> upload({
    required String userId,
    required String videoPath,
    required String title,
    required String desc,
    required String tags,
    required String kind,
    required int durationSec,
    required List<int> thumbBytes,
    String visibility = 'all',
    required String audioB64,
    required double rms,
    required double skin,
    void Function(double)? onProgress,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse(kBase + '/api/upload'));
    req.fields['userId'] = userId;
    req.fields['title'] = title;
    req.fields['desc'] = desc;
    req.fields['tags'] = tags;
    req.fields['kind'] = kind;
    req.fields['duration'] = durationSec.toString();
    req.fields['audioLabel'] = kind == 'adhan' ? 'أذان' : (kind == 'ibtihal' ? 'ابتهال' : 'تلاوة');
    req.fields['audio'] = audioB64;
    req.fields['rms'] = rms.toStringAsFixed(5);
    req.fields['skin'] = skin.toStringAsFixed(3);
    req.fields['visibility'] = visibility;
    req.files.add(await http.MultipartFile.fromPath(
      'video',
      videoPath,
      contentType: MediaType('video', 'mp4'),
    ));
    if (thumbBytes.isNotEmpty) {
      req.files.add(http.MultipartFile.fromBytes(
        'thumb',
        thumbBytes,
        filename: 'thumb.png',
        contentType: MediaType('image', 'png'),
      ));
    }
    try {
      final streamed = await req.send().timeout(const Duration(minutes: 4));
      final r = await http.Response.fromStream(streamed);
      return _decode(r);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('الرفع فشل — اتأكد من الاتصال وجرب تاني');
    }
  }
}
