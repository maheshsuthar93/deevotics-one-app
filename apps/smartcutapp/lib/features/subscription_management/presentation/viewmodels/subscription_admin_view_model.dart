import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/subscription_models.dart';
import '../../data/models/subscription_dashboard_model.dart';
import '../../domain/usecases/subscription_admin_usecases.dart';

class SubscriptionAdminViewModel extends ChangeNotifier {
  SubscriptionAdminViewModel({required this.useCases});

  final SubscriptionAdminUseCases useCases;

  List<SubscriptionPlanModel> plans = [];
  List<CompanySubscriptionModel> subscriptions = [];
  bool isLoading = false;
  bool isSaving = false;
  String? error;
  SubscriptionDashboardModel? dashboard;
  bool isDashboardLoading = false;
  String? dashboardError;

  T _unwrap<T>(Either<Failure, T> result) => result.match(
    (failure) => throw Exception(failure.message),
    (value) => value,
  );

  Future<void> load({
    bool includePlans = true,
    bool includeSubscriptions = true,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      if (includePlans) plans = _unwrap(await useCases.getPlans());
      if (includeSubscriptions) {
        subscriptions = _unwrap(await useCases.getSubscriptions());
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<T> _read<T>(Future<Either<Failure, T>> Function() action) async =>
      _unwrap(await action());

  Future<void> _write(Future<Either<Failure, void>> Function() action) async {
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      _unwrap(await action());
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<List<CompanyModel>> getCompanies() => _read(useCases.getCompanies);
  Future<void> loadDashboard() async {
    isDashboardLoading = true;
    dashboardError = null;
    notifyListeners();
    try {
      dashboard = _unwrap(await useCases.getDashboard());
    } catch (error) {
      dashboardError = error.toString();
    } finally {
      isDashboardLoading = false;
      notifyListeners();
    }
  }

  Future<List<SubscriptionPlanModel>> getPlans() => _read(useCases.getPlans);
  Future<List<SubscriptionPaymentModel>> getPayments(String id) =>
      _read(() => useCases.getPayments(id));
  Future<void> createPlan(Map<String, dynamic> data) =>
      _write(() => useCases.createPlan(data));
  Future<void> updatePlan(String id, Map<String, dynamic> data) =>
      _write(() => useCases.updatePlan(id, data));
  Future<void> setPlanStatus(String id, bool value) =>
      _write(() => useCases.setPlanStatus(id, value));
  Future<void> createTrial(String companyId, String planId) =>
      _write(() => useCases.createTrial(companyId, planId));
  Future<void> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  ) => _write(() => useCases.createActivationInvoice(companyId, data));
  Future<void> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => _write(() => useCases.createRenewalInvoice(subscriptionId, data));
  Future<void> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => _write(() => useCases.createFactoryUpgradeInvoice(subscriptionId, data));
  Future<void> verifyPayment(String id) =>
      _write(() => useCases.verifyPayment(id));
  Future<void> rejectPayment(String id, String reason) =>
      _write(() => useCases.rejectPayment(id, reason));
  Future<void> refundPayment(String id, {String? reason}) =>
      _write(() => useCases.refundPayment(id, reason: reason));
  Future<void> suspend(String id) => _write(() => useCases.suspend(id));
  Future<void> reactivate(String id) => _write(() => useCases.reactivate(id));
}
