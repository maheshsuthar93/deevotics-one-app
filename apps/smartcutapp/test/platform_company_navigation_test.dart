import 'dart:convert';

import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/network/interceptors/auth_interceptor.dart';
import 'package:deevotics_one/core/router/route_config.dart';
import 'package:deevotics_one/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Super Admin returns from users and factories through company details without a company session',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      FlutterSecureStorage.setMockInitialValues({});
      await init();
      addTearDown(() => sl.reset());
      final auth = sl<AuthInterceptor>();
      final payload = base64Url.encode(
        utf8.encode(
          jsonEncode({
            'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 600,
          }),
        ),
      );
      await auth.setAccessToken('header.$payload.platform', platform: true);
      final requests = <String>[];
      const company = {
        'id': 'test-id',
        'name': 'Test Industries',
        'createdAt': '2026-12-01T12:00:00Z',
      };
      sl<Dio>().interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.path);
            final data = switch (options.path) {
              '/api/platform/auth/me' => {'role': 'SUPER_ADMIN'},
              '/api/platform/companies' => [company],
              '/api/platform/companies/test-id' => company,
              _ => [],
            };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'statusCode': 200,
                  'message': 'ok',
                  'data': data,
                  'pagination': {
                    'page': 1,
                    'limit': 10,
                    'total': 0,
                    'totalPages': 0,
                  },
                },
              ),
            );
          },
        ),
      );
      const companies = '/platform/companies';
      const details = '$companies/test-id';
      Future<void> check(String path) async {
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, path);
        expect(auth.hasSession(true), isTrue);
        expect(auth.hasSession(false), isFalse);
      }

      router.go(companies);
      await tester.pumpWidget(const MyApp());
      await check(companies);
      await tester.tap(find.byTooltip('View company'));
      await check(details);
      final companyPanel = find.text('Company Information');
      final ownerPanel = find.text('Owner Details');
      final activityPanel = find.text('Activity');
      expect(
        tester.getTopLeft(companyPanel).dy,
        tester.getTopLeft(ownerPanel).dy,
      );
      expect(
        tester.getTopLeft(ownerPanel).dy,
        tester.getTopLeft(activityPanel).dy,
      );
      await tester.tap(find.text('Manage users'));
      await check('$details/users');
      await tester.tap(find.byTooltip('Back'));
      await check(details);
      await tester.tap(find.text('View factories'));
      await check('$details/factories');
      await tester.binding.handlePopRoute();
      await check(details);
      await tester.tap(find.byTooltip('Back'));
      await check(companies);
      expect(find.byTooltip('Back'), findsNothing);
      expect(requests, contains('/api/platform/companies/test-id/users'));
      expect(requests, contains('/api/platform/companies/test-id/factories'));
      router.go('$details/users');
      await check('$details/users');
      await tester.binding.handlePopRoute();
      await check(details);
      expect(requests, isNot(contains('/api/platform/auth/logout')));
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(ownerPanel).dy,
        greaterThan(tester.getTopLeft(companyPanel).dy),
      );
      expect(
        tester.getTopLeft(activityPanel).dy,
        greaterThan(tester.getTopLeft(ownerPanel).dy),
      );
      await auth.clearToken(platform: true);
    },
  );
}
