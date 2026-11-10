import 'package:injectable/injectable.dart';
import '../../core/utils/token_storage.dart';
import '../../domain/entities/register_member_params.dart';
import '../../domain/repositories/member_repository.dart';
import '../sources/remote/member_remote_data_source.dart';

@LazySingleton(as: MemberRepository)
class MemberRepositoryImpl implements MemberRepository {
  final MemberRemoteDataSource _remoteSource;
  final TokenStorage _tokenStorage;
  const MemberRepositoryImpl(this._remoteSource, this._tokenStorage);

  @override
  Future<void> registerMember(RegisterMemberParams params) async {
    final token = await _tokenStorage.readToken();
    return _remoteSource.registerMember(params, token: token);
  }
}
