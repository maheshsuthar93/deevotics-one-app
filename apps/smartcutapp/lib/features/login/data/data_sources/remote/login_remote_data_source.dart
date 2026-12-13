abstract class LoginRemoteDataSource {
  Future<Map<String, dynamic>> login({
    required String email,
    bool platform = false,
    required String password,
  });
}
