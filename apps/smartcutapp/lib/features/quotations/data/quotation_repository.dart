import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import 'quotation.dart';

typedef Json = Map<String, dynamic>;

class QuotationRepository {
  QuotationRepository(this.client);
  final ApiClient client;
  static const path = '/api/quotations';
  Future<(List<Quotation>, int)> list(Json filters) async {
    final response = (await client.get(path, queryParameters: filters)).data;
    return (
      (response['data'] as List).map((e) => Quotation.fromJson(e)).toList(),
      response['pagination']['totalPages'] as int,
    );
  }

  Future<Json> read(String id) async =>
      (await client.get('$path/$id')).data['data'];
  Future<Json> post(String suffix, [Json? body]) async =>
      (await client.post('$path$suffix', data: body)).data['data'];
  Future<Json> edit(String id, Json body) async =>
      (await client.patch('$path/$id', data: body)).data['data'];
  Future<void> delete(String id) => client.delete('$path/$id');
  Future<Uint8List> pdf(String id) async => (await client.dio.get(
    '$path/$id/pdf',
    options: Options(responseType: ResponseType.bytes),
  )).data;
}
