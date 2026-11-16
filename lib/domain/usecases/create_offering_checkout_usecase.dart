import 'package:injectable/injectable.dart';
import '../entities/offering.dart';
import '../repositories/offering_repository.dart';

@lazySingleton
class CreateOfferingCheckoutUseCase {
  final OfferingRepository _repository;
  const CreateOfferingCheckoutUseCase(this._repository);

  Future<OfferingCheckoutResult> call({
    required int memberId,
    required int categoryId,
    required double amount,
    String? notes,
  }) => _repository.createCheckout(
        memberId: memberId,
        categoryId: categoryId,
        amount: amount,
        notes: notes,
      );
}
