import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The time signatures offered in the song editor, most common first.
const songTimeSignatures = [
  '4/4',
  '3/4',
  '6/8',
  '2/4',
  '12/8',
  '2/2',
  '5/4',
  '6/4',
  '7/8',
  '9/8',
];

/// Time signature picker bound to [controller] (empty text means none). A value
/// saved before this list existed stays as an option.
class SongMeterDropdown extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onChanged;

  const SongMeterDropdown({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = controller.text.trim();
    final options = {...songTimeSignatures, if (current.isNotEmpty) current};
    return DropdownButtonFormField<String>(
      initialValue: current,
      decoration: InputDecoration(labelText: context.tr('Compás')),
      items: [
        DropdownMenuItem(value: '', child: Text(context.tr('Ninguno'))),
        for (final s in options) DropdownMenuItem(value: s, child: Text(s)),
      ],
      onChanged: (v) {
        controller.text = v ?? '';
        onChanged();
      },
    );
  }
}
