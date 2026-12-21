import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class GetAvatarPresetsUseCase {
  final MemberAvatarRepository _repository;
  const GetAvatarPresetsUseCase(this._repository);

  Future<List<AvatarPreset>> call() => _repository.getPresets();
}
