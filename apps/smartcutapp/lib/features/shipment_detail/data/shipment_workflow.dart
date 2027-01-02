import 'package:deevotics_one/core/core.dart';
import 'package:dio/dio.dart';

import 'models/shipment_package_model.dart';

enum WorkflowAction {
  pack('Mark as Packed', 'pack'),
  load('Mark as Loaded', 'load'),
  dispatch('Dispatch Shipment', 'dispatch'),
  transit('Mark as In Transit', 'in-transit'),
  deliver('Mark as Delivered', 'deliver'),
  cancel('Cancel Shipment', ''),
  delete('Delete Draft', ''),
  assign('Assign Package', ''),
  remove('Remove from Shipment', '');

  const WorkflowAction(this.label, this.path);
  final String label, path;
}

class ShipmentWorkflow {
  final ApiClient client;
  ShipmentWorkflow(this.client);

  Future<dynamic> _request(Future<Response> request) async {
    try {
      final response = await request;
      if (response.data['success'] != true) {
        throw Exception(response.data['message']);
      }
      return response.data['data'];
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(
        data is Map
            ? data['message']
            : 'Could not reach the server. Refresh and try again.',
      );
    }
  }

  Future<List<ShipmentPackageModel>> unassigned(String orderId) async {
    final rows = await _request(
      client.get('/api/packages/', queryParameters: {'orderId': orderId}),
    ) as List;
    return rows
        .where((row) => row['shipmentId'] == null)
        .map((row) => ShipmentPackageModel.fromJson(row))
        .toList();
  }

  Future<void> apply(
    WorkflowAction action,
    String shipmentId, {
    String? packageId,
    String? warehouseId,
  }) async {
    final shipment = '/api/shipments/$shipmentId';
    final package = '/api/packages/$packageId';
    await _request(switch (action) {
      WorkflowAction.pack => client.post('$package/pack'),
      WorkflowAction.load => client.post(
        '$package/load',
        data: {'warehouseId': warehouseId},
      ),
      WorkflowAction.delete => client.delete(package),
      WorkflowAction.cancel => client.put(
        shipment,
        data: {'status': 'CANCELLED'},
      ),
      WorkflowAction.assign => client.post('$shipment/packages/$packageId'),
      WorkflowAction.remove => client.delete('$shipment/packages/$packageId'),
      _ => client.post('$shipment/${action.path}'),
    });
  }
}
