import 'package:injectable/injectable.dart';
import '../../entities/worship_organizer.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListWorshipOrganizersUseCase {
  final WorshipOrganizeRepository _repository;
  const ListWorshipOrganizersUseCase(this._repository);

  Future<List<WorshipOrganizer>> call() => _repository.getOrganizers();
}
