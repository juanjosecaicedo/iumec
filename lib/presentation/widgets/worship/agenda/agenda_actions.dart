import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../../../providers/worship_next_service_provider.dart';
import 'decline_sheet.dart';

void refreshWorshipNextService() {
  if (sl.isRegistered<WorshipNextServiceProvider>()) {
    sl<WorshipNextServiceProvider>().load(force: true);
  }
}

/// Accepts, or asks for a reason and declines; then the list refreshes.
Future<void> respondToAssignment(
  BuildContext context,
  WorshipAssignment assignment, {
  required bool accept,
}) async {
  final provider = context.read<WorshipAgendaProvider>();
  final messenger = ScaffoldMessenger.of(context);
  String? reason;
  if (!accept) {
    reason = await showDeclineSheet(
      context,
      assignment,
      serviceDates: provider.serviceDates,
    );
    if (reason == null) return;
  }
  final ok = await provider.respond(
    assignment,
    accept
        ? WorshipAssignmentStatus.accepted
        : WorshipAssignmentStatus.declined,
    reason: reason,
  );
  if (ok) refreshWorshipNextService();
  if (!context.mounted) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        context.tr(
          ok
              ? (accept ? 'Confirmaste tu asistencia' : 'Servicio rechazado')
              : provider.actionError ?? 'No se pudo enviar tu respuesta.',
        ),
      ),
    ),
  );
}
