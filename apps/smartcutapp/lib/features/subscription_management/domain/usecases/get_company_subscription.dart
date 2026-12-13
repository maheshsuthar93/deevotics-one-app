import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/subscription_models.dart';
import '../repositories/subscription_repository.dart';

class GetCompanySubscription {
  const GetCompanySubscription(this.repository);

  final SubscriptionRepository repository;

  Future<Either<Failure, SubscriptionSummaryModel>> call() =>
      repository.getCompanySummary();
}
