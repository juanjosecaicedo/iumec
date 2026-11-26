import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:iumec/data/sources/remote/auth_remote_data_source.dart';
import 'package:iumec/presentation/screens/login_screen.dart';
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
  bool? sentAsRecoveryCode;
  Completer<void>? pendingVerification;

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
    bool isRecoveryCode = false,
  }) async {
    sentAsRecoveryCode = isRecoveryCode;
    await pendingVerification?.future;
    if (isRecoveryCode && code == 'aBcDe-FgHiJ') {
      return const User(id: '1', name: 'Recovered', email: 'admin@iumec.org');
    }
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

/// The code screens are designed for a phone held upright.
void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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

  Future<void> openTwoFactorScreen(WidgetTester tester) async {
    _usePhoneScreen(tester);
    mockRepo.shouldRequire2Fa = true;
    await authProvider.login('admin@iumec.org', 'password');
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider.value(
        value: authProvider,
        child: const LoginScreen(initialMode: AuthMode.admin),
      ),
    ));
  }

  Future<void> typeAndVerify(
      WidgetTester tester, String key, String code) async {
    await tester.enterText(find.byKey(ValueKey(key)), code);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('otp_submit')));
    await tester.pump();
  }

  bool canVerify(WidgetTester tester) =>
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('otp_submit')))
          .onPressed !=
      null;

  testWidgets('verify stays off until the six digits are typed',
      (tester) async {
    await openTwoFactorScreen(tester);
    expect(find.text('admin@iumec.org'), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('otp_code_field')), '12345');
    await tester.pump();
    expect(canVerify(tester), isFalse);

    await tester.enterText(
        find.byKey(const ValueKey('otp_code_field')), '123456');
    await tester.pump();
    expect(canVerify(tester), isTrue);
  });

  testWidgets('the code screen stays while verifying and explains a failure',
      (tester) async {
    await openTwoFactorScreen(tester);
    mockRepo.pendingVerification = Completer<void>();

    await typeAndVerify(tester, 'otp_code_field', '000000');
    expect(find.text('Verifying...'), findsOneWidget);

    mockRepo.pendingVerification!.complete();
    await tester.pumpAndSettle();
    const message = 'Código de verificación 2FA incorrecto';
    expect(find.text(message), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('otp_code_field')), '00000');
    await tester.pump();
    expect(find.text(message), findsNothing);
  });

  testWidgets('a recovery code can replace the app code', (tester) async {
    await openTwoFactorScreen(tester);

    await tester.tap(find.byKey(const ValueKey('two_factor_toggle_mode')));
    await tester.pump();
    expect(find.text('Recovery code'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(canVerify(tester), isFalse);
    await typeAndVerify(tester, 'recovery_code_field', ' aBcDe-FgHiJ ');
    await tester.pumpAndSettle();

    expect(mockRepo.sentAsRecoveryCode, isTrue);
    expect(authProvider.isAuthenticated, isTrue);
  });

  test('the recovery code travels under its own field', () async {
    final bodies = <Object?>[];
    final source = AuthRemoteDataSource(MockClient((request) async {
      bodies.add(jsonDecode(request.body));
      return http.Response('{"message":"no"}', 422);
    }));

    for (final isRecoveryCode in [true, false]) {
      await expectLater(
        source.verify2Fa(
            challengeToken: 't', code: 'x', isRecoveryCode: isRecoveryCode),
        throwsA(isA<ValidationFailure>()),
      );
    }

    expect(bodies, [
      {'recovery_code': 'x', 'device_name': 'mobile'},
      {'code': 'x', 'device_name': 'mobile'},
    ]);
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
