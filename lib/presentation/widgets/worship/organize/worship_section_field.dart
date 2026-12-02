import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Sección (opcional)" with the existing sections as chips to copy from.
class WorshipSectionField extends StatelessWidget {
  final TextEditingController controller;
  final List<String> sections;

  const WorshipSectionField({
    super.key,
    required this.controller,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.tr('Sección (opcional)'),
            hintText: context.tr('Ej. Voz, Banda'),
          ),
        ),
        if (sections.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final s in sections)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => controller.text = s,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
