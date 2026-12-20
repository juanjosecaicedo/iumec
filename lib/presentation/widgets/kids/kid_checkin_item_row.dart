import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_checkin.dart';

/// A child in today's check-in: room and status (pre-check-in, in room, picked up).
class KidCheckinItemRow extends StatelessWidget {
  final KidCheckinItem item;
  const KidCheckinItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = item.isInRoom;
    final subtitle = [
      item.roomName ?? context.tr('Sin salón'),
      if (item.isCheckedOut && item.pickedUpBy != null) context.tr('Recogió: {name}').replaceAll('{name}', item.pickedUpBy!),
    ].join(' · ');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(item.isCheckedOut ? Icons.check_circle_outline : Icons.child_care_outlined,
          color: active ? scheme.primary : scheme.onSurfaceVariant),
      title: Text(item.childName),
      subtitle: Text(subtitle),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? scheme.primaryContainer : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(item.statusLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: active ? scheme.primary : scheme.onSurfaceVariant)),
      ),
    );
  }
}
