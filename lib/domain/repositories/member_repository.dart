import '../entities/register_member_params.dart';

abstract class MemberRepository {
  Future<void> registerMember(RegisterMemberParams params);
}
