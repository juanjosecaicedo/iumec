import '../entities/testimony.dart';

abstract class TestimonyRepository {
  Future<List<Testimony>> getTestimonies({
    required int memberId,
    bool mine = false,
    String? category,
  });

  Future<Testimony> createTestimony(CreateTestimonyParams params);

  Future<Testimony> toggleEncourage({
    required int testimonyId,
    required int memberId,
  });
}
