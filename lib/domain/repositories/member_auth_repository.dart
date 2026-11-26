import '../entities/member_sign_in.dart';

abstract class MemberAuthRepository {
  /// Asks for a code by email and returns the id needed to verify it.
  Future<String> requestCode(String documentNumber);

  Future<MemberSignIn> verifyCode(String challengeId, String code);

  Future<void> logout();
}
