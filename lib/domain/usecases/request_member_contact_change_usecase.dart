import 'package:injectable/injectable.dart';
import '../entities/member_contact_field.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class RequestMemberContactChangeUseCase {
  final MemberSettingsRepository _repository;
  const RequestMemberContactChangeUseCase(this._repository);

  /// Returns the id of the pending change to confirm with the code.
  Future<String> call({
    required MemberContactField field,
    required String value,
  }) => _repository.requestContactChange(field: field, value: value);
}
