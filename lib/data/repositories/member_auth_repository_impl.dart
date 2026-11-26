import 'package:injectable/injectable.dart';

import '../../domain/entities/member_sign_in.dart';
import '../../domain/repositories/member_auth_repository.dart';
import '../sources/remote/member_auth_remote_data_source.dart';

@LazySingleton(as: MemberAuthRepository)
class MemberAuthRepositoryImpl implements MemberAuthRepository {
  final MemberAuthRemoteDataSource _remote;
  const MemberAuthRepositoryImpl(this._remote);

  @override
  Future<String> requestCode(String documentNumber) =>
      _remote.requestCode(documentNumber);

  @override
  Future<MemberSignIn> verifyCode(String challengeId, String code) =>
      _remote.verifyCode(challengeId, code);

  @override
  Future<void> logout() => _remote.logout();
}
