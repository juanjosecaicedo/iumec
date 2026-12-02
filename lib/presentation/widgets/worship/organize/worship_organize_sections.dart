import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../../domain/entities/worship_organizer.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_organize_provider.dart';
import 'worship_organize_nav.dart';
import 'worship_organize_row.dart';
import 'worship_reminders_row.dart';
import 'worship_templates_row.dart';

/// The highest role the abilities add up to, for the badge of the app bar.
WorshipOrganizerRole? worshipPrimaryRole(WorshipAccessProvider access) {
  if (access.can(WorshipAbility.manageOrganizers)) {
    return WorshipOrganizerRole.administrativeDirector;
  }
  if (access.can(WorshipAbility.manageSetlists)) {
    return WorshipOrganizerRole.musicDirector;
  }
  if (access.can(WorshipAbility.schedule)) {
    return WorshipOrganizerRole.scheduler;
  }
  if (access.can(WorshipAbility.manageSongs)) {
    return WorshipOrganizerRole.songEditor;
  }
  return null;
}

List<Widget> scheduleRows(
  BuildContext context,
  WorshipAccessProvider access,
  WorshipOrganizeProvider data, {
  Future<void> Function(Future<void> Function())? open,
}) {
  void run(Future<void> Function() nav) => open != null ? open(nav) : nav();
  return [
    if (access.can(WorshipAbility.schedule))
      WorshipOrganizeRow(
        icon: Icons.calendar_today_outlined,
        title: 'Servicios y eventos',
        subtitle:
            '${data.published} ${context.tr('programados')} · '
            '${data.drafts} ${context.tr('en borrador')}',
        onTap: () => run(() => openWorshipScheduling(context)),
      ),
    if (access.can(WorshipAbility.manageSettings) ||
        access.can(WorshipAbility.schedule))
      const WorshipTemplatesRow(),
    if (access.can(WorshipAbility.manageSettings)) const WorshipRemindersRow(),
  ];
}

List<Widget> ministryRows(
  BuildContext context,
  WorshipAccessProvider access,
  WorshipOrganizeProvider data, {
  Future<void> Function(Future<void> Function())? open,
}) {
  void run(Future<void> Function() nav) => open != null ? open(nav) : nav();
  return [
    if (access.can(WorshipAbility.manageSettings)) ...[
      WorshipOrganizeRow(
        icon: Icons.groups_outlined,
        title: 'Grupos de alabanza',
        subtitle: data.groupNames.isEmpty
            ? context.tr('Sin grupos')
            : data.groupNames.join(', '),
        onTap: () => run(() => openWorshipGroups(context)),
      ),
      WorshipOrganizeRow(
        icon: Icons.mic_none,
        title: 'Posiciones',
        subtitle:
            '${data.positionsCount} ${context.tr('posiciones')} · '
            '${data.leadingPositions} ${context.tr(data.leadingPositions == 1 ? 'dirige' : 'dirigen')}',
        onTap: () => run(() => openWorshipPositions(context)),
      ),
    ],
    if (access.can(WorshipAbility.manageOrganizers))
      WorshipOrganizeRow(
        icon: Icons.how_to_reg_outlined,
        title: 'Organizadores',
        subtitle: context.tr('Quién dirige y quién programa'),
        onTap: () => run(() => openWorshipOrganizers(context)),
      ),
  ];
}
