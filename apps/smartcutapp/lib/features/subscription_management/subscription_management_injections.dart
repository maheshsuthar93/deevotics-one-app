import 'package:deevotics_one/core/core_injection.dart';

import 'data/data_sources/remote/subscription_admin_remote_data_source.dart';
import 'data/data_sources/remote/subscription_admin_remote_data_source_impl.dart';
import 'data/data_sources/remote/subscription_remote_data_source.dart';
import 'data/data_sources/remote/subscription_remote_data_source_impl.dart';
import 'data/repositories/subscription_admin_repository_impl.dart';
import 'data/repositories/subscription_repository_impl.dart';
import 'domain/repositories/subscription_admin_repository.dart';
import 'domain/repositories/subscription_repository.dart';
import 'domain/usecases/get_company_subscription.dart';
import 'domain/usecases/submit_invoice_payment.dart';
import 'domain/usecases/subscription_admin_usecases.dart';
import 'presentation/viewmodels/subscription_admin_view_model.dart';
import 'presentation/viewmodels/subscription_view_model.dart';

void initSubscriptionManagement() {
  sl.registerLazySingleton<SubscriptionAdminRemoteDataSource>(
    () => SubscriptionAdminRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SubscriptionAdminRepository>(
    () => SubscriptionAdminRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SubscriptionAdminUseCases(sl()));
  sl.registerFactory(() => SubscriptionAdminViewModel(useCases: sl()));
  sl.registerLazySingleton<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetCompanySubscription(sl()));
  sl.registerLazySingleton(() => SubmitInvoicePayment(sl()));
  sl.registerFactory(
    () => SubscriptionViewModel(
      getCompanySubscription: sl(),
      submitInvoicePayment: sl(),
    ),
  );
}
