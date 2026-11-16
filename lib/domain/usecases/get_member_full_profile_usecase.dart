import 'package:injectable/injectable.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class GetMemberFullProfileUseCase {
  final MemberSettingsRepository _repository;
  const GetMemberFullProfileUseCase(this._repository);

  Future<MemberFullProfile> call({required int memberId}) =>
      _repository.getProfile(memberId: memberId);
}
