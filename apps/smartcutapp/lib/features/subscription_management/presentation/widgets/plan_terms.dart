import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../data/models/subscription_models.dart';

extension PlanTerms on SubscriptionPlanModel {
  bool get companyBilling => code == 'QUOTATION';
  bool get negotiatedOnly => code == 'ENTERPRISE';
  String get basis => companyBilling ? 'company' : 'factory';
  String get startingCount => companyBilling
      ? '0'
      : code == 'PROFESSIONAL'
      ? '2'
      : '1';
  String? validateCount(String? value) {
    final n = int.tryParse(value ?? '') ?? -1;
    if (companyBilling) {
      return n == 0 ? null : 'Company billing requires zero factories';
    }
    if (code == 'BASIC' && n != 1) return 'Basic includes one factory';
    if (code == 'PROFESSIONAL' && (n < 2 || n > 3)) {
      return 'Professional requires 2 or 3 factories';
    }
    return n < 1 ? 'Enter at least one factory' : null;
  }

  String rate(bool monthly) {
    if (negotiatedOnly) return 'Custom per factory';
    final amount = monthly ? monthlyPricePerFactory : yearlyPricePerFactory;
    final start = code == 'PROFESSIONAL'
        ? ' • from $currency ${formatPaise(paise(amount) * BigInt.two)} for two'
        : '';
    return '$currency $amount per $basis$start';
  }
}

BigInt paise(String input) {
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(input)) return BigInt.zero;
  final parts = input.split('.');
  return BigInt.parse(
    parts.first + (parts.length == 1 ? '00' : parts.last.padRight(2, '0')),
  );
}

String formatPaise(BigInt value) {
  final s = value.toString().padLeft(3, '0');
  return '${s.substring(0, s.length - 2)}.${s.substring(s.length - 2)}';
}

Widget billingPreview(
  SubscriptionPlanModel plan,
  BillingCycle cycle,
  SubscriptionPricingType pricing,
  TextEditingController price,
  TextEditingController count,
  TextEditingController discount,
  TextEditingController gst,
  SubscriptionSupplyType supply,
) {
  return ListenableBuilder(
    listenable: Listenable.merge([price, count, discount, gst]),
    builder: (context, _) {
      final monthly = cycle == BillingCycle.monthly;
      final unit = paise(
        pricing == SubscriptionPricingType.custom
            ? price.text
            : monthly
            ? plan.monthlyPricePerFactory
            : plan.yearlyPricePerFactory,
      );
      final subtotal =
          unit *
          (plan.companyBilling
              ? BigInt.one
              : BigInt.tryParse(count.text) ?? BigInt.zero);
      final taxable = subtotal - paise(discount.text);
      if (taxable.isNegative) return const Text('Discount exceeds subtotal');
      final tax = supply.apiValue == 'ZERO_RATED'
          ? BigInt.zero
          : (taxable * paise(gst.text) + BigInt.from(5000)) ~/
                BigInt.from(10000);
      return Text(
        '${plan.rate(monthly)} / ${monthly ? "month" : "year"}\nSubtotal ${formatPaise(subtotal)}  •  GST ${formatPaise(tax)}\nPayable ${plan.currency} ${formatPaise(taxable + tax)}',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    },
  );
}
