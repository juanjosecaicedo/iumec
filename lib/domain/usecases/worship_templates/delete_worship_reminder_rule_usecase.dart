import 'package:injectable/injectable.dart';

import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class DeleteWorshipReminderRuleUseCase {
  final WorshipTemplatesRepository _repository;
  const DeleteWorshipReminderRuleUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteRule(id);
}
