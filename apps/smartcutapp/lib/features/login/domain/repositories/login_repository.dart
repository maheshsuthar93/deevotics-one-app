import 'package:deevotics_one/core/error/failure.dart';
import 'package:fpdart/fpdart.dart';

abstract class LoginRepository {
  Future<Either<Failure, Map<String, dynamic>>> login({
    required String email,
    bool platform = false,
    required String password,
  });
}
