import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/user.dart';
import 'package:iumec/domain/repositories/auth_repository.dart';
import 'package:iumec/domain/usecases/get_current_user_usecase.dart';
import 'package:iumec/domain/usecases/login_usecase.dart';
import 'package:iumec/domain/usecases/logout_usecase.dart';
import 'package:iumec/domain/usecases/verify_2fa_usecase.dart';
import 'package:iumec/presentation/providers/auth_provider.dart';

class MockAuthRepository implements AuthRepository {
  bool shouldRequire2Fa = false;
  bool shouldFail2Fa = false;

  @override
  Future<User> login({required String email, required String password}) async {
    if (shouldRequire2Fa) {
      throw const TwoFactorRequiredFailure(
        'mock_challenge_token_xyz',
        'Se requiere autenticación de dos factores.',
      );
    }
    return const User(
      id: '1',
      name: 'Admin Test',
      email: 'admin@iumec.org',
    );
  }

  @override
  Future<User> verify2Fa({
    required String challengeToken,
    required String code,
  }) async {
    if (shouldFail2Fa || code != '123456') {
      throw const ValidationFailure('Código de verificación 2FA incorrecto');
    }
    return const User(
      id: '1',
      name: 'Admin Test 2FA',
      email: 'admin@iumec.org',
    );
  }

  @override
  Future<User> getCurrentUser() async => const User(
        id: '1',
        name: 'Admin Test',
        email: 'admin@iumec.org',
      );

  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<void> logout() async {}
}

void main() {
  late MockAuthRepository mockRepo;
  late AuthProvider authProvider;

  setUp(() {
    mockRepo = MockAuthRepository();
    final loginUseCase = LoginUseCase(mockRepo);
    final getCurrentUserUseCase = GetCurrentUserUseCase(mockRepo);
    final logoutUseCase = LogoutUseCase(mockRepo);
    final verify2FaUseCase = Verify2FaUseCase(mockRepo);

    authProvider = AuthProvider(
      loginUseCase,
      getCurrentUserUseCase,
      logoutUseCase,
      verify2FaUseCase,
    );
  });

  test('Direct login succeeds when 2FA is not enabled', () async {
    mockRepo.shouldRequire2Fa = false;
    final success = await authProvider.login('admin@iumec.org', 'password');

    expect(success, isTrue);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.isTwoFactorRequired, isFalse);
    expect(authProvider.user?.name, 'Admin Test');
  });

  test('Login sets twoFactorRequired state when HTTP 428 / 2FA is required', () async {
    mockRepo.shouldRequire2Fa = true;
    final success = await authProvider.login('admin@iumec.org', 'password');

    expect(success, isFalse);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.isTwoFactorRequired, isTrue);
    expect(authProvider.challengeToken, 'mock_challenge_token_xyz');
  });

  test('2FA challenge verification succeeds with valid TOTP code', () async {
    mockRepo.shouldRequire2Fa = true;
    await authProvider.login('admin@iumec.org', 'password');
    expect(authProvider.isTwoFactorRequired, isTrue);

    final verifySuccess = await authProvider.verify2Fa('123456');
    expect(verifySuccess, isTrue);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.isTwoFactorRequired, isFalse);
    expect(authProvider.user?.name, 'Admin Test 2FA');
  });

  test('2FA challenge verification fails with wrong TOTP code and retains 2FA state', () async {
    mockRepo.shouldRequire2Fa = true;
    await authProvider.login('admin@iumec.org', 'password');
    expect(authProvider.isTwoFactorRequired, isTrue);

    final verifySuccess = await authProvider.verify2Fa('000000');
    expect(verifySuccess, isFalse);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.isTwoFactorRequired, isTrue);
    expect(authProvider.errorMessage, contains('Código de verificación 2FA incorrecto'));
  });

  test('cancel2Fa resets the state to unauthenticated', () async {
    mockRepo.shouldRequire2Fa = true;
    await authProvider.login('admin@iumec.org', 'password');
    expect(authProvider.isTwoFactorRequired, isTrue);

    authProvider.cancel2Fa();
    expect(authProvider.isTwoFactorRequired, isFalse);
    expect(authProvider.challengeToken, isNull);
    expect(authProvider.status, AuthStatus.unauthenticated);
  });
}
