import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/network/api_client.dart';
import 'package:deevotics_one/features/shipment_detail/shipment_detail_injections.dart';
import 'package:deevotics_one/features/shipment_detail/presentation/views/shipment_detail_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  String shipment = 'PENDING', package = 'PACKING';
  String? blocker;
  int count = 1;
  Response _response(String path, dynamic data) => Response(
    requestOptions: RequestOptions(path: path),
    data: {'success': true, 'message': 'OK', 'statusCode': 200, 'data': data},
  );

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (path == '/api/packages/') {
      return _response(path, [
        {
          'id': 'p',
          'packageCode': 'PKG-0001',
          'packageNumber': 1,
          'itemsCount': 1,
          'status': package,
        },
        for (int i = 2; i <= count; i++)
          {
            'id': 'p$i',
            'packageCode': 'PKG-${i.toString().padLeft(4, '0')}',
            'packageNumber': i,
            'hardwareCount': 2,
            'status': 'LOADED',
          },
      ]);
    }
    return _response(path, {
      'id': 's',
      'shipmentNo': 'SHIP-0001',
      'orderId': 'o',
      'status': shipment,
      'dispatchBlocker': blocker,
      'createdAt': '2026-10-10',
      'updatedAt': '2026-10-10',
      'order': {
        'id': 'o',
        'customer': {'id': 'c', 'name': 'Test'},
        'project': null,
      },
    });
  }

  @override
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    if (path == '/api/packages/p/pack') {
      package = 'PACKED';
    } else if (path == '/api/shipments/s/dispatch') {
      shipment = 'DISPATCHED';
    } else {
      throw StateError(path);
    }
    return _response(path, null);
  }
}

void main() {
  late _Api api;
  setUp(() async {
    api = _Api();
    sl.registerSingleton<ApiClient>(api);
    await initShipmentDetail();
  });
  tearDown(() => sl.reset());
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ShipmentDetailPage(shipmentId: 's')),
    );
    await tester.pumpAndSettle();
    expect(find.text('PKG-0001'), findsOneWidget);
  }

  Future<void> confirm(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('Packing a draft refreshes the next action', (tester) async {
    await open(tester);
    await confirm(tester, 'Mark as Packed');
    expect(find.text('Mark as Loaded'), findsOneWidget);
    expect(find.byTooltip('Edit PKG-0001'), findsNothing);
  });
  testWidgets('Dispatch remains disabled if a piece is missing', (
    tester,
  ) async {
    api.package = 'LOADED';
    api.blocker = 'One piece missing';
    await open(tester);
    expect(find.text('One piece missing'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Dispatch Shipment'),
          )
          .onPressed,
      isNull,
    );
  });
  testWidgets('Dispatch locks package changes and shows transit action', (
    tester,
  ) async {
    api.package = 'LOADED';
    await open(tester);
    await confirm(tester, 'Dispatch Shipment');
    expect(find.text('Create Package'), findsNothing);
    expect(find.text('Remove from Shipment'), findsNothing);
    expect(find.text('Mark as In Transit'), findsOneWidget);
  });

  for (final width in [360.0, 1280.0]) {
    testWidgets('Shipment layout and package filters at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await open(tester);
      expect(find.text('SHIP-0001'), findsOneWidget);
      if (width < 600) {
        await tester.tap(find.text('Delivery details'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Delivery address'), findsOneWidget);
      await tester.ensureVisible(find.text('Loaded (0)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loaded (0)'));
      await tester.pumpAndSettle();
      expect(find.text('PKG-0001'), findsNothing);
      await tester.tap(find.text('All (1)'));
      await tester.pumpAndSettle();
      expect(find.text('PKG-0001'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Search spans pages and combines with status filters', (
    tester,
  ) async {
    api.count = 12;
    await open(tester);
    expect(find.text('PKG-0012'), findsNothing);
    final next = find.byTooltip('Next page');
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('PKG-0012'), findsOneWidget);
    final search = find.byType(TextField);
    await tester.ensureVisible(search);
    await tester.enterText(search, 'pkg-0001');
    await tester.pumpAndSettle();
    expect(find.text('PKG-0001'), findsOneWidget);
    expect(find.text('11 of 12 loaded'), findsOneWidget);
    await tester.ensureVisible(find.text('Loaded (11)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loaded (11)'));
    await tester.pumpAndSettle();
    expect(find.text('No matches · Show all packages'), findsOneWidget);
  });
}
