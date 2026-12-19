import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

const String kBase = 'https://warattel.ahmedghonim0007.workers.dev';

class ApiError implements Exception {
  final String message;
  ApiError(this.message);
  @override
  String toString() => message;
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
      throw ApiError('رد غير متوقع من الخادم');
    }
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiError('رد غير متوقع من الخادم');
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

  static Future<Map<String, dynamic>> follow(String from, String to) {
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
    final fields = <String, String>{
      'userId': userId,
      'title': title,
      'desc': desc,
      'tags': tags,
      'kind': kind,
      'duration': durationSec.toString(),
      'audioLabel': kind == 'adhan' ? 'أذان' : (kind == 'ibtihal' ? 'ابتهال' : 'تلاوة'),
      'audio': audioB64,
      'rms': rms.toStringAsFixed(5),
      'skin': skin.toStringAsFixed(3),
      'visibility': visibility,
    };

    const boundary = '----warattelFormBoundary7MA4YWxkTrZu0gW';
    final head = StringBuffer();
    fields.forEach((k, v) {
      head.write('--$boundary\r\n');
      head.write('Content-Disposition: form-data; name="$k"\r\n\r\n');
      head.write('$v\r\n');
    });

    final files = <(String, String, String, List<int>)>[];
    if (thumbBytes.isNotEmpty) files.add(('thumb', 'thumb.png', 'image/png', thumbBytes));

    final video = File(videoPath);
    final videoLen = await video.length();

    var thumbLen = 0;
    for (final f in files) {
      thumbLen += f.$4.length;
    }
    // حجم جسم الريكوست كامل قبل ما نبعته (عشان نقدر نعرض نسبة حقيقية)
    var total = utf8.encode(head.toString()).length;
    total += ('--$boundary\r\nContent-Disposition: form-data; name="video"; filename="video.mp4"\r\nContent-Type: video/mp4\r\n\r\n').length;
    total += videoLen + 2;
    for (final f in files) {
      total += ('--$boundary\r\nContent-Disposition: form-data; name="${f.$1}"; filename="${f.$2}"\r\nContent-Type: ${f.$3}\r\n\r\n').length;
      total += f.$4.length + 2;
    }
    total += ('--$boundary--\r\n').length;

    final client = http.Client();
    try {
      final req = http.StreamedRequest('POST', Uri.parse(kBase + '/api/upload'));
      req.headers['content-type'] = 'multipart/form-data; boundary=$boundary';
      req.contentLength = total;

      var sent = 0;
      void report(int n) {
        sent += n;
        if (onProgress != null && total > 0) onProgress((sent / total).clamp(0.0, 1.0));
      }

      final headBytes = utf8.encode(head.toString());
      req.sink.add(headBytes);
      report(headBytes.length);

      final videoHeader = utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="video"; filename="video.mp4"\r\nContent-Type: video/mp4\r\n\r\n');
      req.sink.add(videoHeader);
      report(videoHeader.length);

      await for (final chunk in video.openRead()) {
        req.sink.add(chunk);
        report(chunk.length);
      }
      req.sink.add([13, 10]);
      report(2);

      for (final f in files) {
        final h = utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="${f.$1}"; filename="${f.$2}"\r\nContent-Type: ${f.$3}\r\n\r\n');
        req.sink.add(h);
        report(h.length);
        req.sink.add(f.$4);
        report(f.$4.length);
        req.sink.add([13, 10]);
        report(2);
      }
      final tail = utf8.encode('--$boundary--\r\n');
      req.sink.add(tail);
      report(tail.length);
      await req.sink.close();

      final streamed = await client.send(req).timeout(const Duration(minutes: 5));
      final r = await http.Response.fromStream(streamed);
      return _decode(r);
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError('الرفع فشل — اتأكد من الاتصال وجرب تاني');
    } finally {
      client.close();
    }
  }
}
