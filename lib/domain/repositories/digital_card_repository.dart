import '../entities/member_card.dart';

abstract class DigitalCardRepository {
  Future<MemberCard> getDigitalCard({required int memberId});
}
