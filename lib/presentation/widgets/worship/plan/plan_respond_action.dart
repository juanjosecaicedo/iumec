import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../../../../domain/usecases/respond_worship_assignment_usecase.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../agenda/agenda_actions.dart';
import '../agenda/decline_sheet.dart';
import 'plan_maybe_read.dart';

/// Responds to a pending assignment from the plan detail screen and syncs home.
Future<bool> respondFromPlanDetail(
  BuildContext context,
  WorshipAssignment assignment, {
  required bool accept,
}) async {
  final agenda =
      maybeProvide<WorshipAgendaProvider>(context) ??
      (sl.isRegistered<WorshipAgendaProvider>()
          ? sl<WorshipAgendaProvider>()
          : null);
  final messenger = ScaffoldMessenger.of(context);
  String? reason;
  if (!accept) {
    reason = await showDeclineSheet(
      context,
      assignment,
      serviceDates: agenda?.serviceDates ?? const [],
    );
    if (reason == null) return false;
  }
  final status = accept
      ? WorshipAssignmentStatus.accepted
      : WorshipAssignmentStatus.declined;
  String? error;
  var ok = false;
  if (agenda != null) {
    ok = await agenda.respond(assignment, status, reason: reason);
    if (!ok) error = agenda.actionError;
  } else {
    try {
      await sl<RespondWorshipAssignmentUseCase>()(
        assignment.id,
        status,
        declineReason: reason,
      );
      ok = true;
    } on Failure catch (f) {
      error = f.message;
    } catch (_) {
      error = 'No se pudo enviar tu respuesta.';
    }
  }
  if (ok) refreshWorshipNextService();
  if (context.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            ok
                ? (accept ? 'Confirmaste tu asistencia' : 'Servicio rechazado')
                : error ?? 'No se pudo enviar tu respuesta.',
          ),
        ),
      ),
    );
  }
  return ok;
}
