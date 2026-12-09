import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_labels.dart';

/// A member found in the search: church, streak and the invite button.
class FriendCandidateRow extends StatelessWidget {
  final FriendCandidate candidate;
  final bool selected;
  final String inviteLabel;
  final VoidCallback onToggle;

  const FriendCandidateRow({super.key, required this.candidate, required this.selected, required this.inviteLabel, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = candidate;
    final meta = [if (c.church != null) c.church!, FriendLabels.t(context, 'racha {n} días', {'n': c.streak})].join(' · ');

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
      child: Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: cs.surfaceContainer,
          foregroundColor: cs.onSurfaceVariant,
          child: Text(FriendLabels.initials(c.name), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text(c.available ? meta : context.tr('Ya está en el máximo de retos'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ]),
        ),
        if (!c.available)
          Text(context.tr('No disponible'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))
        else if (selected)
          FilledButton.tonal(onPressed: onToggle, child: Text(context.tr('Invitado')))
        else
          OutlinedButton(onPressed: onToggle, child: Text(inviteLabel)),
      ]),
    );
  }
}
