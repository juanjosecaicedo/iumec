import '../entities/worship_group.dart';
import '../entities/worship_plan_source.dart';
import '../entities/worship_position.dart';
import '../entities/worship_reminder_rule.dart';
import '../entities/worship_template.dart';
import '../entities/worship_template_plan_result.dart';

abstract class WorshipTemplatesRepository {
  Future<List<WorshipTemplate>> getTemplates();
  Future<WorshipTemplate> saveTemplate(WorshipTemplate template);
  Future<void> deleteTemplate(int id);
  Future<WorshipTemplatePlanResult> createPlan(
    int templateId,
    WorshipPlanSource source,
  );
  Future<List<WorshipPlanSource>> getPlanSources(DateTime from, DateTime to);
  Future<List<WorshipPosition>> getPositions();
  Future<List<WorshipGroup>> getGroups();

  Future<List<WorshipReminderRule>> getRules();
  Future<WorshipReminderRule> saveRule(WorshipReminderRule rule);
  Future<void> deleteRule(int id);
}
