import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class ChooseAvatarInitialsUseCase {
  final MemberAvatarRepository _repository;
  const ChooseAvatarInitialsUseCase(this._repository);

  Future<MemberAvatar> call({required int memberId, required String color}) =>
      _repository.chooseInitials(memberId: memberId, color: color);
}
