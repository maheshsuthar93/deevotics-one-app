import 'package:deevotics_one/core/core.dart' show AppTextStyle;
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:deevotics_one/core/auth/company_access.dart';
import 'package:deevotics_one/core/network/api_client.dart';
import 'package:dio/dio.dart' show Response, RequestOptions;

import 'package:go_router/go_router.dart';
import 'package:deevotics_one/core/router/route_config.dart'
    show QuotationDetailRoute, CreateQuotationRoute, EditQuotationRoute, router;
import 'package:deevotics_one/core/network/interceptors/auth_interceptor.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/core/enums/enums.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/quotations/data/quotation.dart';
import 'package:deevotics_one/features/quotations/data/quotation_repository.dart';
import 'package:deevotics_one/features/quotations/presentation/view_models/quotation_view_model.dart';
import 'package:deevotics_one/features/quotations/presentation/views/quotations_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    show FlutterSecureStorage;
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements QuotationRepository {
  @override
  Future<Json> read(String id) async => {
    'customers': [
      {'name': 'Buyer', 'id': 'buyer'},
    ],
  };
  @override
  Future<(List<Quotation>, int)> list(Json filters) async => (<Quotation>[], 0);
  @override
  Future<Json> post(String suffix, [Json? body]) async => {
    'items': [
      for (final i in body!['items'])
        <String, dynamic>{
          ...i,
          'billableQuantity': '80',
          'totalAmount': '144000',
        },
    ],
    'totalAmount': '144000',
  };
}

class _PagedRepository extends _Repository {
  @override
  Future<Json> edit(String id, Json body) async => {
    ...await read(id),
    'notes': 'Updated draft',
  };
  @override
  Future<Json> post(String suffix, [Json? body]) async =>
      suffix == '' ? read('row') : super.post(suffix, body);
  @override
  Future<(List<Quotation>, int)> list(Json filters) async {
    final page = filters['page'] as int;
    return (
      List.generate(
        page == 1 ? 15 : 1,
        (i) => Quotation(
          id: 'row',
          quotationNo: 'QT-${(page - 1) * 15 + i + 1}',
          status: 'DRAFT',
          quotationDate: '2026-01-01',
          totalAmount: '144000',
          customer: const {'name': 'Buyer'},
        ),
      ),
      16,
    );
  }

  @override
  Future<Json> read(String id) async {
    if (id == 'summary') {
      return {
        'total': 16,
        'counts': {'DRAFT': 16},
      };
    }
    if (id == 'options') return super.read(id);
    return {
      'id': 'row',
      'quotationNo': 'QT-16',
      'quotationDate': '2026-01-01',
      'customer': {'name': 'Buyer'},
      'customerId': 'buyer',
      'status': 'DRAFT',
      'interstate': false,
      'items': [
        {
          'name': 'Wardrobe',
          'unit': 'PCS',
          'quantity': '2',
          'discountType': 'NONE',
          'unitPrice': '72000',
          'taxRate': '0',
          'discountValue': '0',
        },
      ],
      'totalAmount': '144000',
      'discountValue': '0',
      'discountType': 'NONE',
    };
  }
}

class _PreviewSpy extends _Repository {
  int requests = 0;
  @override
  Future<Json> post(String suffix, [Json? body]) {
    requests++;
    return super.post(suffix, body);
  }
}

void main() {
  testWidgets(
    'shell back returns from detail to the same quotation list page',
    (tester) async {
      final inter = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
      await inter.load();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1100);
      addTearDown(tester.view.reset);
      FlutterSecureStorage.setMockInitialValues({'auth_user_role': 'ADMIN'});
      sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
      sl.registerSingleton<AuthInterceptor>(_Session());
      sl.registerSingleton<ApiClient>(_OrderAccess(true));
      final models = <QuotationViewModel>[];
      sl.registerFactory<QuotationViewModel>(() {
        final model = QuotationViewModel(
          _PagedRepository(),
          sl<FlutterSecureStorage>(),
        );
        models.add(model);
        return model;
      });
      addTearDown(() async {
        await companyAccess.refresh(_OrderAccess(false));
        await sl.reset();
      });
      router.go('/quotations');
      await tester.pumpWidget(
        MaterialApp.router(
          theme: ThemeData(fontFamily: AppTextStyle.fontFamily),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      final vm = models.first;
      expect(find.byTooltip('Back'), findsNothing);
      vm.page = 2;
      await vm.run(vm.load);
      await tester.pumpAndSettle();
      for (final w in [1440.0, 390.0]) {
        tester.view.physicalSize = Size(w, 844);
        await tester.pumpAndSettle();
        final row = find.text('QT-16');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        final list = find.byKey(const PageStorageKey('quotation-list'));
        final before = tester.getTopLeft(row) - tester.getTopLeft(list);
        await tester.tap(row);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(
          find.byType(QuotationsPage, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.byType(QuotationDetailPage), findsOneWidget);
        await tester.pumpAndSettle();
        final back = find.byTooltip('Back');
        expect(back, findsOneWidget);
        expect(find.text('Quotation Details'), findsOneWidget);
        expect(
          tester.getCenter(back).dy,
          lessThan(tester.getTopLeft(find.text('QT-16')).dy),
        );
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Quotation'), findsOneWidget);
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Quotation Details'), findsOneWidget);
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(vm.detail, isNull);
        expect(vm.page, 2);
        expect(vm.disposed, isFalse);
        expect(tester.getTopLeft(row) - tester.getTopLeft(list), before);
        expect(find.byType(RecordListToolbar), findsOneWidget);
        expect(back, findsNothing);
      }
    },
  );

  testWidgets(
    'preview waits for every item and accepts an explicit zero price',
    (tester) async {
      final repo = _PreviewSpy();
      final vm = QuotationViewModel(repo, const FlutterSecureStorage());
      addTearDown(vm.dispose);
      vm.edit();
      vm.items.add(vm.line());
      vm.draft['customerId'] = 'buyer';
      Future<void> update() async {
        vm.changed();
        await tester.pump(const Duration(milliseconds: 500));
      }

      await update();
      expect(repo.requests, 0);
      expect(vm.previewError, contains('item name'));
      vm.items.first['name'] = 'Cabinet';
      await update();
      expect(repo.requests, 0);
      expect(vm.previewError, contains('unit price'));
      vm.items.first['unitPrice'] = '0';
      await update();
      expect(repo.requests, 1);
      vm.items.add(vm.line());
      await update();
      expect(repo.requests, 1);
      expect(vm.preview, isNull);
      expect(vm.previewError, contains('Item 2'));
    },
  );

  test('quotation requests use calendar dates without a time or zone', () {
    final vm = QuotationViewModel(_Repository(), const FlutterSecureStorage());
    addTearDown(vm.dispose);
    vm.edit();
    expect(vm.payload['quotationDate'], matches(r'^\d{4}-\d{2}-\d{2}$'));
    expect(vm.payload['validUntil'], isNull);
    vm.draft['quotationDate'] = day(DateTime(2026, 1, 2, 23, 59));
    vm.draft['validUntil'] = day(DateTime(2026, 2, 3));
    expect(vm.payload['quotationDate'], '2026-01-02');
    expect(vm.payload['validUntil'], '2026-02-03');
    vm.edit({
      'quotationDate': '2026-01-02T00:00:00.000Z',
      'validUntil': '2026-02-03T00:00:00.000Z',
      'items': [],
    });
    expect(vm.payload['quotationDate'], '2026-01-02');
    expect(vm.payload['validUntil'], '2026-02-03');
  });

  testWidgets(
    'quotation table pages through remote results and opens detail and edit views',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      FlutterSecureStorage.setMockInitialValues({'auth_user_role': 'ADMIN'});
      sl.registerFactory<QuotationViewModel>(
        () => QuotationViewModel(
          _PagedRepository(),
          const FlutterSecureStorage(),
        ),
      );
      addTearDown(() => sl.reset());
      final routes = GoRouter(
        initialLocation: '/quotations',
        routes: [
          GoRoute(
            path: '/quotations',
            builder: (_, state) => const QuotationsPage(),
            routes: [
              _detailRoute(),
              GoRoute(
                path: 'edit-quotation/:id',
                builder: (context, state) =>
                    EditQuotationRoute(id: state.pathParameters['id']!)
                        .build(context, state),
              ),
            ],
          ),
        ],
      );
      addTearDown(routes.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: routes));
      await tester.pumpAndSettle();
      expect(find.byType(RecordListToolbar), findsOneWidget);
      expect(find.byType(DataTableWidget), findsOneWidget);
      expect(find.text('QT-1'), findsOneWidget);
      final next = find.byTooltip('Next page');
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('QT-16'), findsOneWidget);
      await tester.ensureVisible(find.text('QT-16'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('QT-16'));
      await tester.pumpAndSettle();
      expect(find.text('Customer information'), findsOneWidget);
      expect(find.byTooltip('Download PDF'), findsOneWidget);
      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Print'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      await tester.tap(find.text('Cancel quotation'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel quotation?'), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Customer information'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Customer information'), findsOneWidget);
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Wardrobe'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('Save draft'), findsNothing);
      expect(find.text('Updated draft'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('quotation access follows business roles', () {
    expect(moduleForPath('/quotations'), 'quotations');
    for (final role in [UserRole.sales, UserRole.manager, UserRole.admin]) {
      expect(canAccessModule(role, 'quotations'), isTrue);
      expect(
        canPerformModule(role, 'quotations', 'delete'),
        role == UserRole.admin,
      );
    }
    expect(canAccessModule(UserRole.operator, 'quotations'), isFalse);
  });
  testWidgets(
    'mobile editor keeps physical quantity separate from preview and omits computed amounts',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      FlutterSecureStorage.setMockInitialValues({'auth_user_role': 'ADMIN'});
      late QuotationViewModel vm;
      sl.registerFactory<QuotationViewModel>(
        () => vm = QuotationViewModel(
          _PagedRepository(),
          const FlutterSecureStorage(),
        ),
      );
      addTearDown(() => sl.reset());
      final routes = GoRouter(
        initialLocation: '/quotations',
        routes: [
          GoRoute(
            path: '/quotations',
            builder: (_, state) => const QuotationsPage(),
            routes: [
              _detailRoute(),
              GoRoute(
                path: 'create-quotation',
                builder: const CreateQuotationRoute().build,
              ),
            ],
          ),
        ],
      );
      addTearDown(routes.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: routes));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create quotation'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(RecordListToolbar), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordListToolbar), findsOneWidget);
      await tester.tap(find.text('Create quotation'));
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('Add item'),
          matching: find.bySubtype<TextButton>(),
        ),
        findsOneWidget,
      );
      vm.items.add(vm.line());
      vm.draft['customerId'] = 'buyer';
      vm.items.first.addAll({
        'unit': 'SQFT',
        'name': 'Wardrobe',
        'quantity': '2',
        'unitPrice': '1800',
        'measurement': '40',
        'totalAmount': '1',
      });
      vm.changed();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(vm.preview?['items'][0]['billableQuantity'], '80');
      expect(vm.payload['items'][0]['quantity'], '2');
      expect(vm.payload['items'][0].containsKey('totalAmount'), isFalse);
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      expect(find.text('Quotation information'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final editing in [false, true]) {
    testWidgets(
      'responsive ${editing ? "edit" : "create"} keeps data across breakpoints',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repo = _PagedRepository();
        final vm = QuotationViewModel(repo, const FlutterSecureStorage());
        sl.registerFactory<QuotationViewModel>(() => vm);
        addTearDown(() => sl.reset());
        await tester.pumpWidget(
          MaterialApp(
            home: QuotationsPage.editor(draftId: editing ? 'row' : null),
          ),
        );
        await tester.pumpAndSettle();
        final item = (await repo.read('row'))['items'][0];
        vm.draft.addAll({
          'customerId': 'buyer',
          'notes': 'Keep me',
          'termsAndConditions': 'Delivery',
          'discountType': 'PERCENTAGE',
          'discountValue': '5',
        });
        for (final length in [0, 1, 10, 50]) {
          vm.items.clear();
          for (var n = 0; n < length; n++) {
            vm.items.add({
              ...item as Json,
              'name': n == 0 ? 'Wardrobe' : 'Very long name ' * 10,
              'unitPrice': '999999999.99',
              'width': '1800',
              'height': '2400',
              'depth': '600',
            });
          }
          vm.changed();
          await tester.pump(const Duration(milliseconds: 500));
          for (final w in [360, 390, 600, 768, 900, 1024, 1200, 1440, 1920]) {
            tester.view.physicalSize = Size(
              w.toDouble(),
              w == 900
                  ? 1160
                  : w == 1024
                  ? 600
                  : 844,
            );
            await tester.pumpAndSettle();
            expect(find.text('Save draft'), findsOneWidget);
            expect(tester.takeException(), isNull);
            expect(vm.items.length, length);
            expect(vm.draft['notes'], 'Keep me');
          }
        }
        await tester.tap(find.text('Wardrobe'));
        await tester.pumpAndSettle();
        for (final w in [1440, 900, 600, 390, 360, 768]) {
          tester.view.physicalSize = Size(w.toDouble(), w == 768 ? 390 : 844);
          tester.view.viewInsets = FakeViewPadding(bottom: w == 360 ? 280 : 0);
          await tester.pumpAndSettle();
          expect(find.text('Update item'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byTooltip('Close dialog'));
        await tester.pumpAndSettle();
        expect(vm.items.length, 50);
      },
    );
  }
  testWidgets(
    'temporary line, add another, discard, duplicate, move and delete',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      final vm = QuotationViewModel(
        _PagedRepository(),
        const FlutterSecureStorage(),
      );
      sl.registerFactory<QuotationViewModel>(() => vm);
      addTearDown(() => sl.reset());
      await tester.pumpWidget(const MaterialApp(home: QuotationsPage.editor()));
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      final inputs = find.descendant(
        of: find.byType(Form).last,
        matching: find.byType(EditableText),
      );
      await tap(find.text('Add item'));
      await tap(find.text('Save & add another'));
      expect(find.text('Enter item name'), findsOneWidget);
      await tester.enterText(inputs.at(0), 'Chair');
      await tester.enterText(inputs.at(3), '100');
      await tap(find.text('Save & add another'));
      expect(vm.items.single['name'], 'Chair');
      await tester.enterText(inputs.first, 'Desk');
      await tester.enterText(inputs.at(3), '200');
      await tap(find.text('Add item').last);
      await tap(find.text('Chair'));
      await tester.enterText(inputs.first, 'Discard this');
      await tap(find.byTooltip('Close dialog'));
      await tap(find.text('Discard'));
      expect(vm.items.first['name'], 'Chair');
      await tap(find.byTooltip('Item 1 actions'));
      await tap(find.text('Move down'));
      expect(vm.items.first['name'], 'Desk');
      await tap(find.byTooltip('Item 1 actions'));
      await tap(find.text('Duplicate'));
      expect(vm.items.length, 3);
      await tap(find.byTooltip('Item 1 actions'));
      await tap(find.text('Delete'));
      await tap(find.text('Delete'));
      expect(vm.items.length, 2);
      vm.draft['customerId'] = 'buyer';
      vm.changed();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tap(find.text('Desk'));
      await tester.enterText(inputs.first, 'Desk updated');
      await tap(find.text('Update item'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(vm.items.first['name'], 'Desk updated');
      expect(vm.items.last['name'], 'Chair');
      await tap(find.text('Grand total'));
      expect(find.text('Quotation summary'), findsOneWidget);
      expect(find.text('Total tax'), findsOneWidget);
    },
  );
  testWidgets(
    'detail keeps its action bar and shows stored amounts across sizes',
    (tester) async {
      final (vm, repo) = await _detailFixture(tester);
      final quote = vm.detail!;
      final line = Json.of(quote['items'].first)
        ..addAll({
          'subtotal': '100',
          'discountAmount': '10',
          'allocatedDiscount': '5',
          'taxableAmount': '85',
          'taxRate': '18',
          'taxAmount': '15.30',
          'totalAmount': '100.30',
          'billableQuantity': '2',
          'description': 'Optional description',
          'width': '200',
        });
      quote.addAll({
        'customer': null,
        'quotationNo': "QT-${'9' * 36}",
        'interstate': true,
        'igstAmount': '15.30',
        'totalAmount': '100.30',
        'notes': 'Notes text',
        'termsAndConditions': 'Terms text',
      });
      for (final length in [0, 1, 10, 50]) {
        quote['items'] = List.generate(
          length,
          (i) => {
            ...line,
            'id': '$i',
            if (i > 0) 'name': 'A long item name ' * 12,
            if (i > 0) 'taxRate': '5',
          },
        );
        vm.refresh();
        for (final w in [360, 390, 600, 768, 900, 1024, 1200, 1440, 1920]) {
          tester.view.physicalSize = Size(w.toDouble(), w == 768 ? 390 : 920);
          tester.platformDispatcher.textScaleFactorTestValue =
              w == 360 || w == 600 ? 1.6 : 1;
          await tester.pumpAndSettle();
          expect(find.text('Mark as sent'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
      expect(find.text('IGST'), findsOneWidget);
      expect(find.text('₹90.00'), findsWidgets);
      await tester.tap(find.text('Wardrobe'));
      await tester.pumpAndSettle();
      expect(find.text('Allocated quote discount'), findsOneWidget);
      expect(find.text('Optional description'), findsOneWidget);
      expect(find.text('₹5.00'), findsWidgets);
      await tester.drag(find.text('Wardrobe'), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(find.text('Mark as sent').hitTestable(), findsOneWidget);
      expect(repo.calls, isEmpty);
    },
  );
  testWidgets(
    'mobile sheets and status permissions use existing action handlers',
    (tester) async {
      final (vm, repo) = await _detailFixture(tester);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> menu() => tap(find.byTooltip('More actions'));
      Future<void> close() => tap(find.byTooltip('Close dialog'));
      await tap(find.text('Breakdown'));
      expect(find.text('Pricing summary'), findsOneWidget);
      await close();
      await tap(find.text('Wardrobe'));
      expect(find.text('Final item total'), findsOneWidget);
      await close();
      final picker = FilePickerPlatform.instance;
      final fake = _PdfPicker();
      FilePickerPlatform.instance = fake;
      addTearDown(() => FilePickerPlatform.instance = picker);
      const channel = MethodChannel('net.nfet.printing');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'printPdf') {
          await messenger.handlePlatformMessage(
            channel.name,
            channel.codec.encodeMethodCall(
              MethodCall('onCompleted', {
                'job': call.arguments['job'],
                'completed': true,
              }),
            ),
            (_) {},
          );
        } else if (call.method == 'sharePdf') {
          expect(call.arguments['doc'], [37, 80, 68, 70]);
          expect(call.arguments['name'], 'QT-16.pdf');
        }
        return 1;
      });
      await tap(find.byTooltip('Download PDF'));
      expect(fake.saved, 'QT-16.pdf');
      for (final action in ['Print', 'Share']) {
        await menu();
        await tap(find.text(action));
      }
      expect(repo.calls, ['pdf/row', 'pdf/row', 'pdf/row']);
      expect(calls, containsAllInOrder(['printPdf', 'sharePdf']));
      expect(vm.error, isNull);
      vm.admin = false;
      vm.refresh();
      await tester.pumpAndSettle();
      await menu();
      expect(find.text('Delete draft'), findsNothing);
      await tap(find.text('Duplicate'));
      await tap(find.text('Duplicate'));
      expect(repo.calls.last, '/row/duplicate');
      await tap(find.text('Mark as sent').last);
      await tap(find.text('Mark as sent').last);
      expect(repo.calls.last, '/row/send');
      expect(find.text('Approve'), findsOneWidget);
      await menu();
      expect(find.text('Reject'), findsOneWidget);
      await tap(find.text('Cancel quotation'));
      await tap(find.text('Cancel quotation'));
      expect(repo.calls.last, '/row/cancel');
      for (final status in [
        'APPROVED',
        'REJECTED',
        'EXPIRED',
        'CANCELLED',
        'CONVERTED',
      ]) {
        vm.detail!['status'] = status;
        vm.refresh();
        await tester.pumpAndSettle();
        expect(find.text('Edit'), findsNothing);
        expect(find.text('Convert to order'), findsNothing);
        await menu();
        expect(
          find.text('Cancel quotation'),
          status == 'APPROVED' ? findsOneWidget : findsNothing,
        );
        expect(find.text('Delete draft'), findsNothing);
        await close();
      }
      await companyAccess.refresh(_OrderAccess(true));
      addTearDown(() => companyAccess.refresh(_OrderAccess(false)));
      vm.detail!['status'] = 'APPROVED';
      vm.refresh();
      await tester.pumpAndSettle();
      expect(find.text('Convert to order'), findsOneWidget);
      vm.detail!['status'] = 'CONVERTED';
      vm.detail!['order'] = {'id': 'order', 'orderCode': 'ORD-1'};
      vm.refresh();
      await tester.pumpAndSettle();
      expect(find.text('View ORD-1'), findsOneWidget);
      vm.detail!.remove('order');
      vm.admin = true;
      vm.detail!['status'] = 'DRAFT';
      vm.refresh();
      await tester.pumpAndSettle();
      await menu();
      await tap(find.text('Delete draft'));
      await tap(find.text('Delete draft'));
      expect(repo.calls.last, 'delete/row');
      expect(vm.detail, isNull);
    },
  );
}

class _DetailRepository extends _PagedRepository {
  final calls = <String>[];
  @override
  Future<Uint8List> pdf(String id) async {
    calls.add('pdf/$id');
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  @override
  Future<Json> post(String suffix, [Json? body]) async {
    calls.add(suffix);
    return {
      ...await read('row'),
      'status': switch (suffix) {
        '/row/send' => 'SENT',
        '/row/cancel' => 'CANCELLED',
        _ => 'DRAFT',
      },
    };
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete/$id');
  }
}

Future<(QuotationViewModel, _DetailRepository)> _detailFixture(
  WidgetTester tester,
) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  FlutterSecureStorage.setMockInitialValues({'auth_user_role': 'ADMIN'});
  final repo = _DetailRepository();
  late QuotationViewModel vm;
  sl.registerFactory<QuotationViewModel>(
    () => vm = QuotationViewModel(repo, const FlutterSecureStorage()),
  );
  addTearDown(() => sl.reset());
  final routes = GoRouter(
    initialLocation: '/quotations/quotation-detail/row',
    routes: [
      GoRoute(
        path: '/quotations',
        builder: (_, _) => const QuotationsPage(),
        routes: [_detailRoute()],
      ),
    ],
  );
  addTearDown(routes.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: routes));
  await tester.pumpAndSettle();
  return (vm, repo);
}

class _OrderAccess extends Fake implements ApiClient {
  _OrderAccess(this.allowed);
  final bool allowed;
  @override
  Future<Response> get(String path, {Json? queryParameters}) async => Response(
    requestOptions: RequestOptions(path: path),
    data: {
      'data': {
        'valid': allowed,
        'features': {'orders': allowed, 'quotations': allowed},
      },
    },
  );
}

class _PdfPicker extends FilePickerPlatform {
  String? saved;
  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    expect(mimeType, 'application/pdf');
    expect(bytes, [37, 80, 68, 70]);
    saved = fileName;
    return null;
  }
}

GoRoute _detailRoute() => GoRoute(
  path: 'quotation-detail/:id',
  builder: (context, state) =>
      QuotationDetailRoute(id: state.pathParameters['id']!)
          .build(context, state),
);

class _Session extends Fake implements AuthInterceptor {
  @override
  bool hasSession(bool platform) => !platform;
}
