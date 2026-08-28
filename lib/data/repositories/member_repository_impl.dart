import 'package:injectable/injectable.dart';
import '../../domain/entities/register_member_params.dart';
import '../../domain/repositories/member_repository.dart';
import '../sources/remote/member_remote_data_source.dart';

@LazySingleton(as: MemberRepository)
class MemberRepositoryImpl implements MemberRepository {
  final MemberRemoteDataSource _remoteSource;
  const MemberRepositoryImpl(this._remoteSource);

  @override
  Future<void> registerMember(RegisterMemberParams params) =>
      _remoteSource.registerMember(params);
}
