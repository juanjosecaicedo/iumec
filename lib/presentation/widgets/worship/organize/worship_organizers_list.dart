import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_organizer.dart';
import '../../../providers/worship_organizers_provider.dart';
import 'worship_organizer_role_card.dart';

/// The intro text and one card per organizer role.
class WorshipOrganizersList extends StatelessWidget {
  final WorshipOrganizersProvider provider;
  final int? currentMemberId;
  final ValueChanged<WorshipOrganizerRole> onAdd;
  final ValueChanged<WorshipOrganizer> onRemove;

  const WorshipOrganizersList({
    super.key,
    required this.provider,
    this.currentMemberId,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.tr(
            'Define quién dirige el ministerio y quién programa a las personas en cada servicio.',
          ),
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        for (final role in WorshipOrganizerRole.values)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: WorshipOrganizerRoleCard(
              role: role,
              people: provider.byRole(role),
              currentMemberId: currentMemberId,
              onRemove: onRemove,
              onAdd: () => onAdd(role),
            ),
          ),
      ],
    );
  }
}
