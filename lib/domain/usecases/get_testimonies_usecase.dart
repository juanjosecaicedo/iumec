import 'package:injectable/injectable.dart';
import '../entities/testimony.dart';
import '../repositories/testimony_repository.dart';

@lazySingleton
class GetTestimoniesUseCase {
  final TestimonyRepository _repository;
  const GetTestimoniesUseCase(this._repository);

  Future<List<Testimony>> call({
    required int memberId,
    bool mine = false,
    String? category,
  }) => _repository.getTestimonies(
        memberId: memberId,
        mine: mine,
        category: category,
      );
}
