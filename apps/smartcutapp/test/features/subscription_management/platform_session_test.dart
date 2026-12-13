import 'dart:convert';

import 'package:deevotics_one/core/network/interceptors/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Secure sessions survive restoration and clear independently', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 600;
    final payload = base64Url.encode(utf8.encode(jsonEncode({'exp': exp})));
    final company = 'header.$payload.company';
    final platform = 'header.$payload.platform';
    const storage = FlutterSecureStorage();
    final auth = AuthInterceptor(storage);
    await auth.setAccessToken(company);
    await auth.setAccessToken(platform, platform: true);
    final restored = AuthInterceptor(storage);
    await restored.restoreToken();
    String? header(String path) {
      final options = RequestOptions(path: path);
      restored.onRequest(options, RequestInterceptorHandler());
      return options.headers['Authorization'] as String?;
    }

    expect(header('/api/platform/companies'), 'Bearer $platform');
    expect(header('/api/orders'), 'Bearer $company');
    expect(header('/api/platform/auth/login'), isNull);
    await restored.clearToken(platform: true);
    expect(header('/api/platform/companies'), isNull);
    expect(header('/api/users'), 'Bearer $company');
    await restored.clearToken();
    await auth.clearToken();
    await auth.clearToken(platform: true);
  });
}
