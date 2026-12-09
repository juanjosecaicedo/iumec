import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The member's (or their team's) place on top: "#2 · Los Levitas · a 6,4 pts de …".
class FriendMyPlaceCard extends StatelessWidget {
  final int? rank;
  final String title;
  final String hint;
  final String value;

  const FriendMyPlaceCard({super.key, required this.rank, required this.title, required this.hint, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.primary, width: 2),
      ),
      child: Row(children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48),
          child: Text(rank == null ? '—' : '#$rank', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cs.primary)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
            Text(hint, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          ]),
        ),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
