import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_unavailability_provider.dart';

/// Picks a range of days, then an optional reason (max 150), and saves it.
Future<void> addUnavailability(BuildContext context) async {
  final provider = context.read<WorshipUnavailabilityProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final today = DateUtils.dateOnly(DateTime.now());
  final range = await showDateRangePicker(
    context: context,
    firstDate: today,
    lastDate: today.add(const Duration(days: 730)),
    helpText: context.tr('Fechas no disponibles'),
  );
  if (range == null || !context.mounted) return;
  final reason = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ReasonSheet(),
  );
  if (reason == null) return;
  final ok = await provider.add(range.start, range.end, reason: reason);
  if (!context.mounted) return;
  if (!ok) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          context.tr(provider.actionError ?? 'No se pudo completar la acción.'),
        ),
      ),
    );
  }
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet();

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      0,
      16,
      24 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _ctrl,
          maxLength: 150,
          decoration: InputDecoration(
            labelText: context.tr('Motivo (opcional)'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _ctrl.text),
            child: Text(context.tr('Agregar fechas')),
          ),
        ),
      ],
    ),
  );
}
