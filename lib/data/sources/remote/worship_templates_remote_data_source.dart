import 'package:injectable/injectable.dart';
import '../../../core/utils/worship_date_format.dart';
import '../../../domain/entities/worship_group.dart';
import '../../../domain/entities/worship_plan_source.dart';
import '../../../domain/entities/worship_position.dart';
import '../../../domain/entities/worship_reminder_rule.dart';
import '../../../domain/entities/worship_template.dart';
import '../../../domain/entities/worship_template_plan_result.dart';
import '../../models/worship_organize_json.dart';
import '../../models/worship_plan_model.dart';
import '../../models/worship_setup_model.dart';
import '../../models/worship_template_model.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipTemplatesRemoteDataSource {
  final WorshipApi _api;
  const WorshipTemplatesRemoteDataSource(this._api);

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      body['data'] is Map<String, dynamic>
      ? body['data'] as Map<String, dynamic>
      : body;

  Future<List<WorshipTemplate>> getTemplates() async => organizeItems(
    await _api.get('worship/templates'),
  ).map(WorshipTemplateModel.fromJson).toList();

  Future<WorshipTemplate> saveTemplate(WorshipTemplate t) async {
    final body = WorshipTemplateModel.toBody(t);
    final res = t.id == 0
        ? await _api.post('worship/templates', body: body)
        : await _api.put('worship/templates/${t.id}', body: body);
    return WorshipTemplateModel.fromJson(_data(res));
  }

  Future<void> deleteTemplate(int id) => _api.delete('worship/templates/$id');

  Future<WorshipTemplatePlanResult> createPlan(
    int templateId,
    WorshipPlanSource source,
  ) async => WorshipTemplateModel.planResult(
    await _api.post(
      'worship/templates/$templateId/plans',
      body: source.isEvent
          ? {'event_id': source.eventId}
          : {'service_id': source.serviceId, 'date': source.date},
    ),
  );

  Future<List<WorshipPlanSource>> getPlanSources(
    DateTime from,
    DateTime to,
  ) async => organizeItems(
    await _api.get(
      'worship/plan-sources',
      query: {'from': toWorshipApiDate(from), 'to': toWorshipApiDate(to)},
    ),
  ).map(WorshipPlanModel.source).toList();

  Future<List<WorshipPosition>> getPositions() async => organizeItems(
    await _api.get('worship/positions'),
  ).map(WorshipSetupModel.position).toList();

  Future<List<WorshipGroup>> getGroups() async => organizeItems(
    await _api.get('worship/teams'),
  ).map(WorshipSetupModel.group).toList();

  Future<List<WorshipReminderRule>> getRules() async => organizeItems(
    await _api.get('worship/reminder-rules'),
  ).map(WorshipTemplateModel.rule).toList();

  Future<WorshipReminderRule> saveRule(WorshipReminderRule r) async {
    final body = WorshipTemplateModel.ruleBody(r);
    final res = r.id == 0
        ? await _api.post('worship/reminder-rules', body: body)
        : await _api.put('worship/reminder-rules/${r.id}', body: body);
    return WorshipTemplateModel.rule(_data(res));
  }

  Future<void> deleteRule(int id) => _api.delete('worship/reminder-rules/$id');
}
