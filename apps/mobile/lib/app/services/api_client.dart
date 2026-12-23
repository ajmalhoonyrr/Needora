import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Talks to the Needora FastAPI backend.
///
/// Base url comes from `--dart-define=API_BASE_URL=...`. The default works for a
/// phone on USB after `adb reverse tcp:8000 tcp:8000`, and for the emulator use
/// `http://10.0.2.2:8000`.
class ApiClient {
  ApiClient(this._prefs, {http.Client? client}) : _http = client ?? _newClient();

  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');
  static const _tokenKey = 'access_token';

  // The server closes a quiet connection after 5 seconds. Dart keeps it for
  // 15, so the next tap used a dead connection and showed "No connection".
  static http.Client _newClient() => IOClient(HttpClient()..idleTimeout = const Duration(seconds: 3));

  final SharedPreferences? _prefs;

  /// Tests pass a fake client here, the app uses a normal one.
  final http.Client _http;

  /// Called when the server says the token is no longer valid.
  void Function()? onSignedOut;

  String? get token => _prefs?.getString(_tokenKey);
  bool get hasToken => token != null && token!.isNotEmpty;

  Future<void> saveToken(String value) async => _prefs?.setString(_tokenKey, value);
  Future<void> clearToken() async => _prefs?.remove(_tokenKey);

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = query?.map((k, v) => MapEntry(k, '$v'))?..removeWhere((k, v) => v == 'null');
    return Uri.parse('$baseUrl/api/v1$path').replace(queryParameters: (params?.isEmpty ?? true) ? null : params);
  }

  Map<String, String> _headers([Map<String, String>? extra]) => {
        'Content-Type': 'application/json',
        // shown in the "Active devices" list
        'X-Device-Name': Platform.isIOS ? 'iPhone' : 'Android phone',
        if (hasToken) 'Authorization': 'Bearer $token',
        ...?extra,
      };

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers()));

  Future<dynamic> post(String path, [Object? body, Map<String, String>? headers]) =>
      _send(() => _http.post(_uri(path), headers: _headers(headers), body: jsonEncode(body ?? {})));

  Future<dynamic> patch(String path, Object? body) =>
      _send(() => _http.patch(_uri(path), headers: _headers(), body: jsonEncode(body ?? {})));

  Future<dynamic> put(String path, Object? body) =>
      _send(() => _http.put(_uri(path), headers: _headers(), body: jsonEncode(body ?? {})));

  Future<dynamic> delete(String path) => _send(() => _http.delete(_uri(path), headers: _headers()));

  Future<dynamic> _send(Future<http.Response> Function() call) async {
    http.Response res;
    try {
      res = await call().timeout(const Duration(seconds: 20));
    } on SocketException {
      throw const ApiException(0, 'OFFLINE', 'No connection. Check your internet and try again.');
    } on Exception {
      throw const ApiException(0, 'OFFLINE', 'Could not reach Needora. Please try again.');
    }
    final data = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final error = data is Map ? data['error'] as Map? : null;
    if (res.statusCode == 401 && hasToken) {
      await clearToken();
      onSignedOut?.call();
    }
    throw ApiException(
      res.statusCode,
      (error?['code'] ?? 'ERROR') as String,
      (error?['message'] ?? 'Something went wrong. Please try again.') as String,
    );
  }

  /// Uploads a file picked on the phone and returns its storage path,
  /// which is then sent with the job, document or message.
  Future<String> upload(File file, {required String purpose, required String contentType}) async {
    final target = await post('/uploads', {'purpose': purpose, 'content_type': contentType}) as Map;
    final headers = Map<String, String>.from(target['headers'] as Map? ?? {'Content-Type': contentType});
    final res = await _http.put(Uri.parse(target['upload_url'] as String), headers: headers, body: await file.readAsBytes());
    if (res.statusCode >= 300) {
      throw const ApiException(0, 'UPLOAD_FAILED', 'Upload failed. Please try again.');
    }
    return target['path'] as String;
  }

  static String contentTypeFor(String path) {
    final ext = path.split('.').last.toLowerCase();
    return switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'm4a' || 'aac' => 'audio/mp4',
      'pdf' => 'application/pdf',
      _ => 'image/jpeg',
    };
  }
}

class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message);

  final int status;
  final String code;
  final String message;

  @override
  String toString() => message;
}
