import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_agenda_provider.dart';
import 'open_unavailability.dart';

/// AppBar action that opens "Fechas no disponibles".
class OpenUnavailabilityButton extends StatelessWidget {
  const OpenUnavailabilityButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Fechas no disponibles'),
    icon: const Icon(Icons.event_busy_outlined),
    onPressed: () => openUnavailability(
      context,
      context.read<WorshipAgendaProvider>().serviceDates,
    ),
  );
}
