import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// A select over fixed API values with translatable labels. A [value] that is
/// not among [options] is kept and shown as it is, so nothing is lost.
class MemberOptionDropdown extends StatelessWidget {
  final String id;
  final String label;
  final Map<String, String> options;
  final String? value;
  final ValueChanged<String?> onChanged;

  const MemberOptionDropdown({
    super.key,
    required this.id,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = value?.trim();
    final extra = current != null &&
        current.isNotEmpty &&
        !options.containsKey(current);
    return DropdownButtonFormField<String>(
      key: ValueKey('${id}_$current'),
      initialValue: current == null || current.isEmpty ? null : current,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      hint: Text(context.tr('Elegir')),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(value: e.key, child: Text(context.tr(e.value))),
        if (extra) DropdownMenuItem(value: current, child: Text(current)),
      ],
      onChanged: onChanged,
    );
  }
}
