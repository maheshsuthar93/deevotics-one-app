import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/create_project/presentation/viewmodels/create_project_view_model.dart';

Future<void> initCreateProject() async {
  sl.registerFactory(
    () => CreateProjectViewModel(
      getCustomers: sl(),
      getProjectById: sl(),
      createProject: sl(),
      updateProject: sl(),
    ),
  );
}
