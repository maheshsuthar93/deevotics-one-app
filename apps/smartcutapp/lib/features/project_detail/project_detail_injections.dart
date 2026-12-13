import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/project_detail/presentation/viewmodels/project_detail_view_model.dart';
import 'package:deevotics_one/features/projects/domain/usecases/get_project_by_id.dart';
import 'package:deevotics_one/features/orders/domain/usecases/get_orders.dart';

Future<void> initProjectDetail() async {
  sl.registerFactory(
    () => ProjectDetailViewModel(
      getProjectById: sl<GetProjectById>(),
      getOrders: sl<GetOrders>(),
    ),
  );
}
