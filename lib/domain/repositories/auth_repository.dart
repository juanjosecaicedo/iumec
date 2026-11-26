import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login({required String email, required String password});

  Future<User> verify2Fa({
    required String challengeToken,
    required String code,
    bool isRecoveryCode = false,
  });

  Future<User> getCurrentUser();

  Future<void> logout();

  Future<bool> isAuthenticated();
}
