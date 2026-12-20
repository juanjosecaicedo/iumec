import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Birth date of a child (under 13), required to pick the right room.
class KidBirthDateField extends StatelessWidget {
  final ValueNotifier<DateTime?> value;
  const KidBirthDateField({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return FormField<DateTime>(
      validator: (_) => value.value == null ? context.tr('Elige la fecha de nacimiento') : null,
      builder: (state) => ValueListenableBuilder<DateTime?>(
        valueListenable: value,
        builder: (context, date, _) => InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime(now.year - 4),
              firstDate: DateTime(now.year - 13),
              lastDate: now,
            );
            if (picked != null) {
              value.value = picked;
              state.didChange(picked);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: context.tr('Fecha de nacimiento'),
              errorText: state.errorText,
              suffixIcon: const Icon(Icons.calendar_today_outlined),
            ),
            child: Text(date == null ? '' : MaterialLocalizations.of(context).formatMediumDate(date)),
          ),
        ),
      ),
    );
  }
}
