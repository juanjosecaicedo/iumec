import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class ChooseAvatarPresetUseCase {
  final MemberAvatarRepository _repository;
  const ChooseAvatarPresetUseCase(this._repository);

  Future<MemberAvatar> call({required int memberId, required String preset}) =>
      _repository.choosePreset(memberId: memberId, preset: preset);
}
