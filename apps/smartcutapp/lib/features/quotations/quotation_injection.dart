import '../../core/core_injection.dart';
import 'data/quotation_repository.dart';
import 'presentation/view_models/quotation_view_model.dart';

void initQuotations() {
  sl.registerLazySingleton(() => QuotationRepository(sl()));
  sl.registerFactory(() => QuotationViewModel(sl(), sl()));
}
