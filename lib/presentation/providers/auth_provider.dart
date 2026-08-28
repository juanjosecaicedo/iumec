import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

enum AuthStatus { unknown, unauthenticated, authenticating, authenticated, error }

@lazySingleton
class AuthProvider extends ChangeNotifier {
  final LoginUseCase _login;
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;

  AuthProvider(this._login, this._getCurrentUser, this._logout);

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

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
    notifyListeners();
    try {
      _user = await _login(email: email, password: password);
      _status = AuthStatus.authenticated;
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

  Future<void> logout() async {
    await _logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
