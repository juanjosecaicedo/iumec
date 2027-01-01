import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/event_store.dart';

/// Sizes, colours or flavours; the ones sold out are crossed out.
class VariantChips extends StatelessWidget {
  final List<StoreVariant> variants;
  final StoreVariant selected;
  final ValueChanged<StoreVariant> onSelect;

  const VariantChips({super.key, required this.variants, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
      Text(context.tr('Elige una opción'), style: const TextStyle(fontWeight: FontWeight.w600)),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final variant in variants)
          ChoiceChip(
            selected: variant.id == selected.id,
            showCheckmark: false,
            onSelected: variant.stock == 0 ? null : (_) => onSelect(variant),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(vertical: 10),
            labelPadding: const EdgeInsets.symmetric(horizontal: 18),
            label: Text(variant.name ?? ''),
            labelStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: variant.stock == 0 ? cs.onSurfaceVariant : variant.id == selected.id ? cs.primary : cs.onSurface,
              decoration: variant.stock == 0 ? TextDecoration.lineThrough : null,
            ),
          ),
      ]),
    ]);
  }
}
