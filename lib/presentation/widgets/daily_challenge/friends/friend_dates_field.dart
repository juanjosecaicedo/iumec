import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'friend_labels.dart';

/// Duration chips (1 week, 2 weeks, 1 month) and the start and end dates.
class FriendDatesField extends StatelessWidget {
  final DateTime start;
  final DateTime end;
  final int minDays;
  final int maxDays;
  final void Function(DateTime start, DateTime end) onChanged;

  const FriendDatesField({super.key, required this.start, required this.end, required this.minDays, required this.maxDays, required this.onChanged});

  int get _days => end.difference(start).inDays + 1;

  Future<void> _pick(BuildContext context, bool isStart) async {
    final tomorrow = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? start : end,
      firstDate: isStart ? tomorrow : start.add(Duration(days: minDays - 1)),
      lastDate: isStart ? tomorrow.add(const Duration(days: 60)) : start.add(Duration(days: maxDays - 1)),
    );
    if (picked == null) return;
    if (isStart) {
      onChanged(picked, picked.add(Duration(days: _days - 1)));
    } else {
      onChanged(start, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final options = [(7, context.tr('1 semana')), (14, context.tr('2 semanas')), (30, context.tr('1 mes'))]
        .where((o) => o.$1 >= minDays && o.$1 <= maxDays);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, children: [
        for (final (days, label) in options)
          ChoiceChip(label: Text(label), selected: _days == days, onSelected: (_) => onChanged(start, start.add(Duration(days: days - 1)))),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _DateBox(label: context.tr('Empieza'), value: FriendLabels.day(context, start), onTap: () => _pick(context, true))),
        const SizedBox(width: 8),
        Expanded(child: _DateBox(label: context.tr('Termina'), value: FriendLabels.day(context, end), onTap: () => _pick(context, false))),
      ]),
      const SizedBox(height: 6),
      Text(
        FriendLabels.t(context, 'De {min} a {max} días. Empieza como pronto mañana; hasta ese día se arman los equipos.', {'min': minDays, 'max': maxDays}),
        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
      ),
    ]);
  }
}

class _DateBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateBox({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: Text(value, style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}
