import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// What the author can do on their own active request.
class PrayerOwnerActions extends StatelessWidget {
  final bool busy;
  final VoidCallback onAddUpdate;
  final VoidCallback onMarkAnswered;

  const PrayerOwnerActions({
    super.key,
    required this.busy,
    required this.onAddUpdate,
    required this.onMarkAnswered,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: busy ? null : onAddUpdate,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.add, size: 18),
            label: Text(context.tr('Actualización')),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : onMarkAnswered,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: Text(context.tr('Marcar respondida')),
          ),
        ],
      ),
    );
  }
}
