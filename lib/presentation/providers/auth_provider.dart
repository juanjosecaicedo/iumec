import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/verify_2fa_usecase.dart';

enum AuthStatus {
  unknown,
  unauthenticated,
  authenticating,
  twoFactorRequired,
  authenticated,
  error,
}

@lazySingleton
class AuthProvider extends ChangeNotifier {
  final LoginUseCase _login;
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;
  final Verify2FaUseCase _verify2Fa;

  AuthProvider(
    this._login,
    this._getCurrentUser,
    this._logout,
    this._verify2Fa,
  );

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _errorMessage;
  String? _challengeToken;
  String? _pendingEmail;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  String? get challengeToken => _challengeToken;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  /// Stays true while the code is being verified.
  bool get isTwoFactorRequired => _challengeToken != null;

  /// Account waiting for its second factor.
  String? get pendingEmail => _pendingEmail;

  Future<void> restoreSession() async {
    try {
      _user = await _getCurrentUser();
      _status = AuthStatus.authenticated;
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    _challengeToken = null;
    _pendingEmail = email;
    notifyListeners();
    try {
      _user = await _login(email: email, password: password);
      _status = AuthStatus.authenticated;
      _challengeToken = null;
    } on TwoFactorRequiredFailure catch (f) {
      _status = AuthStatus.twoFactorRequired;
      _challengeToken = f.challengeToken;
      _errorMessage = null;
    } on ValidationFailure catch (f) {
      _status = AuthStatus.error;
      _errorMessage = f.message;
    } on NetworkFailure catch (f) {
      _status = AuthStatus.error;
      _errorMessage = f.message;
    } on ServerFailure catch (f) {
      _status = AuthStatus.error;
      _errorMessage = f.message;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = 'Error inesperado. Intenta de nuevo.';
    } finally {
      notifyListeners();
    }
    return _status == AuthStatus.authenticated;
  }

  Future<bool> verify2Fa(String code, {bool isRecoveryCode = false}) async {
    if (_challengeToken == null) {
      _status = AuthStatus.error;
      _errorMessage = 'No hay un desafío 2FA activo.';
      notifyListeners();
      return false;
    }

    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _verify2Fa(
        challengeToken: _challengeToken!,
        code: code,
        isRecoveryCode: isRecoveryCode,
      );
      _status = AuthStatus.authenticated;
      _challengeToken = null;
    } on ValidationFailure catch (f) {
      _status = AuthStatus.twoFactorRequired;
      _errorMessage = f.message;
    } on NetworkFailure catch (f) {
      _status = AuthStatus.twoFactorRequired;
      _errorMessage = f.message;
    } on ServerFailure catch (f) {
      _status = AuthStatus.twoFactorRequired;
      _errorMessage = f.message;
    } catch (_) {
      _status = AuthStatus.twoFactorRequired;
      _errorMessage = 'Código 2FA inválido. Intenta nuevamente.';
    } finally {
      notifyListeners();
    }
    return _status == AuthStatus.authenticated;
  }

  void cancel2Fa() {
    _status = AuthStatus.unauthenticated;
    _challengeToken = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _logout();
    _user = null;
    _challengeToken = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
