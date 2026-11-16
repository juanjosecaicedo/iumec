import '../entities/member_birthday.dart';
import '../entities/spiritual_profile.dart';

abstract class MemberCommunityRepository {
  Future<SpiritualProfile> getSpiritualProfile({required int memberId});
  Future<List<MemberBirthday>> getBirthdays({required int memberId});
}
