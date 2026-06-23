import '../entities/church.dart';
import '../entities/church_page.dart';

abstract class ChurchRepository {
  Future<List<Church>> getChurches();
  Future<ChurchPage> getChurchesPaged({
    int page = 1,
    int perPage = 15,
    String? search,
  });
}
