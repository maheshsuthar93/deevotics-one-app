import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/item_detail/data/model/order_item_details_model.dart';
import 'package:deevotics_one/features/item_detail/data/model/model.dart';

import 'dart:typed_data';

abstract class ItemDetailRemoteDataSource {
  Future<OrderItemDetailsModel> getItemById(String id);

  Future<PaginatedResult<PartModel>> getPartsByItemId({
    required int page,
    required int limit,
    required String itemId,
  });

  Future<ApiResponse> uploadPartsByItemId({required dynamic data});

  Future<Uint8List> downloadPartsTemplate();
}
