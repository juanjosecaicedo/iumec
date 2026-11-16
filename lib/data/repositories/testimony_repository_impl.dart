import 'package:injectable/injectable.dart';
import '../../domain/entities/testimony.dart';
import '../../domain/repositories/testimony_repository.dart';
import '../sources/remote/testimony_remote_data_source.dart';

@LazySingleton(as: TestimonyRepository)
class TestimonyRepositoryImpl implements TestimonyRepository {
  final TestimonyRemoteDataSource _remote;
  const TestimonyRepositoryImpl(this._remote);

  @override
  Future<List<Testimony>> getTestimonies({
    required int memberId,
    bool mine = false,
    String? category,
  }) => _remote.getTestimonies(
        memberId: memberId,
        mine: mine,
        category: category,
      );

  @override
  Future<Testimony> createTestimony(CreateTestimonyParams params) =>
      _remote.createTestimony(params);

  @override
  Future<Testimony> toggleEncourage({
    required int testimonyId,
    required int memberId,
  }) => _remote.toggleEncourage(testimonyId: testimonyId, memberId: memberId);
}
