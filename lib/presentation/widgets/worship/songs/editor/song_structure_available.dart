import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// The sections written in Content, ready to be added to the order.
class SongStructureAvailable extends StatelessWidget {
  final List<String> names;
  final ValueChanged<String> onAdd;

  const SongStructureAvailable({
    super.key,
    required this.names,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('Añadir parte'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (names.isEmpty)
              Text(
                context.tr('Nombra las secciones en Contenido para añadirlas.'),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in names)
                    OutlinedButton.icon(
                      onPressed: () => onAdd(n),
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(n),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.onSurface,
                        shape: const StadiumBorder(),
                        minimumSize: const Size(0, 40),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
