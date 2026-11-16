import 'package:injectable/injectable.dart';
import '../entities/offering.dart';
import '../repositories/offering_repository.dart';

@lazySingleton
class GetOfferingCategoriesUseCase {
  final OfferingRepository _repository;
  const GetOfferingCategoriesUseCase(this._repository);

  Future<List<OfferingCategory>> call({required int memberId}) =>
      _repository.getCategories(memberId: memberId);
}
