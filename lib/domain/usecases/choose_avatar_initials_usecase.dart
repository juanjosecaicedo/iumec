import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_cache.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class ChooseAvatarInitialsUseCase {
  final MemberAvatarRepository _repository;
  final MemberAvatarCache _cache;
  const ChooseAvatarInitialsUseCase(this._repository, this._cache);

  /// Saves the initials color and drops the old picture from the cache.
  Future<MemberAvatar> call({required int memberId, required String color, String? previousUrl}) async {
    final avatar = await _repository.chooseInitials(memberId: memberId, color: color);
    await _cache.replace(previousUrl: previousUrl);
    return avatar;
  }
}
