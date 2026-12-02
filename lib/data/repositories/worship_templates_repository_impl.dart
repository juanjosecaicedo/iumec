import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/entities/worship_position.dart';
import '../../domain/entities/worship_reminder_rule.dart';
import '../../domain/entities/worship_template.dart';
import '../../domain/entities/worship_template_plan_result.dart';
import '../../domain/repositories/worship_templates_repository.dart';
import '../sources/remote/worship_templates_remote_data_source.dart';

@LazySingleton(as: WorshipTemplatesRepository)
class WorshipTemplatesRepositoryImpl implements WorshipTemplatesRepository {
  final WorshipTemplatesRemoteDataSource _remote;
  const WorshipTemplatesRepositoryImpl(this._remote);

  @override
  Future<List<WorshipTemplate>> getTemplates() => _remote.getTemplates();

  @override
  Future<WorshipTemplate> saveTemplate(WorshipTemplate template) =>
      _remote.saveTemplate(template);

  @override
  Future<void> deleteTemplate(int id) => _remote.deleteTemplate(id);

  @override
  Future<WorshipTemplatePlanResult> createPlan(
    int templateId,
    WorshipPlanSource source,
  ) => _remote.createPlan(templateId, source);

  @override
  Future<List<WorshipPlanSource>> getPlanSources(DateTime from, DateTime to) =>
      _remote.getPlanSources(from, to);

  @override
  Future<List<WorshipPosition>> getPositions() => _remote.getPositions();

  @override
  Future<List<WorshipGroup>> getGroups() => _remote.getGroups();

  @override
  Future<List<WorshipReminderRule>> getRules() => _remote.getRules();

  @override
  Future<WorshipReminderRule> saveRule(WorshipReminderRule rule) =>
      _remote.saveRule(rule);

  @override
  Future<void> deleteRule(int id) => _remote.deleteRule(id);
}
