import '../../models/subscription_models.dart';

import 'package:deevotics_one/core/core.dart';

abstract interface class SubscriptionRemoteDataSource {
  Future<SubscriptionSummaryModel> getCompanySummary();

  Future<ApiResponse> submitInvoicePayment({
    required String invoiceId,
    required Map<String, dynamic> data,
  });
}
