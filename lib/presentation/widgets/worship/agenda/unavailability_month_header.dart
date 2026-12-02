import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

class UnavailabilityMonthHeader extends StatelessWidget {
  final DateTime month;
  final ValueChanged<int> onMove;

  const UnavailabilityMonthHeader({
    super.key,
    required this.month,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: context.tr('Mes anterior'),
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onMove(-1),
        ),
        Text(
          DateFormat.yMMMM(locale).format(month),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        IconButton(
          tooltip: context.tr('Mes siguiente'),
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onMove(1),
        ),
      ],
    );
  }
}
