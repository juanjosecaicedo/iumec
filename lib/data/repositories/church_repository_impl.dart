import 'package:injectable/injectable.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_page.dart';
import '../../domain/entities/church_planning_result.dart';
import '../../domain/repositories/church_repository.dart';
import '../sources/remote/church_remote_data_source.dart';

@LazySingleton(as: ChurchRepository)
class ChurchRepositoryImpl implements ChurchRepository {
  final ChurchRemoteDataSource _remoteSource;
  const ChurchRepositoryImpl(this._remoteSource);

  @override
  Future<List<Church>> getChurches() => _remoteSource.getChurches();

  @override
  Future<ChurchPage> getChurchesPaged({
    int page = 1,
    int perPage = 15,
    String? search,
  }) => _remoteSource.getChurchesPaged(
    page: page,
    perPage: perPage,
    search: search,
  );

  @override
  Future<ChurchPlanningResult> getChurchPlanning({
    required int churchId,
    required String documentNumber,
    int? year,
    int? month,
  }) => _remoteSource.getChurchPlanning(
    churchId: churchId,
    documentNumber: documentNumber,
    year: year,
    month: month,
  );
}
