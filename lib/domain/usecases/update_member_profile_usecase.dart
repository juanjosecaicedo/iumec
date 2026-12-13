import 'package:injectable/injectable.dart';
import '../entities/member_profile_changes.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class UpdateMemberProfileUseCase {
  final MemberSettingsRepository _repository;
  const UpdateMemberProfileUseCase(this._repository);

  Future<MemberFullProfile> call({
    required int memberId,
    required MemberProfileChanges changes,
  }) => _repository.updateProfile(memberId: memberId, changes: changes);
}
