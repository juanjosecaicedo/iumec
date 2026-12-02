import 'package:injectable/injectable.dart';
import '../../entities/worship_reminder_rule.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class ListWorshipReminderRulesUseCase {
  final WorshipTemplatesRepository _repository;
  const ListWorshipReminderRulesUseCase(this._repository);

  Future<List<WorshipReminderRule>> call() => _repository.getRules();
}
