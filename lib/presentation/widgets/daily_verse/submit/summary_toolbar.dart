import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/summary_format.dart';

/// Formatting buttons above the summary text field.
class SummaryToolbar extends StatelessWidget {
  final ValueChanged<SummaryFormat> onFormat;
  final bool previewing;
  final VoidCallback onTogglePreview;

  const SummaryToolbar({
    super.key,
    required this.onFormat,
    required this.previewing,
    required this.onTogglePreview,
  });

  static const _items = [
    (SummaryFormat.bold, LucideIcons.bold, 'Negrita'),
    (SummaryFormat.italic, LucideIcons.italic, 'Cursiva'),
    (SummaryFormat.heading, LucideIcons.heading, 'Título'),
    (SummaryFormat.bullet, LucideIcons.list, 'Lista'),
    (SummaryFormat.numbered, LucideIcons.listOrdered, 'Lista numerada'),
    (SummaryFormat.quote, LucideIcons.quote, 'Cita'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final (format, icon, label) in _items)
            IconButton(
              tooltip: context.tr(label),
              visualDensity: VisualDensity.compact,
              onPressed: previewing ? null : () => onFormat(format),
              icon: Icon(icon, size: 18, color: cs.onSurface),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: onTogglePreview,
            style: TextButton.styleFrom(
              foregroundColor: previewing ? cs.primary : cs.onSurface,
              backgroundColor: previewing ? cs.primaryContainer : null,
              visualDensity: VisualDensity.compact,
            ),
            icon: Icon(previewing ? LucideIcons.pencil : LucideIcons.eye, size: 16),
            label: Text(context.tr(previewing ? 'Editar' : 'Vista previa')),
          ),
        ],
      ),
    );
  }
}
