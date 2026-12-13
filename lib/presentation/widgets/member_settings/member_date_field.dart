import 'package:material_ui/material_ui.dart';
import '../../../core/utils/registration_formatters.dart';

/// A date shown as dd/mm/aaaa and picked from a calendar. [value] and
/// [onChanged] use the API format (aaaa-mm-dd).
class MemberDateField extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  final DateTime initialDate;

  MemberDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    DateTime? initialDate,
  }) : initialDate = initialDate ?? DateTime(1995);

  static String display(String? iso) {
    final d = iso == null ? null : DateTime.tryParse(iso);
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final current = value == null ? null : DateTime.tryParse(value!);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? (initialDate.isAfter(now) ? now : initialDate),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) onChanged(formatRegistrationDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final text = display(value);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          isEmpty: text.isEmpty,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'dd/mm/aaaa',
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }
}
