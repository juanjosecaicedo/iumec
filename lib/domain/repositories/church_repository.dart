import '../entities/church.dart';

abstract class ChurchRepository {
  Future<List<Church>> getChurches();
}
