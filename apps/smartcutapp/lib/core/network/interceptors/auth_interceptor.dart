import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage);
  final FlutterSecureStorage storage;
  final _tokens = <bool, String>{};
  final _timers = <bool, Timer>{};
  void Function(bool platform)? onExpired;

  String _prefix(bool platform) => platform ? 'platform_auth' : 'auth';

  Future<void> restoreToken() async {
    for (final platform in [false, true]) {
      final token = await storage.read(
        key: '${_prefix(platform)}_access_token',
      );
      if (token != null) _schedule(platform, token);
    }
    await storage.delete(key: 'auth_active_company_id');
  }

  bool hasSession(bool platform) => _tokens.containsKey(platform);

  void _schedule(bool platform, String token) {
    _timers.remove(platform)?.cancel();
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
      );
      final remaining = DateTime.fromMillisecondsSinceEpoch(
        (payload['exp'] as int) * 1000,
      ).difference(DateTime.now());
      if (remaining <= Duration.zero) return;
      _tokens[platform] = token;
      _timers[platform] = Timer(remaining, () => _expire(platform));
    } on FormatException {
      _tokens.remove(platform);
    } on RangeError {
      _tokens.remove(platform);
    } on TypeError {
      _tokens.remove(platform);
    }
  }

  Future<void> setAccessToken(String token, {bool platform = false}) async {
    await storage.write(key: '${_prefix(platform)}_access_token', value: token);
    _schedule(platform, token);
  }

  Future<void> clearToken({bool platform = false}) async {
    _tokens.remove(platform);
    _timers.remove(platform)?.cancel();
    await Future.wait([
      for (final key in [
        'access_token',
        'token_type',
        'user_name',
        'user_email',
        'user_role',
      ])
        storage.delete(key: '${_prefix(platform)}_$key'),
    ]);
  }

  Future<void> _expire(bool platform) async {
    await clearToken(platform: platform);
    onExpired?.call(platform);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.uri.path;
    final token = _tokens[path.startsWith('/api/platform/')];
    if (token != null && !path.endsWith('/auth/login')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final data = err.response?.data;
    final platform = err.requestOptions.uri.path.startsWith('/api/platform/');
    final token = _tokens[platform];
    if (token != null &&
        err.requestOptions.headers['Authorization'] == 'Bearer $token' &&
        (err.response?.statusCode == 401 ||
            (err.response?.statusCode == 403 &&
                data is Map &&
                data['message'] == 'Company is inactive'))) {
      unawaited(_expire(platform));
    }
    handler.next(err);
  }
}
