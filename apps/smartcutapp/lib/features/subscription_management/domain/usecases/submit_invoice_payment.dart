import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/subscription_repository.dart';

class SubmitInvoicePayment {
  const SubmitInvoicePayment(this.repository);

  final SubscriptionRepository repository;

  Future<Either<Failure, ApiResponse>> call({
    required String invoiceId,
    required Map<String, dynamic> data,
  }) => repository.submitInvoicePayment(invoiceId: invoiceId, data: data);
}
