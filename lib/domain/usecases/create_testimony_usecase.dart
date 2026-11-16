import 'package:injectable/injectable.dart';
import '../entities/testimony.dart';
import '../repositories/testimony_repository.dart';

@lazySingleton
class CreateTestimonyUseCase {
  final TestimonyRepository _repository;
  const CreateTestimonyUseCase(this._repository);

  Future<Testimony> call(CreateTestimonyParams params) =>
      _repository.createTestimony(params);
}
