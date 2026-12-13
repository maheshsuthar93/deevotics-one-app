import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/users/data/data_sources/remote/user_remote_data_source.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:dio/dio.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  UserRemoteDataSourceImpl(this.apiClient, {String? platformCompanyId})
    : _base = platformCompanyId == null
          ? '/api/users'
          : '/api/platform/companies/${Uri.encodeComponent(platformCompanyId)}/users';
  final String _base;

  final ApiClient apiClient;

  @override
  Future<PaginatedResult<UserModel>> getUsers({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await apiClient.get(
        _base,
        queryParameters: {"page": page, "limit": limit},
      );

      final apiResponse = ApiResponse<List<UserModel>>.fromJson(
        response.data,
        (data) => (data as List).map((item) {
          final json = Map<String, dynamic>.from(item as Map);
          return UserModel.fromJson(json);
        }).toList(),
      );

      if (!apiResponse.success) {
        throw Exception(apiResponse.message);
      }

      final meta = apiResponse.pagination!;

      return PaginatedResult<UserModel>(
        items: apiResponse.data ?? [],
        page: meta.page,
        total: meta.total,
        totalPages: meta.totalPages,
        analytics: meta.analytics,
      );
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<ApiResponse> updateUser({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    final response = await apiClient.put('$_base/$userId', data: data);
    return ApiResponse.fromJson(response.data, (data) => data);
  }

  @override
  Future<ApiResponse> createUser({required Map<String, dynamic> data}) async {
    final response = await apiClient.post(_base, data: data);
    return ApiResponse.fromJson(response.data, (data) => data);
  }
}
