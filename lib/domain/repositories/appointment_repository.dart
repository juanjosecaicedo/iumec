import '../entities/appointment.dart';
import '../entities/appointment_page.dart';
import '../entities/booked_slot.dart';
import '../entities/create_appointment_params.dart';
import '../entities/member_profile.dart';

abstract class AppointmentRepository {
  Future<MemberProfile> lookupMember(String documentNumber);
  Future<AppointmentPage> getAppointments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  });
  Future<Appointment> getAppointmentDetail({
    required int id,
    required int memberId,
  });
  Future<Appointment> createAppointment(CreateAppointmentParams params);
  Future<Appointment> cancelAppointment({
    required int id,
    required int memberId,
  });
  Future<Appointment> rescheduleAppointment({
    required int id,
    required int memberId,
    required DateTime scheduledAt,
  });
  Future<List<AppointmentCategory>> getAvailableCategories();
  Future<AvailableSlotsResult> getAvailableSlots({
    required String date,
    int? assigneeId,
  });
}
