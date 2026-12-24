import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/chat_member_profile.dart';

/// Their church and the teams both are in. Never contact details.
class ChatMemberProfileDetails extends StatelessWidget {
  final ChatMemberProfile profile;

  const ChatMemberProfileDetails({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    final church = profile.churchName;
    final teamsTitle = profile.isMe ? 'Tus equipos' : 'Equipos en común';
    return Container(
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (church != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cs.outlineVariant)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Iglesia'), style: label),
                  const SizedBox(height: 2),
                  Text(church, style: const TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr(teamsTitle), style: label),
                const SizedBox(height: 8),
                if (profile.teams.isEmpty)
                  Text(
                    context.tr('Sin equipos en común'),
                    style: TextStyle(color: cs.onSurfaceVariant),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final team in profile.teams)
                        Chip(label: Text(team), visualDensity: VisualDensity.compact),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
