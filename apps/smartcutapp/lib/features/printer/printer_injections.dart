import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/settings/presentation/viewmodels/settings_view_model.dart';

import 'data/services/printer_service.dart';
import 'data/services/printer_transport.dart';

void initPrinter() {
  sl.registerLazySingleton<PrinterTransport>(
    () => const TscTcpPrinterTransport(),
  );
  sl.registerLazySingleton<PrinterService>(() => PrinterService(sl(), sl()));
  sl.registerFactory(() => SettingsViewModel(sl()));
}
