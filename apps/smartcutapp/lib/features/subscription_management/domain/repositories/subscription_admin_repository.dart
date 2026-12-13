import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/subscription_models.dart';
import '../../data/models/subscription_dashboard_model.dart';

abstract interface class SubscriptionAdminRepository {
  Future<Either<Failure, List<CompanyModel>>> getCompanies();
  Future<Either<Failure, List<SubscriptionPlanModel>>> getPlans();
  Future<Either<Failure, List<CompanySubscriptionModel>>> getSubscriptions();
  Future<Either<Failure, List<SubscriptionPaymentModel>>> getPayments(
    String subscriptionId,
  );
  Future<Either<Failure, SubscriptionDashboardModel>> getDashboard();
  Future<Either<Failure, void>> createPlan(Map<String, dynamic> data);
  Future<Either<Failure, void>> updatePlan(
    String id,
    Map<String, dynamic> data,
  );
  Future<Either<Failure, void>> setPlanStatus(String id, bool isActive);
  Future<Either<Failure, void>> createTrial(String companyId, String planId);
  Future<Either<Failure, void>> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  );
  Future<Either<Failure, void>> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  );
  Future<Either<Failure, void>> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  );
  Future<Either<Failure, void>> verifyPayment(String id);
  Future<Either<Failure, void>> rejectPayment(String id, String reason);
  Future<Either<Failure, void>> refundPayment(String id, {String? reason});
  Future<Either<Failure, void>> suspend(String id);
  Future<Either<Failure, void>> reactivate(String id);
}
