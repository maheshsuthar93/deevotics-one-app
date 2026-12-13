import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/repositories/subscription_admin_repository.dart';
import '../data_sources/remote/subscription_admin_remote_data_source.dart';
import '../models/subscription_models.dart';
import '../models/subscription_dashboard_model.dart';

class SubscriptionAdminRepositoryImpl implements SubscriptionAdminRepository {
  SubscriptionAdminRepositoryImpl(this.remote);

  final SubscriptionAdminRemoteDataSource remote;

  @override
  Future<Either<Failure, List<CompanyModel>>> getCompanies() =>
      safeCall(remote.getCompanies);
  @override
  Future<Either<Failure, List<SubscriptionPlanModel>>> getPlans() =>
      safeCall(remote.getPlans);
  @override
  Future<Either<Failure, List<CompanySubscriptionModel>>> getSubscriptions() =>
      safeCall(remote.getSubscriptions);
  @override
  Future<Either<Failure, List<SubscriptionPaymentModel>>> getPayments(
    String id,
  ) => safeCall(() => remote.getPayments(id));
  @override
  Future<Either<Failure, SubscriptionDashboardModel>> getDashboard() =>
      safeCall(remote.getDashboard);
  @override
  Future<Either<Failure, void>> createPlan(Map<String, dynamic> data) =>
      safeCall(() => remote.createPlan(data));
  @override
  Future<Either<Failure, void>> updatePlan(
    String id,
    Map<String, dynamic> data,
  ) => safeCall(() => remote.updatePlan(id, data));
  @override
  Future<Either<Failure, void>> setPlanStatus(String id, bool isActive) =>
      safeCall(() => remote.setPlanStatus(id, isActive));
  @override
  Future<Either<Failure, void>> createTrial(String companyId, String planId) =>
      safeCall(() => remote.createTrial(companyId, planId));
  @override
  Future<Either<Failure, void>> createActivationInvoice(
    String companyId,
    Map<String, dynamic> data,
  ) => safeCall(() => remote.createActivationInvoice(companyId, data));
  @override
  Future<Either<Failure, void>> createRenewalInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => safeCall(() => remote.createRenewalInvoice(subscriptionId, data));
  @override
  Future<Either<Failure, void>> createFactoryUpgradeInvoice(
    String subscriptionId,
    Map<String, dynamic> data,
  ) => safeCall(() => remote.createFactoryUpgradeInvoice(subscriptionId, data));
  @override
  Future<Either<Failure, void>> verifyPayment(String id) =>
      safeCall(() => remote.verifyPayment(id));
  @override
  Future<Either<Failure, void>> rejectPayment(String id, String reason) =>
      safeCall(() => remote.rejectPayment(id, reason));
  @override
  Future<Either<Failure, void>> refundPayment(String id, {String? reason}) =>
      safeCall(() => remote.refundPayment(id, reason: reason));
  @override
  Future<Either<Failure, void>> suspend(String id) =>
      safeCall(() => remote.suspend(id));
  @override
  Future<Either<Failure, void>> reactivate(String id) =>
      safeCall(() => remote.reactivate(id));
}
