import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/appointment.dart';
import '../providers/appointment_detail_provider.dart';
import '../widgets/appointment_detail/appointment_detail_content.dart';
import '../widgets/appointment_detail/appointment_detail_dialogs.dart';
import '../widgets/appointment_detail/appointment_detail_error_view.dart';
import '../widgets/appointment_detail/appointment_reschedule_dialog.dart';

import '../../core/l10n/app_strings.dart';
class AppointmentDetailScreen extends StatefulWidget {
  final int appointmentId;
  final int memberId;
  final void Function(Appointment updated)? onCancelled;

  /// Opens the booking form from the list, after closing this screen.
  final VoidCallback? onBookAnother;

  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    required this.memberId,
    this.onCancelled,
    this.onBookAnother,
  });

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentDetailProvider>().load(
        id: widget.appointmentId,
        memberId: widget.memberId,
      );
    });
  }

  Future<void> _cancel() async {
    await cancelAppointmentWithConfirmation(
      context,
      id: widget.appointmentId,
      memberId: widget.memberId,
      onCancelled: widget.onCancelled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(context.tr('Cita')),
      ),
      body: switch (provider.status) {
        DetailStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        DetailStatus.error => AppointmentDetailErrorView(
          error: provider.error,
          onRetry: () => context.read<AppointmentDetailProvider>().load(
            id: widget.appointmentId,
            memberId: widget.memberId,
          ),
        ),
        _ =>
          provider.appointment == null
              ? const SizedBox.shrink()
              : AppointmentDetailContent(
                  appointment: provider.appointment!,
                  isCancelling: provider.status == DetailStatus.cancelling,
                  onCancel: _cancel,
                  onReschedule: () => rescheduleAppointmentWithPicker(
                    context,
                    appointment: provider.appointment!,
                    memberId: widget.memberId,
                    onRescheduled: widget.onCancelled,
                  ),
                  onBookAnother: widget.onBookAnother == null
                      ? null
                      : () {
                          Navigator.pop(context);
                          widget.onBookAnother!();
                        },
                ),
      },
    );
  }
}
