import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/domain/repositories/worship_access_repository.dart';
import 'package:iumec/domain/usecases/get_worship_access_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/add_worship_group_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/add_worship_organizer_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/assign_schedule_person_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/create_schedule_plan_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/delete_worship_position_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_available_teams_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_plan_sources_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_plan_availability_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_schedule_plans_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_worship_groups_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_worship_organizers_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/list_worship_positions_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/load_schedule_plan_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/publish_schedule_plan_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/remove_schedule_person_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/remove_worship_group_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/remove_worship_organizer_usecase.dart';
import 'package:iumec/domain/usecases/worship_organize/save_worship_position_usecase.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/providers/worship_organize_provider.dart';
import 'package:iumec/presentation/providers/worship_organizers_provider.dart';
import 'package:iumec/presentation/providers/worship_schedule_editor_provider.dart';
import 'package:iumec/presentation/providers/worship_scheduling_provider.dart';
import 'package:iumec/presentation/providers/worship_settings_provider.dart';

import 'fake_worship_organize_repository.dart';

class _Access implements WorshipAccessRepository {
  final Set<WorshipAbility> abilities;
  _Access(this.abilities);
  @override
  Future<WorshipAccessInfo> getAccess() async =>
      WorshipAccessInfo(hasAccess: true, abilities: abilities);
}

Future<WorshipAccessProvider> accessWith(Set<WorshipAbility> abilities) async {
  final p = WorshipAccessProvider(GetWorshipAccessUseCase(_Access(abilities)));
  await p.load();
  return p;
}

WorshipOrganizeProvider panelProvider(FakeWorshipOrganizeRepository r) =>
    WorshipOrganizeProvider(
      ListPlanSourcesUseCase(r),
      ListSchedulePlansUseCase(r),
      ListWorshipGroupsUseCase(r),
      ListWorshipPositionsUseCase(r),
    );

WorshipSchedulingProvider schedulingProvider(FakeWorshipOrganizeRepository r) =>
    WorshipSchedulingProvider(
      ListSchedulePlansUseCase(r),
      ListPlanSourcesUseCase(r),
      CreateSchedulePlanUseCase(r),
    );

WorshipScheduleEditorProvider editorProvider(FakeWorshipOrganizeRepository r) =>
    WorshipScheduleEditorProvider(
      LoadSchedulePlanUseCase(r),
      ListWorshipPositionsUseCase(r),
      ListWorshipGroupsUseCase(r),
      ListPlanAvailabilityUseCase(r),
      AssignSchedulePersonUseCase(r),
      RemoveSchedulePersonUseCase(r),
      PublishSchedulePlanUseCase(r),
    );

WorshipOrganizersProvider organizersProvider(FakeWorshipOrganizeRepository r) =>
    WorshipOrganizersProvider(
      ListWorshipOrganizersUseCase(r),
      AddWorshipOrganizerUseCase(r),
      RemoveWorshipOrganizerUseCase(r),
    );

WorshipSettingsProvider settingsProvider(FakeWorshipOrganizeRepository r) =>
    WorshipSettingsProvider(
      ListWorshipGroupsUseCase(r),
      ListAvailableTeamsUseCase(r),
      AddWorshipGroupUseCase(r),
      RemoveWorshipGroupUseCase(r),
      ListWorshipPositionsUseCase(r),
      SaveWorshipPositionUseCase(r),
      DeleteWorshipPositionUseCase(r),
    );
