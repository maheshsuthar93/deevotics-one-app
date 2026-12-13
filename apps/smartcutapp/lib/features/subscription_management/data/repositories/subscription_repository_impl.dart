import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/repositories/subscription_repository.dart';
import '../data_sources/remote/subscription_remote_data_source.dart';
import '../models/subscription_models.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl(this.remoteDataSource);

  final SubscriptionRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, SubscriptionSummaryModel>> getCompanySummary() =>
      safeCall(remoteDataSource.getCompanySummary);

  @override
  Future<Either<Failure, ApiResponse>> submitInvoicePayment({
    required String invoiceId,
    required Map<String, dynamic> data,
  }) => safeCall(
    () =>
        remoteDataSource.submitInvoicePayment(invoiceId: invoiceId, data: data),
  );
}
