import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_avatar.dart';
import 'friend_labels.dart';

/// Where a member found in the search stands in the challenge.
enum FriendPick { free, picked, elsewhere }

/// A member found in the search: church, streak and the invite button.
class FriendCandidateRow extends StatelessWidget {
  final FriendCandidate candidate;
  final FriendPick pick;
  final Color tone;
  final String inviteLabel;

  /// Why they cannot be chosen here: they are on the other side.
  final String elsewhere;
  final VoidCallback onToggle;

  const FriendCandidateRow({super.key, required this.candidate, required this.pick, required this.tone, required this.inviteLabel, required this.elsewhere, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final m = candidate;
    final out = !m.available || pick == FriendPick.elsewhere;
    final detail = !m.available
        ? context.tr('Ya está en el máximo de retos')
        : pick == FriendPick.elsewhere
            ? elsewhere
            : [if (m.church != null) m.church!, FriendLabels.t(context, 'racha {n} días', {'n': m.streak})].join(' · ');
    final label = !m.available
        ? context.tr('No disponible')
        : switch (pick) {
            FriendPick.free => inviteLabel,
            FriendPick.picked => context.tr('Quitar'),
            FriendPick.elsewhere => context.tr('Elegido'),
          };

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(children: [
        FriendAvatar(id: m.memberId, name: m.name, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.name, style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink)),
            Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(13, color: c.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: out ? null : onToggle,
          style: TextButton.styleFrom(
            minimumSize: const Size(92, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            backgroundColor: pick == FriendPick.free ? tone : c.soft,
            foregroundColor: pick == FriendPick.free ? Colors.white : c.ink,
            disabledBackgroundColor: c.soft,
            disabledForegroundColor: c.muted,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: GamePalette.text(15, weight: FontWeight.w700),
          ),
          child: Text(label),
        ),
      ]),
    );
  }
}
