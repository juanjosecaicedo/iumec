import 'package:material_ui/material_ui.dart';
import '../common/worship_section_label.dart';

/// A labelled group of rows inside one bordered card.
class WorshipOrganizeSection extends StatelessWidget {
  final String label;
  final List<Widget> rows;

  const WorshipOrganizeSection({
    super.key,
    required this.label,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorshipSectionLabel(
          label,
          padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: cs.outlineVariant),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
