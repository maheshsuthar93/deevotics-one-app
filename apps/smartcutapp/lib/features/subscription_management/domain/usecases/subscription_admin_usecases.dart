import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/subscription_models.dart';
import '../../data/models/subscription_dashboard_model.dart';
import '../repositories/subscription_admin_repository.dart';

class SubscriptionAdminUseCases {
  const SubscriptionAdminUseCases(this.repository);

  final SubscriptionAdminRepository repository;

  Future<Either<Failure, List<CompanyModel>>> getCompanies() =>
      repository.getCompanies();
  Future<Either<Failure, List<SubscriptionPlanModel>>> getPlans() =>
      repository.getPlans();
  Future<Either<Failure, List<CompanySubscriptionModel>>> getSubscriptions() =>
      repository.getSubscriptions();
  Future<Either<Failure, List<SubscriptionPaymentModel>>> getPayments(
    String id,
  ) => repository.getPayments(id);
  Future<Either<Failure, SubscriptionDashboardModel>> getDashboard() =>
      repository.getDashboard();
  Future<Either<Failure, void>> createPlan(Map<String, dynamic> data) =>
      repository.createPlan(data);
  Future<Either<Failure, void>> updatePlan(
    String id,
    Map<String, dynamic> data,
  ) => repository.updatePlan(id, data);
  Future<Either<Failure, void>> setPlanStatus(String id, bool isActive) =>
      repository.setPlanStatus(id, isActive);
  Future<Either<Failure, void>> createTrial(String companyId, String planId) =>
      repository.createTrial(companyId, planId);
  Future<Either<Failure, void>> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  ) => repository.createActivationInvoice(companyId, data);
  Future<Either<Failure, void>> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => repository.createRenewalInvoice(subscriptionId, data);
  Future<Either<Failure, void>> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => repository.createFactoryUpgradeInvoice(subscriptionId, data);
  Future<Either<Failure, void>> verifyPayment(String id) =>
      repository.verifyPayment(id);
  Future<Either<Failure, void>> rejectPayment(String id, String reason) =>
      repository.rejectPayment(id, reason);
  Future<Either<Failure, void>> refundPayment(String id, {String? reason}) =>
      repository.refundPayment(id, reason: reason);
  Future<Either<Failure, void>> suspend(String id) => repository.suspend(id);
  Future<Either<Failure, void>> reactivate(String id) =>
      repository.reactivate(id);
}
