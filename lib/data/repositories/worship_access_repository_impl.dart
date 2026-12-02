import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_ability.dart';
import '../../domain/repositories/worship_access_repository.dart';
import '../models/worship_access_model.dart';
import '../sources/remote/worship_api.dart';

@LazySingleton(as: WorshipAccessRepository)
class WorshipAccessRepositoryImpl implements WorshipAccessRepository {
  final WorshipApi _api;
  const WorshipAccessRepositoryImpl(this._api);

  @override
  Future<WorshipAccessInfo> getAccess() async =>
      WorshipAccessModel.fromJson(await _api.get('worship/me'));
}
