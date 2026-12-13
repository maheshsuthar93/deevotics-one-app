import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/item_detail/data/model/order_item_details_model.dart';
import 'package:deevotics_one/features/item_detail/data/model/model.dart';
import 'package:fpdart/fpdart.dart';

import 'dart:typed_data';

abstract class ItemDetailRepository {
  Future<Either<Failure, OrderItemDetailsModel>> getItemById(String id);

  Future<Either<Failure, PaginatedResult<PartModel>>> getPartsByItemId({
    required int page,
    required int limit,
    required String itemId,
  });

  Future<Either<Failure, ApiResponse>> uploadPartsByItemId({
    required dynamic data,
  });

  Future<Either<Failure, Uint8List>> downloadPartsTemplate();
}
