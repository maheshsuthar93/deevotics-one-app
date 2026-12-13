import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/company_repository.dart';

class GetCompany {
  const GetCompany(this.repository);
  final CompanyRepository repository;

  Future<Either<Failure, CompanyModel>> call(String id) =>
      repository.getCompany(id);
}
