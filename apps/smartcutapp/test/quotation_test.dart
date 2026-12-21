import 'package:go_router/go_router.dart';
import 'package:deevotics_one/core/router/route_config.dart'
    show CreateQuotationRoute, EditQuotationRoute;
import 'package:deevotics_one/shared/shared.dart';
import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/core/enums/enums.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/quotations/data/quotation.dart';
import 'package:deevotics_one/features/quotations/data/quotation_repository.dart';
import 'package:deevotics_one/features/quotations/presentation/view_models/quotation_view_model.dart';
import 'package:deevotics_one/features/quotations/presentation/views/quotations_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
    'preview waits for every item and accepts an explicit zero price',
    (tester) async {
      final repo = _PreviewSpy();
      final vm = QuotationViewModel(repo, const FlutterSecureStorage());
      addTearDown(vm.dispose);
      vm.edit();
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
      expect(find.text('Item 1'), findsOneWidget);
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
      expect(find.text('Quotation information'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
