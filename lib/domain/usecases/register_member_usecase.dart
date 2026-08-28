import 'package:injectable/injectable.dart';
import '../entities/register_member_params.dart';
import '../repositories/member_repository.dart';

@lazySingleton
class RegisterMemberUseCase {
  final MemberRepository _repository;
  const RegisterMemberUseCase(this._repository);

  Future<void> call(RegisterMemberParams params) =>
      _repository.registerMember(params);
}
