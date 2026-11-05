import '../entities/church.dart';
import '../entities/church_page.dart';
import '../entities/church_planning_result.dart';

abstract class ChurchRepository {
  Future<List<Church>> getChurches();
  Future<ChurchPage> getChurchesPaged({
    int page = 1,
    int perPage = 15,
    String? search,
  });
  Future<ChurchPlanningResult> getChurchPlanning({
    required int churchId,
    required String documentNumber,
    int? year,
    int? month,
  });
}
