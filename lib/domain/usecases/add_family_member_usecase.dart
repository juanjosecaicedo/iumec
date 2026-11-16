import 'package:injectable/injectable.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class AddFamilyMemberUseCase {
  final MemberSettingsRepository _repository;
  const AddFamilyMemberUseCase(this._repository);

  Future<MemberFamily> call({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  }) => _repository.addFamilyMember(
        memberId: memberId,
        targetDocumentNumber: targetDocumentNumber,
        relationship: relationship,
      );
}
