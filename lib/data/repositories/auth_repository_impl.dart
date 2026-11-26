import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../sources/remote/auth_remote_data_source.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteSource;
  final TokenStorage _tokenStorage;
  const AuthRepositoryImpl(this._remoteSource, this._tokenStorage);

  @override
  Future<User> login({required String email, required String password}) async {
    final result = await _remoteSource.login(email: email, password: password);
    await _tokenStorage.saveToken(result.token);
    // The login payload's embedded user can be a leaner shape than the
    // canonical profile from /me (e.g. missing "name"), so re-fetch it to
    // keep login and app-restart sessions consistent.
    try {
      return await _remoteSource.getMe(result.token);
    } catch (_) {
      return result.user;
    }
  }

  @override
  Future<User> verify2Fa({
    required String challengeToken,
    required String code,
    bool isRecoveryCode = false,
  }) async {
    final result = await _remoteSource.verify2Fa(
      challengeToken: challengeToken,
      code: code,
      isRecoveryCode: isRecoveryCode,
    );
    await _tokenStorage.saveToken(result.token);
    try {
      return await _remoteSource.getMe(result.token);
    } catch (_) {
      return result.user;
    }
  }

  @override
  Future<User> getCurrentUser() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const ServerFailure('No hay una sesión activa.');
    }
    return _remoteSource.getMe(token);
  }

  @override
  Future<void> logout() => _tokenStorage.clearToken();

  @override
  Future<bool> isAuthenticated() async {
    final token = await _tokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }
}
