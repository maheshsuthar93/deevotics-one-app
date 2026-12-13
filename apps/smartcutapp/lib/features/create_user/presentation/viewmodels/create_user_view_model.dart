import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/users/domain/usecases/create_user.dart';
import 'package:deevotics_one/features/users/domain/usecases/update_user.dart';
import 'package:flutter/foundation.dart';

class CreateUserViewModel extends ChangeNotifier {
  CreateUserViewModel({required this.createUser, required this.updateUser});

  final CreateUser createUser;
  final UpdateUser updateUser;
  bool isSaving = false;
  String? error;

  Future<ApiResponse?> save({
    String? userId,
    required Map<String, dynamic> data,
  }) async {
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      final result = userId == null
          ? await createUser(data: data)
          : await updateUser(userId: userId, data: data);
      return await result.match(
        (failure) {
          error = failure.message;
          return null;
        },
        (response) {
          if (!response.success) error = response.message;
          return response;
        },
      );
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
