import 'package:injectable/injectable.dart';
import '../../entities/worship_reminder_rule.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class SaveWorshipReminderRuleUseCase {
  final WorshipTemplatesRepository _repository;
  const SaveWorshipReminderRuleUseCase(this._repository);

  Future<WorshipReminderRule> call(WorshipReminderRule rule) =>
      _repository.saveRule(rule);
}
