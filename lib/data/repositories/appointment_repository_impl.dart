import 'package:injectable/injectable.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_page.dart';
import '../../domain/entities/booked_slot.dart';
import '../../domain/entities/create_appointment_params.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../sources/remote/appointment_remote_data_source.dart';

@LazySingleton(as: AppointmentRepository)
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource _remote;
  const AppointmentRepositoryImpl(this._remote);

  @override
  Future<MemberProfile> lookupMember(String documentNumber) =>
      _remote.lookupMember(documentNumber);

  @override
  Future<AppointmentPage> getAppointments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _remote.getAppointments(
        memberId: memberId,
        page: page,
        perPage: perPage,
      );

  @override
  Future<Appointment> getAppointmentDetail({
    required int id,
    required int memberId,
  }) => _remote.getAppointmentDetail(id: id, memberId: memberId);

  @override
  Future<Appointment> createAppointment(CreateAppointmentParams params) =>
      _remote.createAppointment(params);

  @override
  Future<Appointment> cancelAppointment({
    required int id,
    required int memberId,
  }) => _remote.cancelAppointment(id: id, memberId: memberId);

  @override
  Future<Appointment> rescheduleAppointment({
    required int id,
    required int memberId,
    required DateTime scheduledAt,
  }) => _remote.rescheduleAppointment(
        id: id,
        memberId: memberId,
        scheduledAt: scheduledAt,
      );

  @override
  Future<List<AppointmentCategory>> getAvailableCategories() =>
      _remote.getAvailableCategories();

  @override
  Future<AvailableSlotsResult> getAvailableSlots({
    required String date,
    int? assigneeId,
  }) => _remote.getAvailableSlots(date: date, assigneeId: assigneeId);
}
