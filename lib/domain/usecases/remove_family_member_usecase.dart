import 'package:injectable/injectable.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class RemoveFamilyMemberUseCase {
  final MemberSettingsRepository _repository;
  const RemoveFamilyMemberUseCase(this._repository);

  Future<void> call({
    required int familyMemberId,
    required int memberId,
  }) => _repository.removeFamilyMember(
        familyMemberId: familyMemberId,
        memberId: memberId,
      );
}
