import '../../presentation/providers/worship_access_provider.dart';
import '../../presentation/providers/worship_agenda_provider.dart';
import '../../presentation/providers/worship_chats_provider.dart';
import '../../presentation/providers/worship_next_service_provider.dart';
import '../../presentation/providers/worship_organize_provider.dart';
import '../../presentation/providers/worship_organizers_provider.dart';
import '../../presentation/providers/worship_plan_provider.dart';
import '../../presentation/providers/worship_reminder_rules_provider.dart';
import '../../presentation/providers/worship_scheduling_provider.dart';
import '../../presentation/providers/worship_settings_provider.dart';
import '../../presentation/providers/worship_songs_provider.dart';
import '../../presentation/providers/worship_templates_provider.dart';
import '../../presentation/providers/worship_unavailability_provider.dart';
import 'injection.dart';

/// Resets every cached worship singleton when the member signs out or changes.
void resetWorshipProviders() {
  if (sl.isRegistered<WorshipNextServiceProvider>()) {
    sl<WorshipNextServiceProvider>().reset();
  }
  if (sl.isRegistered<WorshipAccessProvider>()) {
    sl<WorshipAccessProvider>().reset();
  }
  if (sl.isRegistered<WorshipAgendaProvider>()) {
    sl<WorshipAgendaProvider>().reset();
  }
  if (sl.isRegistered<WorshipUnavailabilityProvider>()) {
    sl<WorshipUnavailabilityProvider>().reset();
  }
  if (sl.isRegistered<WorshipPlanProvider>()) {
    sl<WorshipPlanProvider>().reset();
  }
  if (sl.isRegistered<WorshipSongsProvider>()) {
    sl<WorshipSongsProvider>().reset();
  }
  if (sl.isRegistered<WorshipChatsProvider>()) {
    sl<WorshipChatsProvider>().reset();
  }
  if (sl.isRegistered<WorshipOrganizeProvider>()) {
    sl<WorshipOrganizeProvider>().reset();
  }
  if (sl.isRegistered<WorshipOrganizersProvider>()) {
    sl<WorshipOrganizersProvider>().reset();
  }
  if (sl.isRegistered<WorshipReminderRulesProvider>()) {
    sl<WorshipReminderRulesProvider>().reset();
  }
  if (sl.isRegistered<WorshipSchedulingProvider>()) {
    sl<WorshipSchedulingProvider>().reset();
  }
  if (sl.isRegistered<WorshipSettingsProvider>()) {
    sl<WorshipSettingsProvider>().reset();
  }
  if (sl.isRegistered<WorshipTemplatesProvider>()) {
    sl<WorshipTemplatesProvider>().reset();
  }
}
