import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/company_repository.dart';

class GetCompanies {
  const GetCompanies(this.repository);
  final CompanyRepository repository;

  Future<Either<Failure, List<CompanyModel>>> call() =>
      repository.getCompanies();
}
