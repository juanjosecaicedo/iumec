import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_group.dart';
import 'package:iumec/domain/entities/worship_plan_source.dart';
import 'package:iumec/domain/entities/worship_position.dart';
import 'package:iumec/domain/entities/worship_reminder_rule.dart';
import 'package:iumec/domain/entities/worship_template.dart';
import 'package:iumec/domain/entities/worship_template_plan_result.dart';
import 'package:iumec/domain/repositories/worship_templates_repository.dart';
import 'package:iumec/domain/usecases/worship_templates/create_plan_from_template_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/delete_worship_reminder_rule_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/delete_worship_template_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/list_template_groups_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/list_template_positions_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/list_template_sources_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/list_worship_reminder_rules_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/list_worship_templates_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/save_worship_reminder_rule_usecase.dart';
import 'package:iumec/domain/usecases/worship_templates/save_worship_template_usecase.dart';
import 'package:iumec/presentation/providers/worship_reminder_rules_provider.dart';
import 'package:iumec/presentation/providers/worship_template_form_provider.dart';
import 'package:iumec/presentation/providers/worship_templates_provider.dart';

const sundayTemplate = WorshipTemplate(
  id: 1,
  name: 'Culto dominical',
  planTitle: 'Culto',
  moments: [
    WorshipTemplateMoment(title: 'Oración', durationMinutes: 5),
    WorshipTemplateMoment(title: 'Mensaje'),
  ],
  slots: [
    WorshipTemplateSlot(positionId: 2, positionName: 'Voz', memberId: 5),
  ],
);

final sundaySource = WorshipPlanSource(
  isEvent: false,
  serviceId: 2,
  date: '2026-12-06',
  title: 'Culto de domingo',
  startsAt: DateTime(2026, 12, 6, 10),
);

class FakeWorshipTemplatesRepository implements WorshipTemplatesRepository {
  List<WorshipTemplate> templates = [
    sundayTemplate,
    const WorshipTemplate(id: 2, name: 'Vigilia'),
  ];
  List<WorshipReminderRule> rules = [
    const WorshipReminderRule(
      id: 1,
      daysBefore: 3,
      hour: 18,
      minute: 0,
      audience: WorshipReminderAudience.pending,
    ),
  ];
  Failure? failure;
  Failure? saveFailure;
  WorshipTemplate? saved;
  WorshipReminderRule? savedRule;
  int? usedTemplate;
  WorshipTemplatePlanResult result = const WorshipTemplatePlanResult(
    planId: 9,
    scheduledCount: 2,
    skipped: [WorshipTemplateIssue(fullName: 'Ana', reason: 'No está')],
    openPositions: [WorshipTemplateIssue(positionName: 'Batería')],
  );

  void _check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<List<WorshipTemplate>> getTemplates() async {
    _check();
    return templates;
  }

  @override
  Future<WorshipTemplate> saveTemplate(WorshipTemplate template) async {
    if (saveFailure != null) throw saveFailure!;
    saved = template;
    return template;
  }

  @override
  Future<void> deleteTemplate(int id) async {
    if (saveFailure != null) throw saveFailure!;
    templates = templates.where((t) => t.id != id).toList();
  }

  @override
  Future<WorshipTemplatePlanResult> createPlan(
    int templateId,
    WorshipPlanSource source,
  ) async {
    usedTemplate = templateId;
    return result;
  }

  @override
  Future<List<WorshipPlanSource>> getPlanSources(DateTime from, DateTime to) async =>
      [sundaySource];

  @override
  Future<List<WorshipPosition>> getPositions() async => const [
    WorshipPosition(id: 2, name: 'Voz'),
  ];

  @override
  Future<List<WorshipGroup>> getGroups() async => const [
    WorshipGroup(
      id: 3,
      teamId: 1,
      name: 'Alabanza',
      members: [WorshipGroupMember(memberId: 5, fullName: 'Lucía Pardo')],
    ),
  ];

  @override
  Future<List<WorshipReminderRule>> getRules() async {
    _check();
    return rules;
  }

  @override
  Future<WorshipReminderRule> saveRule(WorshipReminderRule rule) async {
    if (saveFailure != null) throw saveFailure!;
    savedRule = rule;
    return WorshipReminderRule(
      id: rule.id == 0 ? 7 : rule.id,
      templateId: rule.templateId,
      daysBefore: rule.daysBefore,
      hour: rule.hour,
      minute: rule.minute,
      audience: rule.audience,
    );
  }

  @override
  Future<void> deleteRule(int id) async {
    rules = rules.where((r) => r.id != id).toList();
  }
}

WorshipTemplatesProvider templatesProvider(FakeWorshipTemplatesRepository r) =>
    WorshipTemplatesProvider(
      ListWorshipTemplatesUseCase(r),
      DeleteWorshipTemplateUseCase(r),
      ListTemplateSourcesUseCase(r),
      CreatePlanFromTemplateUseCase(r),
    );

WorshipTemplateFormProvider formProvider(FakeWorshipTemplatesRepository r) =>
    WorshipTemplateFormProvider(
      SaveWorshipTemplateUseCase(r),
      ListTemplatePositionsUseCase(r),
      ListTemplateGroupsUseCase(r),
    );

WorshipReminderRulesProvider rulesProvider(FakeWorshipTemplatesRepository r) =>
    WorshipReminderRulesProvider(
      ListWorshipReminderRulesUseCase(r),
      SaveWorshipReminderRuleUseCase(r),
      DeleteWorshipReminderRuleUseCase(r),
      ListWorshipTemplatesUseCase(r),
    );
