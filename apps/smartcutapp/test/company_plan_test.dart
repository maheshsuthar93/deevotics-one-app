import 'package:deevotics_one/core/auth/company_access.dart';
import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/core/network/api_client.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_models.dart';
import 'package:deevotics_one/features/subscription_management/presentation/widgets/plan_terms.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  bool orders = false;
  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async => Response(
    requestOptions: RequestOptions(path: path),
    data: {
      'data': {
        'valid': true,
        'features': {
          'customers': true,
          'projects': true,
          'quotations': true,
          'orders': orders,
        },
      },
    },
  );
}

void main() {
  test(
    'company plan blocks manufacturing paths and refreshes after upgrade',
    () async {
      final api = _Api();
      final state = CompanyAccess();
      await state.refresh(api);
      for (final p in [
        '/orders/create-order',
        '/factories',
        '/inventories',
        '/materials',
        '/hardwares',
        '/ware-houses',
        '/shop-floor',
        '/optimization-workspace',
        '/shipments',
        '/machines',
      ]) {
        expect(state.allows(moduleForPath(p)), isFalse, reason: p);
      }
      for (final p in [
        'dashboard',
        'customers',
        'projects',
        'quotations',
        'users',
        'mySubscription',
        'settings',
      ]) {
        expect(state.allows(p), isTrue);
      }
      api.orders = true;
      await state.refresh(api);
      expect(state.allows('orders'), isTrue);
    },
  );
  test('professional starting total uses two factories', () {
    const plan = SubscriptionPlanModel(
      id: 'id',
      name: 'Professional',
      code: 'PROFESSIONAL',
      monthlyPricePerFactory: '14999.50',
      yearlyPricePerFactory: '179994',
    );
    expect(plan.rate(true), contains('29999.00'));
    expect(plan.validateCount('1'), isNotNull);
    expect(plan.validateCount('3'), isNull);
    expect(plan.copyWith(code: 'QUOTATION').startingCount, '0');
    expect(plan.copyWith(code: 'ENTERPRISE').validateCount('1'), isNull);
  });
}
