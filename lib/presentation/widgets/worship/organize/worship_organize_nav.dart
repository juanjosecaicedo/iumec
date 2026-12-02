import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../providers/member_session_provider.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_organizers_provider.dart';
import '../../../providers/worship_reminder_rules_provider.dart';
import '../../../providers/worship_scheduling_provider.dart';
import '../../../providers/worship_settings_provider.dart';
import '../../../providers/worship_templates_provider.dart';
import '../../../screens/worship/worship_organize_groups_screen.dart';
import '../../../screens/worship/worship_organize_organizers_screen.dart';
import '../../../screens/worship/worship_organize_positions_screen.dart';
import '../../../screens/worship/worship_organize_scheduling_screen.dart';

/// Refreshes templates and reminder summaries when registered and permitted.
Future<void> refreshWorshipOrganizeExtras(WorshipAccessProvider access) async {
  final canSchedule = access.can(WorshipAbility.schedule);
  final canSettings = access.can(WorshipAbility.manageSettings);
  await Future.wait([
    if ((canSchedule || canSettings) &&
        sl.isRegistered<WorshipTemplatesProvider>())
      sl<WorshipTemplatesProvider>().load(),
    if (canSettings && sl.isRegistered<WorshipReminderRulesProvider>())
      sl<WorshipReminderRulesProvider>().load(),
  ]);
}

Future<T?> _open<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

Future<void> openWorshipScheduling(BuildContext context) => _open(
  context,
  ChangeNotifierProvider.value(
    value: sl<WorshipSchedulingProvider>(),
    child: const WorshipOrganizeSchedulingScreen(),
  ),
);

Future<void> openWorshipGroups(BuildContext context) => _open(
  context,
  ChangeNotifierProvider.value(
    value: sl<WorshipSettingsProvider>(),
    child: const WorshipOrganizeGroupsScreen(),
  ),
);

Future<void> openWorshipPositions(BuildContext context) => _open(
  context,
  ChangeNotifierProvider.value(
    value: sl<WorshipSettingsProvider>(),
    child: const WorshipOrganizePositionsScreen(),
  ),
);

Future<void> openWorshipOrganizers(BuildContext context) => _open(
  context,
  MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: sl<WorshipOrganizersProvider>()),
      ChangeNotifierProvider.value(value: sl<WorshipSettingsProvider>()),
    ],
    child: WorshipOrganizeOrganizersScreen(
      currentMemberId: sl<MemberSessionProvider>().profile?.id,
    ),
  ),
);
