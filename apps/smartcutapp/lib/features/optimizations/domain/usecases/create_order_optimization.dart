import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/model/optimization_model.dart';
import '../repositories/optimizations_repository.dart';

class CreateOrderOptimization {
  final OptimizationsRepository repository;

  CreateOrderOptimization(this.repository);

  Future<Either<Failure, List<OptimizationModel>>> call({
    required String orderId,
  }) async {
    return repository.createOrderOptimization(orderId: orderId);
  }
}
