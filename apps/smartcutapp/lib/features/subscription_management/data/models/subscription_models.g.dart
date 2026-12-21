// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubscriptionPlanModel _$SubscriptionPlanModelFromJson(
  Map<String, dynamic> json,
) => _SubscriptionPlanModel(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  description: json['description'] as String?,
  monthlyPricePerFactory: _asString(json['monthlyPricePerFactory']),
  yearlyPricePerFactory: _asString(json['yearlyPricePerFactory']),
  currency: json['currency'] as String? ?? 'INR',
  features: json['features'],
  isActive: json['isActive'] as bool? ?? true,
  sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SubscriptionPlanModelToJson(
  _SubscriptionPlanModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'description': instance.description,
  'monthlyPricePerFactory': instance.monthlyPricePerFactory,
  'yearlyPricePerFactory': instance.yearlyPricePerFactory,
  'currency': instance.currency,
  'features': instance.features,
  'isActive': instance.isActive,
  'sortOrder': instance.sortOrder,
};

_SubscriptionPaymentModel _$SubscriptionPaymentModelFromJson(
  Map<String, dynamic> json,
) => _SubscriptionPaymentModel(
  id: json['id'] as String,
  subscriptionId: json['subscriptionId'] as String,
  amount: _asString(json['amount']),
  currency: json['currency'] as String? ?? 'INR',
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
  status: $enumDecode(_$SubscriptionPaymentStatusEnumMap, json['status']),
  transactionReference: json['transactionReference'] as String?,
  paymentDate: json['paymentDate'] == null
      ? null
      : DateTime.parse(json['paymentDate'] as String),
  submittedAt: json['submittedAt'] == null
      ? null
      : DateTime.parse(json['submittedAt'] as String),
  verifiedAt: json['verifiedAt'] == null
      ? null
      : DateTime.parse(json['verifiedAt'] as String),
  invoiceNumber: json['invoiceNumber'] as String?,
  receiptUrl: json['receiptUrl'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$SubscriptionPaymentModelToJson(
  _SubscriptionPaymentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'subscriptionId': instance.subscriptionId,
  'amount': instance.amount,
  'currency': instance.currency,
  'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
  'status': _$SubscriptionPaymentStatusEnumMap[instance.status]!,
  'transactionReference': instance.transactionReference,
  'paymentDate': instance.paymentDate?.toIso8601String(),
  'submittedAt': instance.submittedAt?.toIso8601String(),
  'verifiedAt': instance.verifiedAt?.toIso8601String(),
  'invoiceNumber': instance.invoiceNumber,
  'receiptUrl': instance.receiptUrl,
  'notes': instance.notes,
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.upi: 'UPI',
  PaymentMethod.bankTransfer: 'BANK_TRANSFER',
  PaymentMethod.cash: 'CASH',
  PaymentMethod.cheque: 'CHEQUE',
  PaymentMethod.other: 'OTHER',
};

const _$SubscriptionPaymentStatusEnumMap = {
  SubscriptionPaymentStatus.pending: 'PENDING',
  SubscriptionPaymentStatus.verified: 'VERIFIED',
  SubscriptionPaymentStatus.rejected: 'REJECTED',
  SubscriptionPaymentStatus.refunded: 'REFUNDED',
};

_CompanySubscriptionModel _$CompanySubscriptionModelFromJson(
  Map<String, dynamic> json,
) => _CompanySubscriptionModel(
  id: json['id'] as String,
  companyId: json['companyId'] as String,
  planId: json['planId'] as String,
  status: $enumDecode(_$SubscriptionStatusEnumMap, json['status']),
  billingCycle: $enumDecode(_$BillingCycleEnumMap, json['billingCycle']),
  pricingType: json['pricingType'] as String? ?? 'STANDARD',
  licensedFactoryCount: (json['licensedFactoryCount'] as num).toInt(),
  planNameSnapshot: json['planNameSnapshot'] as String,
  unitPriceSnapshot: _asString(json['unitPriceSnapshot']),
  totalAmountSnapshot: _asString(json['totalAmountSnapshot']),
  currency: json['currency'] as String? ?? 'INR',
  company: json['company'],
  plan: json['plan'],
  trialStartAt: json['trialStartAt'] == null
      ? null
      : DateTime.parse(json['trialStartAt'] as String),
  trialEndAt: json['trialEndAt'] == null
      ? null
      : DateTime.parse(json['trialEndAt'] as String),
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
  endDate: json['endDate'] == null
      ? null
      : DateTime.parse(json['endDate'] as String),
  gracePeriodEndAt: json['gracePeriodEndAt'] == null
      ? null
      : DateTime.parse(json['gracePeriodEndAt'] as String),
  activatedAt: json['activatedAt'] == null
      ? null
      : DateTime.parse(json['activatedAt'] as String),
  suspendedAt: json['suspendedAt'] == null
      ? null
      : DateTime.parse(json['suspendedAt'] as String),
  payments:
      (json['payments'] as List<dynamic>?)
          ?.map(
            (e) => SubscriptionPaymentModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <SubscriptionPaymentModel>[],
  invoices: json['invoices'] as List<dynamic>? ?? const <dynamic>[],
);

Map<String, dynamic> _$CompanySubscriptionModelToJson(
  _CompanySubscriptionModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'companyId': instance.companyId,
  'planId': instance.planId,
  'status': _$SubscriptionStatusEnumMap[instance.status]!,
  'billingCycle': _$BillingCycleEnumMap[instance.billingCycle]!,
  'pricingType': instance.pricingType,
  'licensedFactoryCount': instance.licensedFactoryCount,
  'planNameSnapshot': instance.planNameSnapshot,
  'unitPriceSnapshot': instance.unitPriceSnapshot,
  'totalAmountSnapshot': instance.totalAmountSnapshot,
  'currency': instance.currency,
  'company': instance.company,
  'plan': instance.plan,
  'trialStartAt': instance.trialStartAt?.toIso8601String(),
  'trialEndAt': instance.trialEndAt?.toIso8601String(),
  'startDate': instance.startDate?.toIso8601String(),
  'endDate': instance.endDate?.toIso8601String(),
  'gracePeriodEndAt': instance.gracePeriodEndAt?.toIso8601String(),
  'activatedAt': instance.activatedAt?.toIso8601String(),
  'suspendedAt': instance.suspendedAt?.toIso8601String(),
  'payments': instance.payments,
  'invoices': instance.invoices,
};

const _$SubscriptionStatusEnumMap = {
  SubscriptionStatus.pending: 'PENDING',
  SubscriptionStatus.trial: 'TRIAL',
  SubscriptionStatus.active: 'ACTIVE',
  SubscriptionStatus.pastDue: 'PAST_DUE',
  SubscriptionStatus.suspended: 'SUSPENDED',
  SubscriptionStatus.cancelled: 'CANCELLED',
  SubscriptionStatus.expired: 'EXPIRED',
};

const _$BillingCycleEnumMap = {
  BillingCycle.monthly: 'MONTHLY',
  BillingCycle.yearly: 'YEARLY',
};

_SubscriptionSummaryModel _$SubscriptionSummaryModelFromJson(
  Map<String, dynamic> json,
) => _SubscriptionSummaryModel(
  subscription: json['subscription'] == null
      ? null
      : CompanySubscriptionModel.fromJson(
          json['subscription'] as Map<String, dynamic>,
        ),
  activeFactoryCount: (json['activeFactoryCount'] as num?)?.toInt() ?? 0,
  remainingDays: (json['remainingDays'] as num?)?.toInt(),
  latestPayment: json['latestPayment'] == null
      ? null
      : SubscriptionPaymentModel.fromJson(
          json['latestPayment'] as Map<String, dynamic>,
        ),
  plans:
      (json['plans'] as List<dynamic>?)
          ?.map(
            (e) => SubscriptionPlanModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <SubscriptionPlanModel>[],
  paymentHistory:
      (json['paymentHistory'] as List<dynamic>?)
          ?.map(
            (e) => SubscriptionPaymentModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <SubscriptionPaymentModel>[],
);

Map<String, dynamic> _$SubscriptionSummaryModelToJson(
  _SubscriptionSummaryModel instance,
) => <String, dynamic>{
  'subscription': instance.subscription,
  'activeFactoryCount': instance.activeFactoryCount,
  'remainingDays': instance.remainingDays,
  'latestPayment': instance.latestPayment,
  'plans': instance.plans,
  'paymentHistory': instance.paymentHistory,
};
