import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/register_member_params.dart';
import '../../domain/usecases/register_member_usecase.dart';

enum RegistrationStatus { idle, loading, success, error }

class RegistrationProvider extends ChangeNotifier {
  final RegisterMemberUseCase _registerMember;

  RegistrationProvider(this._registerMember);

  RegistrationStatus _status = RegistrationStatus.idle;
  String? _errorMessage;

  RegistrationStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> submit(RegisterMemberParams params) async {
    _status = RegistrationStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _registerMember(params);
      _status = RegistrationStatus.success;
    } on ServerFailure catch (f) {
      _status = RegistrationStatus.error;
      _errorMessage = f.message;
    } on NetworkFailure catch (f) {
      _status = RegistrationStatus.error;
      _errorMessage = f.message;
    } catch (_) {
      _status = RegistrationStatus.error;
      _errorMessage = 'Error inesperado. Intenta de nuevo.';
    } finally {
      notifyListeners();
    }
  }

  void resetStatus() {
    _status = RegistrationStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
