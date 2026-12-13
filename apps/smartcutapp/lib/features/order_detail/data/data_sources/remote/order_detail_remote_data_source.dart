import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/order_detail/data/model/order_item_model.dart';

import 'dart:typed_data';

import '../../model/order_detail_model.dart';

abstract class OrderDetailRemoteDataSource {
  Future<OrderDetailModel> getOrderById(String id);

  Future<PaginatedResult<OrderItemModel>> getItemsByOrderId({
    required int page,
    required int limit,
    required String orderId,
  });

  Future<ApiResponse> generatePiecesForOrder(String orderId);

  Future<Uint8List> downloadItemsTemplate();

  Future<ApiResponse> uploadItemsByOrderId({required dynamic data});
}
