import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:dio/dio.dart';

import '../../models/subscription_models.dart';
import '../../models/subscription_dashboard_model.dart';
import 'subscription_admin_remote_data_source.dart';

class SubscriptionAdminRemoteDataSourceImpl
    implements SubscriptionAdminRemoteDataSource {
  SubscriptionAdminRemoteDataSourceImpl(this.apiClient);

  final ApiClient apiClient;

  Future<T> _getList<T>(
    String path,
    T Function(List<dynamic> data) parse,
  ) async {
    final response = await apiClient.get(path);
    final result = ApiResponse<T>.fromJson(
      response.data,
      (data) => parse(data as List),
    );
    if (!result.success) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: result.message,
        type: DioExceptionType.badResponse,
      );
    }
    return result.data ?? parse(const []);
  }

  @override
  Future<List<CompanyModel>> getCompanies() => _getList(
    '/api/platform/companies',
    (data) => data
        .map(
          (item) =>
              CompanyModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
  );

  @override
  Future<List<SubscriptionPlanModel>> getPlans() => _getList(
    '/api/platform/subscription-plans',
    (data) => data
        .map(
          (item) => SubscriptionPlanModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList(),
  );

  @override
  Future<List<CompanySubscriptionModel>> getSubscriptions() async {
    final response = await apiClient.get(
      '/api/platform/subscriptions',
      queryParameters: {'page': 1, 'limit': 100},
    );
    final result = ApiResponse<List<CompanySubscriptionModel>>.fromJson(
      response.data,
      (data) => (data as List)
          .map(
            (item) => CompanySubscriptionModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
    if (!result.success) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: result.message,
        type: DioExceptionType.badResponse,
      );
    }
    return result.data ?? [];
  }

  @override
  Future<List<SubscriptionPaymentModel>> getPayments(String subscriptionId) =>
      _getList(
        '/api/platform/subscriptions/$subscriptionId/payments',
        (data) => data
            .map(
              (item) => SubscriptionPaymentModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );

  @override
  Future<SubscriptionDashboardModel> getDashboard() async {
    final response = await apiClient.get(
      '/api/platform/subscription-dashboard',
      queryParameters: {'page': 1, 'limit': 8},
    );
    final result = ApiResponse<SubscriptionDashboardModel>.fromJson(
      response.data,
      (data) => SubscriptionDashboardModel.fromJson(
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
    return result.data!;
  }

  Future<void> _post(String path, {Object? data}) async =>
      apiClient.post(path, data: data);
  Future<void> _put(String path, {Object? data}) async =>
      apiClient.put(path, data: data);
  Future<void> _patch(String path, {Object? data}) async =>
      apiClient.patch(path, data: data);

  @override
  Future<void> createPlan(Map<String, dynamic> data) =>
      _post('/api/platform/subscription-plans', data: data);
  @override
  Future<void> updatePlan(String id, Map<String, dynamic> data) =>
      _put('/api/platform/subscription-plans/$id', data: data);
  @override
  Future<void> setPlanStatus(String id, bool isActive) => _patch(
    '/api/platform/subscription-plans/$id/status',
    data: {'isActive': isActive},
  );
  @override
  Future<void> createTrial(String companyId, String planId) => _post(
    '/api/platform/companies/$companyId/subscription/trial',
    data: {'planId': planId},
  );
  @override
  Future<void> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  ) => _post(
    '/api/platform/companies/$companyId/invoices/activation',
    data: data,
  );
  @override
  Future<void> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => _post(
    '/api/platform/subscriptions/$subscriptionId/invoices/renewal',
    data: data,
  );
  @override
  Future<void> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => _post(
    '/api/platform/subscriptions/$subscriptionId/invoices/factory-upgrade',
    data: data,
  );
  @override
  Future<void> verifyPayment(String id) =>
      _patch('/api/platform/payments/$id/verify', data: {});
  @override
  Future<void> rejectPayment(String id, String reason) =>
      _patch('/api/platform/payments/$id/reject', data: {'reason': reason});
  @override
  Future<void> refundPayment(String id, {String? reason}) => _patch(
    '/api/platform/payments/$id/refund',
    data: reason == null ? {} : {'reason': reason},
  );
  @override
  Future<void> suspend(String id) =>
      _patch('/api/platform/subscriptions/$id/suspend', data: {});
  @override
  Future<void> reactivate(String id) =>
      _patch('/api/platform/subscriptions/$id/reactivate', data: {});
}
