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

void main() {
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
      final vm = QuotationViewModel(
        _Repository(),
        const FlutterSecureStorage(),
      );
      sl.registerFactory<QuotationViewModel>(() => vm);
      addTearDown(() => sl.reset());
      await tester.pumpWidget(const MaterialApp(home: QuotationsPage()));
      await tester.pumpAndSettle();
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
      expect(tester.takeException(), isNull);
    },
  );
}
