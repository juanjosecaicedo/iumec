import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Words found so far and, while dragging, the letters being selected.
class WsGameProgress extends StatelessWidget {
  final int found;
  final int total;
  final String selection;

  const WsGameProgress({super.key, required this.found, required this.total, required this.selection});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr('{n} de {total} palabras').replaceAll('{n}', '$found').replaceAll('{total}', '$total'),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
          if (selection.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: cs.onSurface, borderRadius: BorderRadius.circular(999)),
              child: Text(
                selection,
                style: TextStyle(color: cs.surface, fontWeight: FontWeight.w700, letterSpacing: 3),
              ),
            ),
        ],
      ),
    );
  }
}
