import 'package:injectable/injectable.dart';
import '../../domain/entities/member_birthday.dart';
import '../../domain/entities/spiritual_profile.dart';
import '../../domain/repositories/member_community_repository.dart';
import '../sources/remote/member_community_remote_data_source.dart';

@LazySingleton(as: MemberCommunityRepository)
class MemberCommunityRepositoryImpl implements MemberCommunityRepository {
  final MemberCommunityRemoteDataSource _remote;
  const MemberCommunityRepositoryImpl(this._remote);

  @override
  Future<SpiritualProfile> getSpiritualProfile({required int memberId}) =>
      _remote.getSpiritualProfile(memberId: memberId);

  @override
  Future<List<MemberBirthday>> getBirthdays({required int memberId}) =>
      _remote.getBirthdays(memberId: memberId);
}
