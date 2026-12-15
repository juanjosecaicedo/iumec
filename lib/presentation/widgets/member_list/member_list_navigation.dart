import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/appointment_detail_provider.dart';
import '../../providers/attendance_detail_provider.dart';
import '../../providers/my_appointments_provider.dart';
import '../../providers/my_attendances_provider.dart';
import '../../providers/new_appointment_provider.dart';
import '../../providers/pending_attendance_provider.dart';
import '../../screens/appointment_detail_screen.dart';
import '../../screens/attendance_detail_screen.dart';
import '../../screens/new_appointment_screen.dart';
import '../../screens/new_attendance_screen.dart';

void openAppointmentDetailScreen(
  BuildContext context, {
  required int appointmentId,
  required int memberId,
}) {
  final listProvider = context.read<MyAppointmentsProvider>();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => sl<AppointmentDetailProvider>(),
        child: AppointmentDetailScreen(
          appointmentId: appointmentId,
          memberId: memberId,
          onCancelled: listProvider.replaceAppointment,
          onBookAnother: () => openNewAppointmentScreen(context, memberId: memberId),
        ),
      ),
    ),
  );
}

void openNewAppointmentScreen(BuildContext context, {required int memberId}) {
  final listProvider = context.read<MyAppointmentsProvider>();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => sl<NewAppointmentProvider>(),
        child: NewAppointmentScreen(
          memberId: memberId,
          onCreated: () => listProvider.refresh(memberId),
        ),
      ),
    ),
  );
}

void openAttendanceDetailScreen(
  BuildContext context, {
  required int attendanceId,
  required int memberId,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => sl<AttendanceDetailProvider>(),
        child: AttendanceDetailScreen(
          attendanceId: attendanceId,
          memberId: memberId,
        ),
      ),
    ),
  );
}

void openNewAttendanceScreen(BuildContext context, {required int memberId}) {
  final listProvider = context.read<MyAttendancesProvider>();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => sl<PendingAttendanceProvider>(),
        child: NewAttendanceScreen(
          memberId: memberId,
          onCreated: () => listProvider.refresh(memberId),
        ),
      ),
    ),
  );
}
