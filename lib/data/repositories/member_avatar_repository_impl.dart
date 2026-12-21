import 'package:injectable/injectable.dart';
import '../../domain/entities/member_avatar.dart';
import '../../domain/repositories/member_avatar_repository.dart';
import '../sources/remote/member_avatar_remote_data_source.dart';

@LazySingleton(as: MemberAvatarRepository)
class MemberAvatarRepositoryImpl implements MemberAvatarRepository {
  final MemberAvatarRemoteDataSource _remote;
  const MemberAvatarRepositoryImpl(this._remote);

  @override
  Future<List<AvatarPreset>> getPresets() => _remote.getPresets();

  @override
  Future<MemberAvatar> choosePreset({required int memberId, required String preset}) =>
      _remote.choosePreset(memberId: memberId, preset: preset);

  @override
  Future<MemberAvatar> chooseInitials({required int memberId, required String color}) =>
      _remote.chooseInitials(memberId: memberId, color: color);

  @override
  Future<MemberAvatar> uploadPhoto({required int memberId, required AvatarPhoto photo}) =>
      _remote.uploadPhoto(memberId: memberId, photo: photo);

  @override
  Future<MemberAvatar> remove({required int memberId}) => _remote.remove(memberId: memberId);
}
