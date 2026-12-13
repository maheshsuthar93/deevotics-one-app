import 'package:deevotics_one/shared/data/model/company_model.dart';

import '../../models/subscription_models.dart';
import '../../models/subscription_dashboard_model.dart';

abstract interface class SubscriptionAdminRemoteDataSource {
  Future<List<CompanyModel>> getCompanies();
  Future<List<SubscriptionPlanModel>> getPlans();
  Future<List<CompanySubscriptionModel>> getSubscriptions();
  Future<List<SubscriptionPaymentModel>> getPayments(String subscriptionId);
  Future<SubscriptionDashboardModel> getDashboard();
  Future<void> createPlan(Map<String, dynamic> data);
  Future<void> updatePlan(String id, Map<String, dynamic> data);
  Future<void> setPlanStatus(String id, bool isActive);
  Future<void> createTrial(String companyId, String planId);
  Future<void> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  );
  Future<void> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  );
  Future<void> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  );
  Future<void> verifyPayment(String id);
  Future<void> rejectPayment(String id, String reason);
  Future<void> refundPayment(String id, {String? reason});
  Future<void> suspend(String id);
  Future<void> reactivate(String id);
}
