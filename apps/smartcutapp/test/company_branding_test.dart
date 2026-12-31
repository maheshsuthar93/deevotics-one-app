import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:convert';

import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/network/api_client.dart';
import 'package:deevotics_one/features/companies/companies_injections.dart';
import 'package:deevotics_one/features/companies/presentation/viewmodels/company_form_view_model.dart';
import 'package:deevotics_one/features/companies/presentation/views/branding_settings.dart';
import 'package:deevotics_one/features/companies/presentation/views/quotation_branding_fields.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const logo =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

class _Api extends Fake implements ApiClient {
  final company = <String, dynamic>{
    'id': 'co',
    'name': 'Example',
    'createdAt': '2026-12-31',
    'primaryColor': '#abc',
    'secondaryColor': '#123456',
    'quotationLogoUrl': logo,
  };
  String? path;
  dynamic payload;
  Response reply(String url, dynamic data) => Response(
    requestOptions: RequestOptions(path: url),
    data: {'success': true, 'statusCode': 200, 'message': 'ok', 'data': data},
  );
  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    expect(path, '/api/companies');
    return reply(path, [company]);
  }

  @override
  Future<Response> put(String path, {dynamic data}) async {
    this.path = path;
    payload = data;
    company.addAll(data);
    return reply(path, company);
  }

  @override
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => put(path, data: data);
}

void main() {
  late _Api api;
  setUp(() {
    api = _Api();
    sl.registerSingleton<ApiClient>(api);
    initCompanies();
  });
  tearDown(() => sl.reset());
  test('platform creation includes normalized colors and logo', () async {
    final draft = QuotationBrandingDraft(null)
      ..primary = 'abc'
      ..logo = logo;
    expect(
      await sl<CompanyFormViewModel>().save(
        company: null,
        name: 'Example',
        isActive: true,
        serviceType: '',
        ownerName: '',
        ownerEmail: '',
        ownerPhone: '',
        branding: draft.toJson(),
      ),
      isTrue,
    );
    expect(api.path, '/api/platform/companies');
    expect(api.payload['primaryColor'], '#AABBCC');
    expect(api.payload['quotationLogoUrl'], logo);
  });
  testWidgets('oversized PNG fits the PDF limit and preserves aspect ratio', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final random = math.Random(1);
      final paint = Paint();
      for (var i = 0; i < 40000; i++) {
        paint.color = Color(0xff000000 + random.nextInt(0x1000000));
        canvas.drawRect(
          Rect.fromLTWH((i % 400) * 2.0, (i ~/ 400) * 2.0, 2, 2),
          paint,
        );
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(800, 200);
      picture.dispose();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      expect(png!.lengthInBytes, greaterThan(59982));
      final url = await quotationLogoData(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
      expect(url.length, lessThanOrEqualTo(80000));
      final codec = await ui.instantiateImageCodec(
        base64Decode(url.split(',').last),
      );
      final result = (await codec.getNextFrame()).image;
      expect(result.width, 4 * result.height);
      result.dispose();
      codec.dispose();
    });
  });
  testWidgets('logo conversion preserves small PNGs and rejects non-images', (
    tester,
  ) async {
    await tester.runAsync(() async {
      expect(await quotationLogoData(base64Decode(logo.split(',').last)), logo);
      await expectLater(
        quotationLogoData(utf8.encode('invalid')),
        throwsFormatException,
      );
    });
  });
  testWidgets('admin validates, resets, saves and reloads company branding', (
    tester,
  ) async {
    const page = MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: BrandingSettings())),
    );
    Future<void> tap(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(page);
    await tester.pumpAndSettle();
    expect(find.text('#AABBCC'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'invalid');
    await tap('Save branding');
    expect(api.path, isNull);
    await tap('Reset colors to PDF defaults');
    await tap('Save branding');
    expect(api.path, '/api/companies/co');
    expect(api.payload, {
      'primaryColor': null,
      'secondaryColor': null,
      'quotationLogoUrl': logo,
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page);
    await tester.pumpAndSettle();
    expect(find.text('#AABBCC'), findsNothing);
    await tap('Remove logo');
    await tester.enterText(find.byType(EditableText).first, 'fed');
    await tap('Save branding');
    expect(api.payload, {
      'primaryColor': '#FFEEDD',
      'secondaryColor': null,
      'quotationLogoUrl': null,
    });
  });
}
