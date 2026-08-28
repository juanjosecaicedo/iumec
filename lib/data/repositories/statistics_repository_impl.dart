import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/token_storage.dart';
import '../../domain/entities/member_statistics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../sources/remote/statistics_remote_data_source.dart';

@LazySingleton(as: StatisticsRepository)
class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsRemoteDataSource _remoteSource;
  final TokenStorage _tokenStorage;
  const StatisticsRepositoryImpl(this._remoteSource, this._tokenStorage);

  @override
  Future<MemberStatistics> getMemberStatistics() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const ServerFailure('No hay una sesión activa.');
    }
    return _remoteSource.getStatistics(token);
  }
}
