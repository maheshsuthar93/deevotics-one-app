import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/models/material_model.dart';
import '../repositories/material_repository.dart';

class GetMaterialMetadata {
  GetMaterialMetadata(this.repository);

  final MaterialRepository repository;

  Future<Either<Failure, MaterialMetadata>> call() => repository.getMetadata();
}
