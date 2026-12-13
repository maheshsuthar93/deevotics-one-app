import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/inventories/data/models/inventory_analytics_model.dart';
import 'package:deevotics_one/features/inventories/domain/repositories/inventory_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetInventoryAnalytics {
  final InventoryRepository repository;

  GetInventoryAnalytics(this.repository);

  Future<Either<Failure, InventoryAnalyticsModel>> call() async {
    return repository.getInventoryAnalytics();
  }
}
