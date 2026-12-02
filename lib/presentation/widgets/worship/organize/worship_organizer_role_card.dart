import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_organizer.dart';
import '../common/worship_avatar.dart';
import 'worship_dashed_button.dart';
import 'worship_role_text.dart';

/// One role with the people who hold it, a remove button each and an add slot.
class WorshipOrganizerRoleCard extends StatelessWidget {
  final WorshipOrganizerRole role;
  final List<WorshipOrganizer> people;
  final int? currentMemberId;
  final ValueChanged<WorshipOrganizer> onRemove;
  final VoidCallback onAdd;

  const WorshipOrganizerRoleCard({
    super.key,
    required this.role,
    required this.people,
    this.currentMemberId,
    required this.onRemove,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(worshipRoleLabel(role)),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Text(
              context.tr(worshipRoleDescription(role)),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
          for (final o in people)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cs.outlineVariant)),
              ),
              child: Row(
                children: [
                  WorshipAvatar(o.fullName, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: o.fullName,
                        children: [
                          if (o.memberId == currentMemberId)
                            TextSpan(
                              text: ' · ${context.tr('tú')}',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (o.memberId != currentMemberId)
                    IconButton(
                      tooltip: '${context.tr('Quitar a')} ${o.fullName}',
                      icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                      onPressed: () => onRemove(o),
                    ),
                ],
              ),
            ),
          if (people.isEmpty)
            WorshipDashedButton(
              label: context.tr('Asignar a alguien'),
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}
