import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_cache.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class RemoveMemberAvatarUseCase {
  final MemberAvatarRepository _repository;
  final MemberAvatarCache _cache;
  const RemoveMemberAvatarUseCase(this._repository, this._cache);

  /// Back to initials; the old picture leaves the cache too.
  Future<MemberAvatar> call({required int memberId, String? previousUrl}) async {
    final avatar = await _repository.remove(memberId: memberId);
    await _cache.replace(previousUrl: previousUrl);
    return avatar;
  }
}
