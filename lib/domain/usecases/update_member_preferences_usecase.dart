import 'package:injectable/injectable.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class UpdateMemberPreferencesUseCase {
  final MemberSettingsRepository _repository;
  const UpdateMemberPreferencesUseCase(this._repository);

  Future<MemberPreferences> call({
    required int memberId,
    required MemberPreferences preferences,
  }) => _repository.updatePreferences(
        memberId: memberId,
        preferences: preferences,
      );
}
