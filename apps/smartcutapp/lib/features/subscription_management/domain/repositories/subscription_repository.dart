import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/subscription_models.dart';

abstract interface class SubscriptionRepository {
  Future<Either<Failure, SubscriptionSummaryModel>> getCompanySummary();

  Future<Either<Failure, ApiResponse>> submitInvoicePayment({
    required String invoiceId,
    required Map<String, dynamic> data,
  });
}
