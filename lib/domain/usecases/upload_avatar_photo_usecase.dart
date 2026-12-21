import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_cache.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class UploadAvatarPhotoUseCase {
  final MemberAvatarRepository _repository;
  final MemberAvatarCache _cache;
  const UploadAvatarPhotoUseCase(this._repository, this._cache);

  /// Uploads the photo, then stores those same bytes under its new URL, so it
  /// shows at once and is never downloaded back, and drops [previousUrl].
  Future<MemberAvatar> call({required int memberId, required AvatarPhoto photo, String? previousUrl}) async {
    final avatar = await _repository.uploadPhoto(memberId: memberId, photo: photo);
    await _cache.replace(previousUrl: previousUrl, currentUrl: avatar.url, bytes: photo.bytes);
    return avatar;
  }
}
