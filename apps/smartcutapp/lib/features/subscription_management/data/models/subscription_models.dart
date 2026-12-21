import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:deevotics_one/core/enums/enums.dart';

part 'subscription_models.freezed.dart';
part 'subscription_models.g.dart';

String _asString(Object? value) => value?.toString() ?? '0';

@freezed
abstract class SubscriptionPlanModel with _$SubscriptionPlanModel {
  const factory SubscriptionPlanModel({
    required String id,
    required String name,
    required String code,
    String? description,
    @JsonKey(fromJson: _asString) required String monthlyPricePerFactory,
    @JsonKey(fromJson: _asString) required String yearlyPricePerFactory,
    @Default('INR') String currency,
    dynamic features,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
  }) = _SubscriptionPlanModel;

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlanModelFromJson(json);
}

@freezed
abstract class SubscriptionPaymentModel with _$SubscriptionPaymentModel {
  const factory SubscriptionPaymentModel({
    required String id,
    required String subscriptionId,
    @JsonKey(fromJson: _asString) required String amount,
    @Default('INR') String currency,
    required PaymentMethod paymentMethod,
    required SubscriptionPaymentStatus status,
    String? transactionReference,
    DateTime? paymentDate,
    DateTime? submittedAt,
    DateTime? verifiedAt,
    String? invoiceNumber,
    String? receiptUrl,
    String? notes,
  }) = _SubscriptionPaymentModel;

  factory SubscriptionPaymentModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPaymentModelFromJson(json);
}

@freezed
abstract class CompanySubscriptionModel with _$CompanySubscriptionModel {
  const factory CompanySubscriptionModel({
    required String id,
    required String companyId,
    required String planId,
    required SubscriptionStatus status,
    required BillingCycle billingCycle,
    @Default('STANDARD') String pricingType,
    required int licensedFactoryCount,
    required String planNameSnapshot,
    @JsonKey(fromJson: _asString) required String unitPriceSnapshot,
    @JsonKey(fromJson: _asString) required String totalAmountSnapshot,
    @Default('INR') String currency,
    dynamic company,
    dynamic plan,
    DateTime? trialStartAt,
    DateTime? trialEndAt,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? gracePeriodEndAt,
    DateTime? activatedAt,
    DateTime? suspendedAt,
    @Default(<SubscriptionPaymentModel>[])
    List<SubscriptionPaymentModel> payments,
    @Default(<dynamic>[]) List<dynamic> invoices,
  }) = _CompanySubscriptionModel;

  factory CompanySubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$CompanySubscriptionModelFromJson(json);
}

@freezed
abstract class SubscriptionSummaryModel with _$SubscriptionSummaryModel {
  const factory SubscriptionSummaryModel({
    CompanySubscriptionModel? subscription,
    @Default(0) int activeFactoryCount,
    int? remainingDays,
    SubscriptionPaymentModel? latestPayment,
    @Default(<SubscriptionPlanModel>[]) List<SubscriptionPlanModel> plans,
    @Default(<SubscriptionPaymentModel>[])
    List<SubscriptionPaymentModel> paymentHistory,
  }) = _SubscriptionSummaryModel;

  factory SubscriptionSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionSummaryModelFromJson(json);
}
