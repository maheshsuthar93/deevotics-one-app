import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/layout_view_repository.dart';

class StartOptimizationProduction {
  const StartOptimizationProduction(this.repository);

  final LayoutViewRepository repository;

  Future<Either<Failure, ApiResponse>> call({required String layoutId}) =>
      repository.startOptimizationProduction(layoutId: layoutId);
}
