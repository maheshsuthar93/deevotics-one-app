import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

typedef PlatformRecords = ApiResponse<List<Map<String, dynamic>>>;

class PlatformApi {
  PlatformApi(this.client);
  final ApiClient client;

  Future<Either<Failure, PlatformRecords>> records(
    String path,
    int page, {
    int? limit,
    String search = '',
    String? status,
  }) => safeCall(() async {
    final response = await client.get(
      '/api/platform$path',
      queryParameters: {
        'page': page,
        'limit': ?limit,
        if (search.isNotEmpty) 'search': search,
        'status': ?status,
      },
    );
    return PlatformRecords.fromJson(
      response.data,
      (data) => (data as List).cast<Map<String, dynamic>>(),
    );
  });

  Future<Either<Failure, void>> cancelInvoice(String id) => safeCall(() async {
    await client.patch('/api/platform/invoices/$id/cancel', data: {});
  });

  Future<Either<Failure, void>> changePassword(String current, String next) =>
      safeCall(() async {
        await client.post(
          '/api/platform/auth/change-password',
          data: {'currentPassword': current, 'newPassword': next},
        );
      });
}
