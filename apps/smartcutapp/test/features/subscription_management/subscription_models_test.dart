import 'package:deevotics_one/core/enums/enums.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Prisma subscription enum serialization', () {
    test('decodes subscription status and billing cycle values', () {
      for (final statusValue in [
        'PENDING',
        'TRIAL',
        'ACTIVE',
        'PAST_DUE',
        'SUSPENDED',
        'CANCELLED',
        'EXPIRED',
      ]) {
        final model = CompanySubscriptionModel.fromJson({
          'id': 'subscription-id',
          'companyId': 'company-id',
          'planId': 'plan-id',
          'status': statusValue,
          'billingCycle': 'YEARLY',
          'licensedFactoryCount': 2,
          'planNameSnapshot': 'Standard',
          'unitPriceSnapshot': '500.00',
          'totalAmountSnapshot': '1000.00',
        });
        expect(model.toJson()['status'], statusValue);
        expect(model.billingCycle, BillingCycle.yearly);
        expect(model.toJson()['billingCycle'], 'YEARLY');
      }
    });

    test('decodes payment status and method values', () {
      for (final statusValue in [
        'PENDING',
        'VERIFIED',
        'REJECTED',
        'REFUNDED',
      ]) {
        for (final methodValue in [
          'UPI',
          'BANK_TRANSFER',
          'CASH',
          'CHEQUE',
          'OTHER',
        ]) {
          final model = SubscriptionPaymentModel.fromJson({
            'id': 'payment-id',
            'subscriptionId': 'subscription-id',
            'amount': '1000.00',
            'currency': 'INR',
            'paymentMethod': methodValue,
            'status': statusValue,
          });
          expect(model.toJson()['paymentMethod'], methodValue);
          expect(model.toJson()['status'], statusValue);
        }
      }
    });
  });
}
