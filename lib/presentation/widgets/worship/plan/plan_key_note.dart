import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Explains the highlighted keys; shown only if one was changed.
class PlanKeyNote extends StatelessWidget {
  const PlanKeyNote({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 8, 0, 24),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 22, color: cs.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr(
                'El tono en verde se cambió solo para este servicio. La canción en la biblioteca sigue igual.',
              ),
              style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
