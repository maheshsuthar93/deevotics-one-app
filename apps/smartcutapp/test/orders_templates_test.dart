import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/orders/data/models/order_model.dart';
import 'package:deevotics_one/features/orders/presentation/viewmodels/orders_view_model.dart';
import 'package:deevotics_one/features/orders/presentation/views/orders_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyOrders extends Fake with ChangeNotifier implements OrdersViewModel {
  @override
  Future<void> fetchOrders({int page = 1}) async {}
  @override
  Future<void> fetchOrderAnalytics() async {}
  @override
  bool get isLoading => false;
  @override
  List<OrderModel> get orders => [];
  @override
  int get totalOrders => 0;
  @override
  int get totalActiveOrder => 0;
  @override
  int get totalCompleteOrder => 0;
  @override
  String get sortBy => 'name';
  @override
  bool get isAscending => true;
  @override
  int get rowsPerPage => 5;
}

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('Templates are reachable without orders at width $width', (
      tester,
    ) async {
      sl.registerFactory<OrdersViewModel>(_EmptyOrders.new);
      addTearDown(() => sl.reset());
      await tester.binding.setSurfaceSize(Size(width, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: OrdersPage())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excel Templates'));
      await tester.pumpAndSettle();
      expect(find.text('Items template (.xlsx)').hitTestable(), findsOneWidget);
      expect(find.text('Parts template (.xlsx)').hitTestable(), findsOneWidget);
    });
  }
}
