import 'package:deevotics_one/core/core.dart';
import 'package:dio/dio.dart';

import '../../models/subscription_models.dart';
import 'subscription_remote_data_source.dart';

class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  SubscriptionRemoteDataSourceImpl(this.apiClient);

  final ApiClient apiClient;

  @override
  Future<SubscriptionSummaryModel> getCompanySummary() async {
    try {
      final response = await apiClient.get('/api/company/subscription');
      final result = ApiResponse<SubscriptionSummaryModel>.fromJson(
        response.data,
        (data) => SubscriptionSummaryModel.fromJson(
          Map<String, dynamic>.from(data as Map),
        ),
      );
      if (!result.success || result.data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: result.message,
          type: DioExceptionType.badResponse,
        );
      }
      final paymentsResponse = await apiClient.get(
        '/api/company/subscription/payments',
      );
      final payments = ApiResponse<List<SubscriptionPaymentModel>>.fromJson(
        paymentsResponse.data,
        (data) => (data as List)
            .map(
              (item) => SubscriptionPaymentModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );
      if (!payments.success) {
        throw DioException(
          requestOptions: paymentsResponse.requestOptions,
          response: paymentsResponse,
          message: payments.message,
          type: DioExceptionType.badResponse,
        );
      }
      return result.data!.copyWith(paymentHistory: payments.data ?? []);
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<ApiResponse> submitInvoicePayment({
    required String invoiceId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(
        '/api/company/subscription/invoices/$invoiceId/payments',
        data: data,
      );
      return ApiResponse.fromJson(response.data, (value) => value);
    } on DioException {
      rethrow;
    }
  }
}
