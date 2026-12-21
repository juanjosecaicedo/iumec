import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class RemoveMemberAvatarUseCase {
  final MemberAvatarRepository _repository;
  const RemoveMemberAvatarUseCase(this._repository);

  Future<MemberAvatar> call({required int memberId}) => _repository.remove(memberId: memberId);
}
