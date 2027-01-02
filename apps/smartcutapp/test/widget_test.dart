import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/router/route_config.dart';
import 'package:deevotics_one/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void expectLoginTypography(WidgetTester tester, String heading) {
  for (final label in [heading, 'Email Address *', 'Password *', 'Login']) {
    final finder = find.text(label);
    expect(finder, findsOneWidget);
    final text = tester.widget<Text>(finder);
    expect(
      (text.textSpan?.style ?? text.style)?.fontFamily,
      'Inter',
      reason: label,
    );
  }
  for (final field in tester.widgetList<EditableText>(
    find.byType(EditableText),
  )) {
    expect(field.style.fontFamily, 'Inter');
  }
}

void main() {
  testWidgets(
    'Login modes stay separate and protected routes require a session',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      await init();
      addTearDown(() => sl.reset());
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('Welcome back!'), findsOneWidget);
      expect(find.text('Super Admin Login'), findsNothing);
      expectLoginTypography(tester, 'Welcome back!');
      final email = tester.getCenter(find.byType(EditableText).first);
      expect(tester.getCenter(find.byType(Form)).dx, closeTo(1440 * .7, 2));
      expect(email.dy, closeTo(450, 80));
      tester.view.physicalSize = const Size(390, 420);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      for (final field in tester.widgetList<EditableText>(
        find.byType(EditableText),
      )) {
        expect(field.controller.text, isEmpty);
      }
      router.go('/platform/companies');
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/login?mode=platform',
      );
      expect(find.text('Super Admin Login'), findsOneWidget);
      expectLoginTypography(tester, 'Super Admin Login');
      router.go('/orders');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.toString(), '/login');
      expect(find.text('Welcome back!'), findsOneWidget);
    },
  );
}
