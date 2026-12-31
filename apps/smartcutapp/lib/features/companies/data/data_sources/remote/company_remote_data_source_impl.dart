import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:dio/dio.dart';

import 'company_remote_data_source.dart';

class CompanyRemoteDataSourceImpl implements CompanyRemoteDataSource {
  CompanyRemoteDataSourceImpl(this.apiClient)
    : _basePath = '/api/platform/companies';
  CompanyRemoteDataSourceImpl.currentCompany(this.apiClient)
    : _basePath = '/api/companies';

  final String _basePath;

  final ApiClient apiClient;

  @override
  Future<List<CompanyModel>> getCompanies() async {
    try {
      final response = await apiClient.get(_basePath);
      final result = ApiResponse<List<CompanyModel>>.fromJson(
        response.data,
        (data) => (data as List)
            .map((item) => CompanyModel.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
      if (!result.success) throw Exception(result.message);
      return result.data ?? [];
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<ApiResponse> createCompany({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(_basePath, data: data);
      return ApiResponse.fromJson(response.data, (data) => data);
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<ApiResponse> updateCompany({
    required String companyId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.put('$_basePath/$companyId', data: data);
      return ApiResponse.fromJson(response.data, (data) => data);
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<CompanyModel> getCompany(String id) async {
    final response = await apiClient.get(
      '$_basePath/${Uri.encodeComponent(id)}',
    );
    final result = ApiResponse<CompanyModel>.fromJson(
      response.data,
      (data) => CompanyModel.fromJson(data as Map<String, dynamic>),
    );
    if (!result.success || result.data == null) throw Exception(result.message);
    return result.data!;
  }
}
