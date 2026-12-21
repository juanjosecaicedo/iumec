import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_cache.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class ChooseAvatarPresetUseCase {
  final MemberAvatarRepository _repository;
  final MemberAvatarCache _cache;
  const ChooseAvatarPresetUseCase(this._repository, this._cache);

  /// Saves the pack avatar, then swaps [previousUrl] for it in the cache.
  Future<MemberAvatar> call({required int memberId, required String preset, String? previousUrl}) async {
    final avatar = await _repository.choosePreset(memberId: memberId, preset: preset);
    await _cache.replace(previousUrl: previousUrl, currentUrl: avatar.url);
    return avatar;
  }
}
