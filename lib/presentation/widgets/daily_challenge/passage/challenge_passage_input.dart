import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// A blank the member writes in, on hard difficulty. The first letter of the
/// hidden word is the only hint.
class ChallengePassageInput extends StatelessWidget {
  final int number;
  final TextEditingController controller;
  final String? hint;
  final int length;
  final bool last;

  const ChallengePassageInput({
    super.key,
    required this.number,
    required this.controller,
    required this.hint,
    required this.length,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cs.outline),
    );

    final label = context
        .tr('Palabra {n}, empieza con {letter}')
        .replaceAll('{n}', '${number + 1}')
        .replaceAll('{letter}', hint ?? '');

    return SizedBox(
      width: (length * 11.0 + 28).clamp(72.0, 180.0),
      child: Semantics(
        label: label,
        textField: true,
        child: TextField(
          controller: controller,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            isDense: true,
            hintText: hint == null ? null : '$hint…',
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(borderSide: BorderSide(color: cs.primary, width: 2)),
          ),
        ),
      ),
    );
  }
}
