import 'package:injectable/injectable.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<User> call({required String email, required String password}) =>
      _repository.login(email: email, password: password);
}
