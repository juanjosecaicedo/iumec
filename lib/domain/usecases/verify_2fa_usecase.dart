import 'package:injectable/injectable.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class Verify2FaUseCase {
  final AuthRepository _repository;
  const Verify2FaUseCase(this._repository);

  Future<User> call({
    required String challengeToken,
    required String code,
    bool isRecoveryCode = false,
  }) =>
      _repository.verify2Fa(
        challengeToken: challengeToken,
        code: code,
        isRecoveryCode: isRecoveryCode,
      );
}
