import 'package:deevotics_one/core/core_injection.dart';

import 'data/data_sources/remote/user_remote_data_source.dart';
import 'data/data_sources/remote/user_remote_data_source_impl.dart';
import 'data/repositories/user_repository_impl.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/usecases/create_user.dart';
import 'domain/usecases/get_users.dart';
import 'domain/usecases/update_user.dart';
import 'presentation/viewmodels/users_view_model.dart';

import 'package:deevotics_one/features/create_user/presentation/viewmodels/create_user_view_model.dart';

Future<void> initUsers() async {
  // ---------------- DATA ----------------
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));

  // ---------------- DOMAIN ----------------
  sl.registerLazySingleton(() => GetUsers(sl()));
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => UpdateUser(sl()));

  // ---------------- PRESENTATION ----------------
  UserRepository repository(String? companyId) => companyId == null
      ? sl<UserRepository>()
      : UserRepositoryImpl(
          UserRemoteDataSourceImpl(sl(), platformCompanyId: companyId),
        );
  sl.registerFactoryParam<UsersViewModel, String?, void>(
    (id, _) => UsersViewModel(getUsers: GetUsers(repository(id))),
  );
  sl.registerFactoryParam<CreateUserViewModel, String?, void>((id, _) {
    final users = repository(id);
    return CreateUserViewModel(
      createUser: CreateUser(users),
      updateUser: UpdateUser(users),
    );
  });
}
