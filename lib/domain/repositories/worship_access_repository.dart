import '../entities/worship_ability.dart';

abstract class WorshipAccessRepository {
  Future<WorshipAccessInfo> getAccess();
}
