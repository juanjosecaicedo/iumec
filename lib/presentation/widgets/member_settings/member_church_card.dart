import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';
import '../../screens/change_church_screen.dart';
import 'member_profile_section_card.dart';

/// The member's church, with the way to move to another one.
class MemberChurchCard extends StatelessWidget {
  final MemberFullProfile profile;
  const MemberChurchCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final city = profile.churchCity?.trim() ?? '';
    return MemberProfileSectionCard(
      title: context.tr('Mi iglesia'),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.church_outlined, color: cs.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.churchName,
                    style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (city.isNotEmpty)
                    Text(
                      city,
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ],
        ),
        OutlinedButton.icon(
          key: const ValueKey('profile_change_church_btn'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
          onPressed: () => ChangeChurchScreen.open(context, profile),
          icon: const Icon(Icons.swap_horiz),
          label: Text(context.tr('Cambiar de iglesia')),
        ),
      ],
    );
  }
}
