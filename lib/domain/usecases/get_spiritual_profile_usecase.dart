import 'package:injectable/injectable.dart';
import '../entities/spiritual_profile.dart';
import '../repositories/member_community_repository.dart';

@lazySingleton
class GetSpiritualProfileUseCase {
  final MemberCommunityRepository _repository;
  const GetSpiritualProfileUseCase(this._repository);

  Future<SpiritualProfile> call({required int memberId}) =>
      _repository.getSpiritualProfile(memberId: memberId);
}
