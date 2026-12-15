import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../screens/church/church_detail_screen.dart';

/// "Ver sede" and "Cómo llegar", side by side.
class ChurchCardFooter extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  const ChurchCardFooter({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => ChurchDetailScreen.open(context, entry),
            child: Text(context.tr('Ver sede')),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => openChurchDirections(entry.church),
            icon: const Icon(Icons.near_me_outlined, size: 18),
            label: Text(context.tr('Cómo llegar')),
          ),
        ),
      ],
    );
  }
}
