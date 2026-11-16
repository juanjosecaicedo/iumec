import 'package:injectable/injectable.dart';
import '../entities/testimony.dart';
import '../repositories/testimony_repository.dart';

@lazySingleton
class EncourageTestimonyUseCase {
  final TestimonyRepository _repository;
  const EncourageTestimonyUseCase(this._repository);

  Future<Testimony> call({
    required int testimonyId,
    required int memberId,
  }) => _repository.toggleEncourage(
        testimonyId: testimonyId,
        memberId: memberId,
      );
}
