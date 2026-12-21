import '../entities/member_avatar.dart';

abstract class MemberAvatarRepository {
  Future<List<AvatarPreset>> getPresets();

  Future<MemberAvatar> choosePreset({required int memberId, required String preset});

  Future<MemberAvatar> uploadPhoto({required int memberId, required AvatarPhoto photo});

  /// Back to the initials; deletes the photo if there was one.
  Future<MemberAvatar> remove({required int memberId});
}
