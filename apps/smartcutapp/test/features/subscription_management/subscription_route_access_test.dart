import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/core/enums/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('subscription route resolves to its own protected module', () {
    expect(moduleForPath('/subscription-management'), 'subscriptionManagement');
    expect(moduleForPath('/subscription-plans'), 'subscriptionManagement');
    expect(moduleForPath('/company-subscriptions'), 'subscriptionManagement');
    expect(canAccessModule(UserRole.admin, 'subscriptionManagement'), isFalse);
    expect(userRoleFromApi('SUPER_ADMIN'), isNull);
    expect(
      canAccessModule(UserRole.manager, 'subscriptionManagement'),
      isFalse,
    );
    expect(
      canAccessModule(UserRole.operator, 'subscriptionManagement'),
      isFalse,
    );
  });

  test('company admins use the dedicated subscription route', () {
    expect(moduleForPath('/companies'), 'companies');
    expect(canAccessModule(UserRole.admin, 'companies'), isFalse);
    for (final role in UserRole.values) {
      expect(
        canAccessModule(role, moduleForPath('/platform/dashboard')),
        isFalse,
      );
    }
    expect(canPerformModule(UserRole.admin, 'companies', 'create'), isFalse);
    expect(canPerformModule(UserRole.admin, 'companies', 'read'), isFalse);
    expect(moduleForPath('/my-subscription'), 'mySubscription');
    expect(canAccessModule(UserRole.admin, 'mySubscription'), isTrue);
  });
}
