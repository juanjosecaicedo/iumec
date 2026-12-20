import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kids_checkin_provider.dart';
import 'kid_child_tile.dart';

/// The family's children with their allergies; tapping one edits the care notes.
class KidChildrenSection extends StatelessWidget {
  final int memberId;
  const KidChildrenSection({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KidsCheckinProvider>();
    final family = provider.family;
    final scheme = Theme.of(context).colorScheme;

    if (family == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('Tus hijos'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (family.children.isEmpty)
          Text(context.tr('Aún no hay niños en tu familia. Agrégalos para hacer el check-in.'),
              style: TextStyle(color: scheme.onSurfaceVariant)),
        for (final child in family.children) KidChildTile(child: child, memberId: memberId),
      ],
    );
  }
}
