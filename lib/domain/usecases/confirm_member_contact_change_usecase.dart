import 'package:injectable/injectable.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class ConfirmMemberContactChangeUseCase {
  final MemberSettingsRepository _repository;
  const ConfirmMemberContactChangeUseCase(this._repository);

  Future<MemberFullProfile> call({
    required String changeId,
    required String code,
  }) => _repository.confirmContactChange(changeId: changeId, code: code);
}
