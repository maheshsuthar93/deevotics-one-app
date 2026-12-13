import 'package:deevotics_one/features/order_detail/data/model/model.dart';
import 'package:deevotics_one/features/order_detail/data/model/order_item_model.dart';
import 'package:deevotics_one/features/order_detail/domain/usecases/get_items_by_order_id.dart';
import 'package:deevotics_one/features/order_detail/domain/usecases/get_order_by_id.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'dart:typed_data';

import '../../domain/usecases/generate_pieces_for_order.dart';
import '../../domain/usecases/upload_items_by_order_id.dart';
import '../../domain/usecases/download_items_template.dart';

class PieceGenerationFeedback {
  const PieceGenerationFeedback({
    required this.isSuccess,
    required this.message,
  });

  final bool isSuccess;
  final String message;
}

class OrderDetailViewModel extends ChangeNotifier {
  OrderDetailViewModel({
    required this.getOrderById,
    required this.getItemsByOrderId,
    required this.generatePiecesForOrder,
    required this.uploadItemsByOrderId,
    required this.downloadItemsTemplateUseCase,
  });

  final GetOrderById getOrderById;
  final GetItemsByOrderId getItemsByOrderId;
  final GeneratePiecesForOrder generatePiecesForOrder;
  final UploadItemsByOrderId uploadItemsByOrderId;
  final DownloadItemsTemplate downloadItemsTemplateUseCase;
  late String orderId;
  OrderDetailModel? _order;
  bool _isLoading = false;
  bool _isGeneratingPieces = false;
  String? _error;
  List<OrderItemModel> _orderItems = [];
  final _limit = 10;
  var _currentPage = 1;

  List<OrderItemModel> get orderItems => _orderItems;

  OrderDetailModel? get order => _order;

  bool get isLoading => _isLoading;

  bool get isGeneratingPieces => _isGeneratingPieces;

  String? get error => _error;

  Future<void> fetchOrder() async {
    notifyListeners();
    final result = await getOrderById(id: orderId);

    result.match((failure) => _error = failure.message, (response) {
      _order = response;
    });

    _isLoading = false;
    notifyListeners();
  }

  Future<PieceGenerationFeedback?> generatePieceForOrderId() async {
    if (_isGeneratingPieces) return null;
    _isGeneratingPieces = true;
    _error = null;
    notifyListeners();

    try {
      final result = await generatePiecesForOrder(orderId: orderId);
      PieceGenerationFeedback? feedback;
      result.match(
        (failure) {
          _error = failure.message;
          feedback = PieceGenerationFeedback(
            isSuccess: false,
            message: failure.message,
          );
        },
        (response) {
          if (!response.success) {
            _error = response.message;
            feedback = PieceGenerationFeedback(
              isSuccess: false,
              message: response.message,
            );
            return;
          }
          final data = response.data;
          final count = data is Map ? data['generatedPieces'] : null;
          if (count is num) {
            feedback = PieceGenerationFeedback(
              isSuccess: true,
              message: response.message,
            );
          } else {
            _error = 'The server did not return the generated piece count.';
            feedback = const PieceGenerationFeedback(
              isSuccess: false,
              message: 'The server did not return the generated piece count.',
            );
          }
        },
      );

      if (feedback?.isSuccess == true) {
        await fetchItemsByOrderId(page: 1);
        await fetchOrder();
      }
      return feedback;
    } catch (error) {
      _error = error.toString();
      return PieceGenerationFeedback(isSuccess: false, message: _error!);
    } finally {
      _isGeneratingPieces = false;
      notifyListeners();
    }
  }

  Future<void> fetchItemsByOrderId({int page = 1}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    _currentPage = page;

    final result = await getItemsByOrderId(
      page: page,
      limit: _limit,
      orderId: orderId,
    );

    result.match((failure) => _error = failure.message, (response) {
      _orderItems = response.items;
    });

    _isLoading = false;
    notifyListeners();
  }

  Future<void> uploadItems({required dynamic data}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await uploadItemsByOrderId(data: data);

    var imported = false;
    result.match((failure) => _error = failure.message, (response) {
      if (response.success) {
        imported = true;
      } else {
        _error = response.message;
      }
    });

    if (imported) {
      await fetchItemsByOrderId(page: _currentPage);
      await fetchOrder();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Uint8List?> downloadItemsTemplate() async {
    final result = await downloadItemsTemplateUseCase();
    return result.match((failure) {
      _error = failure.message;
      return null;
    }, (bytes) => bytes);
  }
}
