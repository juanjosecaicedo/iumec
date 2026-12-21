import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class UploadAvatarPhotoUseCase {
  final MemberAvatarRepository _repository;
  const UploadAvatarPhotoUseCase(this._repository);

  Future<MemberAvatar> call({required int memberId, required AvatarPhoto photo}) =>
      _repository.uploadPhoto(memberId: memberId, photo: photo);
}
